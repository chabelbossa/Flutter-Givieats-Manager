import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../../../config/theme.dart';
import '../../../core/responsive.dart';
import '../../../services/auth_provider.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../providers/orders_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../config/translations.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedPeriod = 'all';
  String _selectedType = 'all';
  String _selectedService = 'all';
  Map<String, String>? _customRange;
  bool _showMonthPicker = false;

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static const _typeFilters = [
    _FilterOption('all', 'Tous les types', Icons.inventory_2_outlined),
    _FilterOption('livraison', 'Livraison', Icons.local_shipping_outlined),
    _FilterOption('emporter', 'À emporter', Icons.shopping_bag_outlined),
    _FilterOption('reservation', 'Réservation', Icons.calendar_today_outlined),
    _FilterOption('sur_place', 'Commande table', Icons.qr_code_outlined),
  ];

  static const _serviceFilters = [
    _FilterOption('all', 'Tous les services', Icons.access_time_outlined),
    _FilterOption('petit_dejeuner', 'Petit déjeuner', Icons.coffee_outlined, time: '9h - 11h'),
    _FilterOption('dejeuner', 'Déjeuner', Icons.wb_sunny_outlined, time: '11h - 16h'),
    _FilterOption('happy_hour', 'Happy Hour', Icons.wine_bar_outlined, time: '16h - 18h'),
    _FilterOption('diner', 'Dîner', Icons.dark_mode_outlined, time: '18h - 23h'),
  ];

  static const _periodPresets = [
    _FilterOption('today', "Aujourd'hui", Icons.today),
    _FilterOption('yesterday', 'Hier', Icons.history),
    _FilterOption('week', 'Cette semaine', Icons.date_range),
    _FilterOption('month', 'Ce mois', Icons.calendar_month),
    _FilterOption('last_month', 'Mois dernier', Icons.calendar_view_month),
    _FilterOption('custom', 'Période personnalisée', Icons.tune),
    _FilterOption('all', 'Toute la période', Icons.all_inclusive),
  ];

  static List<String> get _monthsShort => [
    'jan_short', 'feb_short', 'mar_short', 'apr_short', 'may_short', 'jun_short',
    'jul_short', 'aug_short', 'sep_short', 'oct_short', 'nov_short', 'dec_short',
  ].map((k) => AppTranslations.get(k)).toList();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(dashboardProvider.notifier).loadDashboard();
      ref.read(ordersProvider.notifier).loadOrders();
    });
  }

  String _fmt(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _onPeriodChanged(String period) {
    if (period == 'custom') {
      setState(() {
        _selectedPeriod = period;
        _showMonthPicker = true;
      });
      return;
    }
    setState(() => _selectedPeriod = period);
    _reloadDashboard(period);
  }

  void _reloadDashboard(String period) {
    final now = DateTime.now();
    String? dateDebut;
    String? dateFin;

    switch (period) {
      case 'today':
        dateDebut = _fmt(now);
        dateFin = _fmt(now);
        break;
      case 'yesterday':
        final y = now.subtract(const Duration(days: 1));
        dateDebut = _fmt(y);
        dateFin = _fmt(y);
        break;
      case 'week':
        final diff = now.weekday - 1;
        final monday = now.subtract(Duration(days: diff));
        dateDebut = _fmt(monday);
        dateFin = _fmt(now);
        break;
      case 'month':
        dateDebut = _fmt(DateTime(now.year, now.month, 1));
        dateFin = _fmt(now);
        break;
      case 'last_month':
        final first = DateTime(now.year, now.month - 1, 1);
        final last = DateTime(now.year, now.month, 0);
        dateDebut = _fmt(first);
        dateFin = _fmt(last);
        break;
      case 'custom':
        if (_customRange != null) {
          dateDebut = _customRange!['dateFrom'];
          dateFin = _customRange!['dateTo'];
        }
        break;
      case 'all':
      default:
        break;
    }
    ref.read(dashboardProvider.notifier).loadDashboard(dateDebut: dateDebut, dateFin: dateFin);
  }

  void _onCustomRangeSelected(Map<String, String> range) {
    setState(() {
      _customRange = range;
      _selectedPeriod = 'custom';
      _showMonthPicker = false;
    });
    ref.read(dashboardProvider.notifier).loadDashboard(dateDebut: range['dateFrom'], dateFin: range['dateTo']);
  }

  String _getPeriodLabel() {
    if (_selectedPeriod == 'custom' && _customRange != null) {
      final from = DateTime.tryParse(_customRange!['dateFrom'] ?? '');
      final to = DateTime.tryParse(_customRange!['dateTo'] ?? '');
      if (from != null && to != null) {
        return '${_monthsShort[from.month - 1]} ${from.year} → ${_monthsShort[to.month - 1]} ${to.year}';
      }
    }
    return _periodPresets.firstWhere((p) => p.key == _selectedPeriod, orElse: () => _periodPresets.last).label;
  }

  String _formatCurrency(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1).replaceAll('.0', '')} k€';
    }
    return '${value.toStringAsFixed(2)} €';
  }

  String _formatDuration(int minutes) {
    if (minutes >= 60) {
      final h = minutes ~/ 60;
      final m = minutes % 60;
      return m > 0 ? '${h}h ${m}min' : '${h}h';
    }
    return '${minutes} min';
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isTablet = Responsive.isTablet(context);
    final dashboardState = ref.watch(dashboardProvider);
    final ordersState = ref.watch(ordersProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: Responsive.screenPadding(context),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (user != null) ...[
                          Text(
                            '${AppTranslations.get('welcome_hello')} ${user.prenom} 👋',
                            style: AppTextStyles.h1,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppTranslations.get('welcome_subtitle'),
                            style: AppTextStyles.bodySmall,
                          ),
                          const SizedBox(height: 20),
                        ],
                        _buildHeader(dashboardState),
                        const SizedBox(height: 16),
                        _buildFilterBar(),
                        const SizedBox(height: 20),
                        if (dashboardState.error != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF3E0),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFFCC80)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline, color: Color(0xFFE65100), size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Les données affichées peuvent ne pas être à jour',
                                      style: GoogleFonts.nunito(fontSize: 13, color: const Color(0xFFE65100)),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => ref.read(dashboardProvider.notifier).loadDashboard(),
                                    child: Text(
                                      'Actualiser',
                                      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (dashboardState.isLoading && dashboardState.stats == null)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: CircularProgressIndicator(color: AppColors.primary),
                            ),
                          )
                        else ...[
                          _buildKPIGrid(isTablet, dashboardState, ordersState),
                          const SizedBox(height: 24),
                          _buildChartsSection(isTablet, dashboardState),
                          const SizedBox(height: 24),
                          _buildTopMenuSection(ordersState),
                          const SizedBox(height: 24),
                          _buildFeedbackSection(dashboardState),
                          const SizedBox(height: 24),
                          _buildRecentOrdersTable(ordersState),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showMonthPicker)
            _MonthYearPicker(
              dateFrom: _customRange?['dateFrom'],
              dateTo: _customRange?['dateTo'],
              monthsShort: _monthsShort,
              onApply: _onCustomRangeSelected,
              onClose: () => setState(() => _showMonthPicker = false),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(DashboardState dashboardState) {
    final stats = dashboardState.stats;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppTranslations.get('loyalty_revenue'), style: AppTextStyles.h2),
              const SizedBox(height: 2),
              Text(
                '${_getPeriodLabel()} · ${stats?.totalCommandes ?? 0} commandes',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    final enabledModes = ref.watch(restaurantProvider).enabledOrderModes;
    final filteredTypeFilters = _typeFilters.where((f) {
      if (f.key == 'all') return true;
      if (f.key == 'livraison') return enabledModes.contains('livraison');
      if (f.key == 'emporter') return enabledModes.contains('a_emporter');
      if (f.key == 'reservation') return enabledModes.contains('reservation');
      if (f.key == 'sur_place') return enabledModes.contains('reservation');
      return true;
    }).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _DropdownFilterButton(
            value: _selectedPeriod,
            options: _periodPresets,
            onChanged: _onPeriodChanged,
          ),
          const SizedBox(width: 8),
          _DropdownFilterButton(
            value: _selectedType,
            options: filteredTypeFilters,
            onChanged: (v) => setState(() => _selectedType = v),
          ),
          const SizedBox(width: 8),
          _DropdownFilterButton(
            value: _selectedService,
            options: _serviceFilters,
            onChanged: (v) => setState(() => _selectedService = v),
          ),
        ],
      ),
    );
  }

  Widget _buildKPIGrid(bool isTablet, DashboardState dashboardState, OrdersState ordersState) {
    final stats = dashboardState.stats;
    final pendingCount = ordersState.orders.where((o) {
      final e = o.etat.toLowerCase();
      return e.contains('attente') || e.contains('nouvelle');
    }).length;
    final paidCount = ordersState.orders.where((o) => o.prix > 0).length;
    final cancelledCount = stats?.commandesAnnulees ?? ordersState.orders.where((o) => o.isCancelled).length;
    final refusedCount = ordersState.orders.where((o) {
      final e = o.etat.toLowerCase();
      return e.contains('refus');
    }).length;

    final kpis = [
      _KPIData(
        label: AppTranslations.get('orders'),
        value: '${stats?.totalCommandes ?? 0}',
        subtitle: '$pendingCount ${AppTranslations.get("pending")}',
        icon: Icons.shopping_cart_outlined,
        color: const Color(0xFF700CBF),
      ),
      _KPIData(
        label: AppTranslations.get('avg_time'),
        value: _formatDuration(0),
        subtitle: AppTranslations.get('preparation'),
        icon: Icons.access_time_outlined,
        color: const Color(0xFF42A5F5),
      ),
      _KPIData(
        label: AppTranslations.get('revenue'),
        value: _formatCurrency(stats?.chiffreAffaires ?? 0),
        subtitle: '$paidCount ${AppTranslations.get("paid_orders")}',
        icon: Icons.euro_outlined,
        color: const Color(0xFF66BB6A),
      ),
      _KPIData(
        label: AppTranslations.get('avg_basket'),
        value: _formatCurrency(stats?.panierMoyen ?? 0),
        subtitle: AppTranslations.get('per_order'),
        icon: Icons.trending_up_outlined,
        color: const Color(0xFFFF9800),
      ),
      () {
        final rating = (stats?.noteMoyenne ?? 0) > 0 ? stats!.noteMoyenne : null;
        final feedbackNote = dashboardState.randomFeedback?['note'] ?? dashboardState.randomFeedback?['rating'];
        final avgRating = rating ?? (feedbackNote is num ? feedbackNote.toDouble() : null);
        return _KPIData(
          label: AppTranslations.get('avg_rating'),
          value: avgRating != null ? '${avgRating.toStringAsFixed(1)} ★' : '— ★',
          subtitle: avgRating != null ? AppTranslations.get('client_reviews') : AppTranslations.get('no_reviews'),
          icon: Icons.star_outline,
          color: const Color(0xFFFFB74D),
        );
      }(),
      _KPIData(
        label: AppTranslations.get('cancelled'),
        value: '$cancelledCount',
        subtitle: '$refusedCount ${AppTranslations.get("refused")}',
        icon: Icons.cancel_outlined,
        color: const Color(0xFFEF5350),
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isTablet ? 3 : 2,
        childAspectRatio: isTablet ? 2.0 : 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: kpis.length,
      itemBuilder: (context, i) => _buildKPICard(kpis[i]),
    );
  }

  Widget _buildKPICard(_KPIData kpi) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: kpi.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(kpi.icon, color: kpi.color, size: 22),
              ),
              if (kpi.trend != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      kpi.trend! >= 0 ? Icons.arrow_outward : Icons.south_east,
                      size: 14,
                      color: kpi.trend! >= 0 ? AppColors.success : AppColors.error,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '${kpi.trend!.abs()}%',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kpi.trend! >= 0 ? AppColors.success : AppColors.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(kpi.label, style: AppTextStyles.kpiLabel),
              const SizedBox(height: 2),
              Text(kpi.value, style: AppTextStyles.kpiValue),
              if (kpi.subtitle != null)
                Text(
                  kpi.subtitle!,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection(bool isTablet, DashboardState dashboardState) {
    if (isTablet) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _buildTypeBreakdown(dashboardState)),
          const SizedBox(width: 16),
          Expanded(child: _buildServiceBreakdown(dashboardState)),
        ],
      );
    }
    return Column(
      children: [
        _buildTypeBreakdown(dashboardState),
        const SizedBox(height: 16),
        _buildServiceBreakdown(dashboardState),
      ],
    );
  }

  Widget _buildTypeBreakdown(DashboardState dashboardState) {
    final stats = dashboardState.stats;
    final ordersState = ref.watch(ordersProvider);
    final enabledModes = ref.watch(restaurantProvider).enabledOrderModes;
    final livraison = stats?.commandesLivraison ?? 0;
    final emporter = stats?.commandesAEmporter ?? 0;
    final reservationTotal = stats?.commandesReservation ?? 0;
    final surPlace = stats?.commandesSurPlace ?? 0;

    final deliveredReservations = ordersState.orders.where((o) {
      final t = o.type.toLowerCase();
      final e = o.etat.toLowerCase();
      final isReservation = t.contains('reservation') || t.contains('réservation') || t.contains('sur place');
      final isDelivered = e.contains('livré') || e.contains('terminé') || e.contains('archivé') || e.contains('traité');
      return isReservation && isDelivered;
    }).length;
    final reservation = (reservationTotal - deliveredReservations).clamp(0, reservationTotal);

    final allItems = <_ChartItem>[];
    if (enabledModes.contains('livraison')) {
      allItems.add(_ChartItem(AppTranslations.get('delivery'), livraison, const Color(0xFFFF9800), Icons.local_shipping_outlined));
    }
    if (enabledModes.contains('a_emporter')) {
      allItems.add(_ChartItem(AppTranslations.get('takeaway'), emporter, const Color(0xFF66BB6A), Icons.shopping_bag_outlined));
    }
    if (enabledModes.contains('reservation')) {
      allItems.add(_ChartItem(AppTranslations.get('reservation'), reservation, const Color(0xFF2196F3), Icons.calendar_today_outlined));
      allItems.add(_ChartItem('Commande table', surPlace, const Color(0xFF5C6BC0), Icons.qr_code_outlined));
    }
    final items = allItems;
    final total = items.fold<int>(0, (sum, item) => sum + item.count);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('distribution_type'), style: AppTextStyles.h3),
          const SizedBox(height: 20),
          total == 0
              ? SizedBox(
                  height: 200,
                  child: Center(child: Text(AppTranslations.get('no_data'), style: AppTextStyles.bodySmall)),
                )
              : SizedBox(
                  height: 220,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Center(
                          child: SizedBox(
                            width: 160,
                            height: 160,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                CustomPaint(
                                  size: const Size(160, 160),
                                  painter: _DonutChartPainter(
                                    segments: items.map((item) => _DonutSegment(
                                      angle: total > 0 ? item.count / total * 2 * math.pi : 0,
                                      color: item.color,
                                    )).toList(),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$total',
                                      style: GoogleFonts.nunito(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'total',
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        color: AppColors.textTertiary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: items.map((item) {
                            final pct = total > 0 ? (item.count / total * 100).round() : 0;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(item.label, style: AppTextStyles.bodySmall, overflow: TextOverflow.ellipsis),
                                  ),
                                  Text(
                                    '${item.count} ($pct%)',
                                    style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildServiceBreakdown(DashboardState dashboardState) {
    final items = [
      const _BarItem('Petit déj.', Icons.coffee_outlined, Color(0xFFFFB74D), 0),
      const _BarItem('Déjeuner', Icons.wb_sunny_outlined, Color(0xFFFF9800), 0),
      const _BarItem('Happy Hour', Icons.wine_bar_outlined, Color(0xFFAB47BC), 0),
      const _BarItem('Dîner', Icons.dark_mode_outlined, Color(0xFF5C6BC0), 0),
    ];

    final total = items.fold<int>(0, (sum, item) => sum + item.count);
    final effectiveTotal = total > 0 ? total : 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('distribution_service'), style: AppTextStyles.h3),
          const SizedBox(height: 20),
          ...items.map((item) {
            final pct = (item.count / effectiveTotal * 100).round();
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(item.icon, size: 16, color: item.color),
                          const SizedBox(width: 8),
                          Text(item.label, style: AppTextStyles.body),
                        ],
                      ),
                      Text(
                        '${item.count}',
                        style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct / 100,
                      minHeight: 6,
                      backgroundColor: AppColors.border,
                      valueColor: AlwaysStoppedAnimation<Color>(item.color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTopMenuSection(OrdersState ordersState) {
    final menuCounts = <String, _MenuItemData>{};
    for (final order in ordersState.orders) {
      for (final item in order.repas) {
        if (menuCounts.containsKey(item.nom)) {
          menuCounts[item.nom] = _MenuItemData(
            name: item.nom,
            count: menuCounts[item.nom]!.count + item.quantite,
            revenue: menuCounts[item.nom]!.revenue + (item.prix * item.quantite),
          );
        } else {
          menuCounts[item.nom] = _MenuItemData(
            name: item.nom,
            count: item.quantite,
            revenue: item.prix * item.quantite,
          );
        }
      }
    }

    final sorted = menuCounts.values.toList()..sort((a, b) => b.count.compareTo(a.count));
    final isTablet = Responsive.isTablet(context);

    final topItems = sorted.take(12).toList();
    final chunk1 = topItems.length >= 3 ? topItems.sublist(0, 3) : topItems;
    final chunk2 = topItems.length >= 6 ? topItems.sublist(3, 6) : (topItems.length > 3 ? topItems.sublist(3) : <_MenuItemData>[]);
    final chunk3 = topItems.length >= 9 ? topItems.sublist(6, 9) : (topItems.length > 6 ? topItems.sublist(6) : <_MenuItemData>[]);
    final chunk4 = topItems.length >= 12 ? topItems.sublist(9, 12) : (topItems.length > 9 ? topItems.sublist(9) : <_MenuItemData>[]);

    List<Map<String, dynamic>> _toMapList(List<_MenuItemData> items) =>
        items.map((i) => {'name': i.name, 'count': i.count, 'revenue': i.revenue} as Map<String, dynamic>).toList();

    final categories = [
      {
        'key': 'top_1',
        'label': 'Top Plats',
        'icon': Icons.lunch_dining,
        'color': const Color(0xFFFF9800),
        'items': chunk1.isNotEmpty ? _toMapList(chunk1) : [{'name': 'Aucune donnée', 'count': 0, 'revenue': 0.0}],
      },
      {
        'key': 'top_2',
        'label': 'Populaires',
        'icon': Icons.restaurant,
        'color': const Color(0xFF43A047),
        'items': chunk2.isNotEmpty ? _toMapList(chunk2) : [{'name': 'Aucune donnée', 'count': 0, 'revenue': 0.0}],
      },
      {
        'key': 'top_3',
        'label': 'Tendances',
        'icon': Icons.cake,
        'color': const Color(0xFFE91E63),
        'items': chunk3.isNotEmpty ? _toMapList(chunk3) : [{'name': 'Aucune donnée', 'count': 0, 'revenue': 0.0}],
      },
      {
        'key': 'top_4',
        'label': 'Autres',
        'icon': Icons.local_drink,
        'color': const Color(0xFF2196F3),
        'items': chunk4.isNotEmpty ? _toMapList(chunk4) : [{'name': 'Aucune donnée', 'count': 0, 'revenue': 0.0}],
      },
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('top_menu'), style: AppTextStyles.h3),
          const SizedBox(height: 4),
          Text(AppTranslations.get('perf_category'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isTablet ? 2 : 1,
              childAspectRatio: isTablet ? 1.3 : 1.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, catIndex) {
              final cat = categories[catIndex];
              final catColor = cat['color'] as Color;
              final catItems = cat['items'] as List<Map<String, dynamic>>;
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(cat['icon'] as IconData, size: 20, color: catColor),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: Text(cat['label'] as String, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: Column(
                        children: catItems.asMap().entries.map((entry) {
                          final rank = entry.key + 1;
                          final item = entry.value;
                          return Expanded(
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: rank == 1 ? catColor.withValues(alpha: 0.08) : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: rank == 1 ? catColor.withValues(alpha: 0.3) : AppColors.border.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22, height: 22,
                                    decoration: BoxDecoration(
                                      color: rank == 1 ? catColor : catColor.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text('$rank', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: rank == 1 ? Colors.white : catColor)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(item['name'] as String, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                                  Text('${item['count']}x', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textTertiary)),
                                  const SizedBox(width: 6),
                                  Text(_formatCurrency((item['revenue'] as num).toDouble()), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: catColor)),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection(DashboardState dashboardState) {
    final feedback = dashboardState.randomFeedback;
    final comment = dashboardState.randomComment;
    if (feedback == null && comment == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppTranslations.get('daily_reviews'), style: AppTextStyles.h3),
          const SizedBox(height: 16),
          if (feedback != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFB74D).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.star_rounded, color: Color(0xFFFFB74D), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            (feedback['clientNom'] ?? feedback['nom'] ?? 'Client').toString(),
                            style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          ...List.generate(
                            _toInt(feedback['note'] ?? feedback['rating'] ?? 5),
                            (_) => const Icon(Icons.star, size: 14, color: Color(0xFFFFB74D)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (feedback['commentaire'] ?? feedback['message'] ?? '').toString(),
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (comment != null && feedback != null) const Divider(height: 24),
          if (comment != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.chat_bubble_outline, color: AppColors.info, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (comment['clientNom'] ?? comment['nom'] ?? 'Client').toString(),
                        style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (comment['contenu'] ?? comment['message'] ?? '').toString(),
                        style: AppTextStyles.body,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecentOrdersTable(OrdersState ordersState) {
    final recentOrders = ordersState.orders.take(10).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTranslations.get('recent_orders'), style: AppTextStyles.h3),
              TextButton(
                onPressed: () {},
                child: Text(AppTranslations.get('see_all')),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (ordersState.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            )
          else if (recentOrders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text(AppTranslations.get('no_recent_orders'), style: AppTextStyles.bodySmall)),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.background),
                headingTextStyle: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
                dataTextStyle: GoogleFonts.nunito(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
                columnSpacing: 20,
                horizontalMargin: 8,
                columns: [
                  const DataColumn(label: Text('N°')),
                  const DataColumn(label: Text('Client')),
                  DataColumn(label: Text(AppTranslations.get('type'))),
                  DataColumn(label: Text(AppTranslations.get('date'))),
                  DataColumn(label: Text(AppTranslations.get('amount'))),
                  DataColumn(label: Text(AppTranslations.get('status'))),
                ],
                rows: recentOrders.map((order) {
                  final typeColor = _getTypeColor(order.type);
                  final statusColor = _getStatusColor(order.etat);
                  final statusBg = _getStatusBgColor(order.etat);

                  return DataRow(
                    cells: [
                      DataCell(Text(
                        order.numeroCommande.isNotEmpty ? order.numeroCommande : order.id,
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 13),
                      )),
                      DataCell(Text(order.client)),
                      DataCell(_buildTypeBadge(order.typeLabel, typeColor)),
                      DataCell(Text(
                        '${order.date.day.toString().padLeft(2, '0')}/${order.date.month.toString().padLeft(2, '0')}/${order.date.year}',
                        style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
                      )),
                      DataCell(Text(
                        _formatCurrency(order.prix),
                        style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 13),
                      )),
                      DataCell(_buildStatusBadge(order.etat, statusColor, statusBg)),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Widget _buildStatusBadge(String status, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: color),
      ),
    );
  }

  Color _getTypeColor(String type) {
    final t = type.toLowerCase();
    if (t.contains('emporter')) return AppColors.success;
    if (t.contains('reservation') || t.contains('réservation')) return AppColors.info;
    if (t.contains('sur_place')) return const Color(0xFF5C6BC0);
    return AppColors.accent;
  }

  Color _getStatusColor(String status) {
    final e = status.toLowerCase();
    if (e.contains('annul')) return AppColors.error;
    if (e.contains('livr') || e.contains('termin') || e.contains('archiv')) return AppColors.success;
    if (e.contains('accept') || e.contains('prépar')) return AppColors.info;
    if (e.contains('nouvelle') || e.contains('attente')) return AppColors.accent;
    return AppColors.textSecondary;
  }

  Color _getStatusBgColor(String status) {
    final e = status.toLowerCase();
    if (e.contains('annul')) return AppColors.errorLight;
    if (e.contains('livr') || e.contains('termin') || e.contains('archiv')) return AppColors.successLight;
    if (e.contains('accept') || e.contains('prépar')) return AppColors.infoLight;
    if (e.contains('nouvelle') || e.contains('attente')) return AppColors.warningLight;
    return AppColors.background;
  }
}

class _FilterOption {
  final String key;
  final String label;
  final IconData icon;
  final String? time;

  const _FilterOption(this.key, this.label, this.icon, {this.time});
}

class _KPIData {
  final String label;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;
  final double? trend;
  const _KPIData({
    required this.label,
    required this.value,
    this.subtitle,
    required this.icon,
    required this.color,
    // ignore: unused_element_parameter
    this.trend,
  });
}

class _ChartItem {
  final String label;
  final int count;
  final Color color;
  final IconData icon;

  const _ChartItem(this.label, this.count, this.color, this.icon);
}

class _BarItem {
  final String label;
  final IconData icon;
  final Color color;
  final int count;

  const _BarItem(this.label, this.icon, this.color, this.count);
}

class _MenuItemData {
  final String name;
  final int count;
  final double revenue;

  const _MenuItemData({required this.name, required this.count, required this.revenue});
}

class _DropdownFilterButton extends StatefulWidget {
  final String value;
  final List<_FilterOption> options;
  final ValueChanged<String> onChanged;

  const _DropdownFilterButton({
    required this.value,
    required this.options,
    required this.onChanged,
  });

  @override
  State<_DropdownFilterButton> createState() => _DropdownFilterButtonState();
}

class _DropdownFilterButtonState extends State<_DropdownFilterButton> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _toggle() {
    if (_isOpen) {
      _close();
    } else {
      _open();
    }
  }

  void _open() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _close,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox.expand(),
            ),
          ),
          Positioned(
            width: 220,
            child: CompositedTransformFollower(
              link: _layerLink,
              offset: Offset(0, size.height + 4),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(12),
                shadowColor: Colors.black26,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: widget.options.map((opt) {
                      final isActive = opt.key == widget.value;
                      return InkWell(
                        onTap: () {
                          widget.onChanged(opt.key);
                          _close();
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isActive ? AppColors.primary.withValues(alpha: 0.08) : null,
                          ),
                          child: Row(
                            children: [
                              Icon(opt.icon, size: 16, color: isActive ? AppColors.primary : AppColors.textSecondary),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  opt.label,
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                                    color: isActive ? AppColors.primary : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              if (opt.time != null)
                                Text(
                                  opt.time!,
                                  style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                                ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _close() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _isOpen = false);
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = widget.options.firstWhere(
      (o) => o.key == widget.value,
      orElse: () => widget.options.first,
    );

    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggle,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _isOpen ? AppColors.primary : AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected.icon, size: 16, color: _isOpen ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 6),
              Text(
                selected.label,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: _isOpen ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.expand_more,
                size: 16,
                color: _isOpen ? AppColors.primary : AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutSegment {
  final double angle;
  final Color color;
  const _DonutSegment({required this.angle, required this.color});
}

class _DonutChartPainter extends CustomPainter {
  final List<_DonutSegment> segments;

  _DonutChartPainter({required this.segments});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 22.0;
    const gap = 0.04;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    double startAngle = -math.pi / 2;

    for (final segment in segments) {
      if (segment.angle > 0) {
        paint.color = segment.color;
        final sweepAngle = segment.angle > gap * 2 ? segment.angle - gap : segment.angle;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
          startAngle + gap / 2,
          sweepAngle,
          false,
          paint,
        );
      }
      startAngle += segment.angle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    if (oldDelegate.segments.length != segments.length) return true;
    for (int i = 0; i < segments.length; i++) {
      if (oldDelegate.segments[i].angle != segments[i].angle ||
          oldDelegate.segments[i].color != segments[i].color) {
        return true;
      }
    }
    return false;
  }
}

class _MonthYearPicker extends StatefulWidget {
  final String? dateFrom;
  final String? dateTo;
  final List<String> monthsShort;
  final void Function(Map<String, String>) onApply;
  final VoidCallback onClose;

  const _MonthYearPicker({
    this.dateFrom,
    this.dateTo,
    required this.monthsShort,
    required this.onApply,
    required this.onClose,
  });

  @override
  State<_MonthYearPicker> createState() => _MonthYearPickerState();
}

class _MonthYearPickerState extends State<_MonthYearPicker> {
  late int _viewYear;
  late int _selFromYear;
  late int _selFromMonth;
  late int _selToYear;
  late int _selToMonth;
  bool _selectingEnd = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewYear = now.year;
    if (widget.dateFrom != null) {
      final d = DateTime.tryParse(widget.dateFrom!);
      if (d != null) {
        _selFromYear = d.year;
        _selFromMonth = d.month - 1;
      } else {
        _selFromYear = now.year;
        _selFromMonth = now.month - 1;
      }
    } else {
      _selFromYear = now.year;
      _selFromMonth = now.month - 1;
    }
    if (widget.dateTo != null) {
      final d = DateTime.tryParse(widget.dateTo!);
      if (d != null) {
        _selToYear = d.year;
        _selToMonth = d.month - 1;
      } else {
        _selToYear = now.year;
        _selToMonth = now.month - 1;
      }
    } else {
      _selToYear = now.year;
      _selToMonth = now.month - 1;
    }
  }

  void _handleMonthClick(int month) {
    setState(() {
      if (!_selectingEnd) {
        _selFromYear = _viewYear;
        _selFromMonth = month;
        _selToYear = _viewYear;
        _selToMonth = month;
        _selectingEnd = true;
      } else {
        final fromVal = _selFromYear * 12 + _selFromMonth;
        final toVal = _viewYear * 12 + month;
        if (toVal < fromVal) {
          _selToYear = _selFromYear;
          _selToMonth = _selFromMonth;
          _selFromYear = _viewYear;
          _selFromMonth = month;
        } else {
          _selToYear = _viewYear;
          _selToMonth = month;
        }
        _selectingEnd = false;
      }
    });
  }

  bool _isInRange(int month) {
    final val = _viewYear * 12 + month;
    final fromVal = _selFromYear * 12 + _selFromMonth;
    final toVal = _selToYear * 12 + _selToMonth;
    return val >= fromVal && val <= toVal;
  }

  bool _isStart(int month) => _viewYear == _selFromYear && month == _selFromMonth;
  bool _isEnd(int month) => _viewYear == _selToYear && month == _selToMonth;

  void _handleApply() {
    final from = DateTime(_selFromYear, _selFromMonth + 1, 1);
    final to = DateTime(_selToYear, _selToMonth + 2, 0);
    final fmt = (DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    widget.onApply({'dateFrom': fmt(from), 'dateTo': fmt(to)});
  }

  @override
  Widget build(BuildContext context) {
    final fromLabel = '${widget.monthsShort[_selFromMonth]} $_selFromYear';
    final toLabel = '${widget.monthsShort[_selToMonth]} $_selToYear';

    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black38,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: () => setState(() => _viewYear--),
                      ),
                      Text(
                        '$_viewYear',
                        style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: () => setState(() => _viewYear++),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$fromLabel → $toLabel',
                    style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      childAspectRatio: 2.0,
                      crossAxisSpacing: 6,
                      mainAxisSpacing: 6,
                    ),
                    itemCount: 12,
                    itemBuilder: (context, idx) {
                      final inRange = _isInRange(idx);
                      final isStart = _isStart(idx);
                      final isEnd = _isEnd(idx);
                      return GestureDetector(
                        onTap: () => _handleMonthClick(idx),
                        child: Container(
                          decoration: BoxDecoration(
                            color: (isStart || isEnd)
                                ? AppColors.primary
                                : inRange
                                    ? AppColors.primary.withValues(alpha: 0.1)
                                    : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.monthsShort[idx],
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: (isStart || isEnd) ? FontWeight.w700 : FontWeight.w500,
                              color: (isStart || isEnd) ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: widget.onClose,
                        child: Text(
                          AppTranslations.get('cancel'),
                          style: GoogleFonts.nunito(color: AppColors.textSecondary),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _handleApply,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        ),
                        child: Text(AppTranslations.get('apply'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
