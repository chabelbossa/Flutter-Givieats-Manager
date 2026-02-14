import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';
import '../../../services/api_client.dart';
import '../../../services/orders_service.dart';
import '../../../models/order.dart';
import '../../../widgets/app_feedback.dart';
import '../../../core/excel_export_helper.dart';

class ExportPopup extends StatefulWidget {
  final VoidCallback onClose;

  const ExportPopup({
    super.key,
    required this.onClose,
  });

  @override
  State<ExportPopup> createState() => _ExportPopupState();
}

class _ExportPopupState extends State<ExportPopup> {
  bool _livraisons = true;
  bool _emporter = false;
  bool _reservations = false;
  String _period = 'ce_mois';
  bool _periodOpen = false;
  bool _isExporting = false;
  DateTime? _startDate;
  DateTime? _endDate;

  final OrdersService _ordersService = OrdersService();
  final ApiClient _apiClient = ApiClient();

  static const List<Map<String, String>> _periodOptions = [
    {'key': 'aujourd_hui', 'label': "Aujourd'hui"},
    {'key': 'cette_semaine', 'label': 'Cette semaine'},
    {'key': 'ce_mois', 'label': 'Ce mois-ci'},
    {'key': 'cette_annee', 'label': 'Cette année'},
    {'key': 'date_personnalisee', 'label': 'Date personnalisée'},
  ];

  String get _selectedPeriodLabel {
    return _periodOptions.firstWhere(
      (o) => o['key'] == _period,
      orElse: () => {'label': 'Ce mois-ci'},
    )['label']!;
  }

  ({DateTime start, DateTime end}) _getDateRange() {
    final now = DateTime.now();
    switch (_period) {
      case 'aujourd_hui':
        final start = DateTime(now.year, now.month, now.day);
        final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
        return (start: start, end: end);
      case 'cette_semaine':
        final weekday = now.weekday;
        final start = DateTime(now.year, now.month, now.day).subtract(Duration(days: weekday - 1));
        final end = start.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
        return (start: start, end: end);
      case 'ce_mois':
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return (start: start, end: end);
      case 'cette_annee':
        final start = DateTime(now.year, 1, 1);
        final end = DateTime(now.year, 12, 31, 23, 59, 59);
        return (start: start, end: end);
      case 'date_personnalisee':
        final start = _startDate ?? DateTime(now.year, now.month, 1);
        final end = _endDate ?? now;
        return (start: start, end: DateTime(end.year, end.month, end.day, 23, 59, 59));
      default:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return (start: start, end: end);
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart ? (_startDate ?? now) : (_endDate ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: now,
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked;
          }
        } else {
          _endDate = picked;
          if (_startDate != null && _startDate!.isAfter(picked)) {
            _startDate = picked;
          }
        }
      });
    }
  }

  Future<void> _exportExcel() async {
    if (_period == 'date_personnalisee' && (_startDate == null || _endDate == null)) {
      AppFeedback.warning(context, 'Veuillez sélectionner les dates de début et de fin');
      return;
    }

    if (!_livraisons && !_emporter && !_reservations) {
      AppFeedback.warning(context, 'Veuillez sélectionner au moins un type de commande');
      return;
    }

    setState(() => _isExporting = true);

    try {
      final dateRange = _getDateRange();
      final dateFormat = DateFormat('yyyy-MM-dd');

      final filters = <String, dynamic>{
        'date[after]': dateFormat.format(dateRange.start),
        'date[before]': dateFormat.format(dateRange.end),
      };

      final allOrders = <Order>[];
      int page = 1;
      const itemsPerPage = 100;
      bool hasMore = true;

      while (hasMore) {
        final orders = await _ordersService.fetchOrders(
          restaurantId: _apiClient.restaurantId,
          page: page,
          itemsPerPage: itemsPerPage,
          filters: filters,
        );
        allOrders.addAll(orders);
        if (orders.length < itemsPerPage) {
          hasMore = false;
        } else {
          page++;
        }
      }

      final filteredOrders = allOrders.where((order) {
        if (_livraisons && order.matchesTypeFilter('livraison')) return true;
        if (_emporter && order.matchesTypeFilter('emporter')) return true;
        if (_reservations && order.matchesTypeFilter('reservation')) return true;
        return false;
      }).toList();

      final displayDateFormat = DateFormat('dd/MM/yyyy HH:mm');
      final dateOnlyFormat = DateFormat('dd/MM/yyyy');

      final headers = [
        'N° Commande',
        'Date de commande',
        'Heure',
        'Client',
        'Téléphone',
        'Type de commande',
        'Articles commandés',
        'Quantité totale',
        'Montant HT (€)',
        'Montant TTC (€)',
        'Statut',
        'Statut facture',
        'Mode de service',
        'N° Table',
        'Nombre de couverts',
        'Commentaire client',
        'Commande groupée',
        'Urgente',
        'Terrasse',
        'Repas solidaire',
        'Avec couverts',
        'Livreur',
        'Source',
      ];

      final rows = filteredOrders.map((order) {
        final itemsList = order.repas.map((item) {
          final toppingsStr = item.toppings.isNotEmpty
              ? ' (${item.toppings.map((t) => t.nom).join(', ')})'
              : '';
          return '${item.quantite}x ${item.nom}$toppingsStr';
        }).join(' | ');

        final totalQty = order.repas.fold<int>(0, (sum, item) => sum + item.quantite);

        final livreurName = order.livreur != null
            ? '${order.livreur!['prenom'] ?? ''} ${order.livreur!['nom'] ?? ''}'.trim()
            : '';

        return <dynamic>[
          order.numeroCommande,
          dateOnlyFormat.format(order.date),
          order.heure ?? displayDateFormat.format(order.date).split(' ').last,
          order.client,
          order.telephone,
          order.typeLabel,
          itemsList,
          totalQty,
          order.prix,
          order.prix,
          order.etat,
          order.etatFacture ?? '',
          order.serviceStatus ?? '',
          order.tableNumber ?? '',
          order.nombrePersonnes ?? '',
          order.commentaire ?? '',
          order.commandeGroupee ? 'Oui' : 'Non',
          order.emergency ? 'Oui' : 'Non',
          order.terrasse == true ? 'Oui' : (order.terrasse == false ? 'Non' : ''),
          order.repasSolidaire == true ? 'Oui' : 'Non',
          order.avecCouverts == true ? 'Oui' : (order.avecCouverts == false ? 'Non' : ''),
          livreurName,
          order.source,
        ];
      }).toList();

      final columnWidths = [
        16.0, 14.0, 10.0, 22.0, 16.0, 18.0, 50.0, 14.0,
        14.0, 14.0, 22.0, 18.0, 16.0, 10.0, 16.0, 30.0,
        16.0, 10.0, 10.0, 14.0, 14.0, 20.0, 12.0,
      ];

      final bytes = ExcelExportHelper.buildExcel(
        sheetName: 'Commandes',
        headers: headers,
        rows: rows,
        columnWidths: columnWidths,
        currencyColumns: [8, 9],
      );

      final exportDateLabel = DateFormat('yyyy-MM-dd').format(DateTime.now());
      ExcelExportHelper.downloadExcelFile(bytes, 'commandes_export_$exportDateLabel.xlsx');

      if (mounted) {
        AppFeedback.success(
          context,
          '${filteredOrders.length} commande${filteredOrders.length > 1 ? 's' : ''} exportée${filteredOrders.length > 1 ? 's' : ''} avec succès',
        );
        widget.onClose();
      }
    } catch (e) {
      if (mounted) {
        AppFeedback.error(context, 'Erreur lors de l\'export : ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Widget _buildCheckbox(String label, bool value, VoidCallback onToggle) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: value ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: value ? AppColors.accent : AppColors.border,
                  width: 2,
                ),
              ),
              child: value
                  ? const Center(
                      child: Text(
                        '✓',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 14,
                color: value ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 520),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 32,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Exporter l'historique des commandes",
                        style: GoogleFonts.nunito(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth < 400) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTypeSection(),
                                const SizedBox(height: 20),
                                _buildPeriodSection(),
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildTypeSection()),
                              const SizedBox(width: 32),
                              Expanded(child: _buildPeriodSection()),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _isExporting ? null : _exportExcel,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
                            disabledForegroundColor: Colors.white70,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppRadius.pill),
                            ),
                            elevation: 0,
                          ),
                          child: _isExporting
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Export en cours...',
                                      style: GoogleFonts.nunito(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : Text(
                                  'Exporter au format Excel',
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: widget.onClose,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.transparent,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 24,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Type de commandes',
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        _buildCheckbox('Livraisons', _livraisons, () {
          setState(() => _livraisons = !_livraisons);
        }),
        const SizedBox(height: 12),
        _buildCheckbox('A emporter', _emporter, () {
          setState(() => _emporter = !_emporter);
        }),
        const SizedBox(height: 12),
        _buildCheckbox('Réservations', _reservations, () {
          setState(() => _reservations = !_reservations);
        }),
      ],
    );
  }

  Widget _buildDatePickerButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    final displayFormat = DateFormat('dd/MM/yyyy');
    return GestureDetector(
      onTap: _isExporting ? null : onTap,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null ? displayFormat.format(date) : label,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: date != null ? AppColors.textPrimary : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Période',
          style: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Column(
          children: [
            GestureDetector(
              onTap: () => setState(() => _periodOpen = !_periodOpen),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedPeriodLabel,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Icon(
                      _periodOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            if (_periodOpen)
              Container(
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _periodOptions.map((opt) {
                    final isActive = _period == opt['key'];
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _period = opt['key']!;
                          _periodOpen = false;
                        });
                      },
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Text(
                          opt['label']!,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                            color: isActive ? AppColors.accent : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            if (_period == 'date_personnalisee' && !_periodOpen) ...[
              const SizedBox(height: 12),
              _buildDatePickerButton(
                label: 'Date de début',
                date: _startDate,
                onTap: () => _pickDate(isStart: true),
              ),
              const SizedBox(height: 8),
              _buildDatePickerButton(
                label: 'Date de fin',
                date: _endDate,
                onTap: () => _pickDate(isStart: false),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
