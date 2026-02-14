import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';

class _CTAData {
  final String label;
  final Color color;
  final Color textColor;
  final bool disabled;
  final bool outlined;
  final bool cancelled;

  const _CTAData({
    required this.label,
    required this.color,
    required this.textColor,
    this.disabled = false,
    this.outlined = false,
    this.cancelled = false,
  });
}

class OrderCard extends StatefulWidget {
  final Order order;
  final VoidCallback? onTap;
  final Color? statusColor;
  final bool compact;

  const OrderCard({
    super.key,
    required this.order,
    this.onTap,
    this.statusColor,
    this.compact = false,
  });

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  static List<String> get _monthsShort => [
    'jan_short', 'feb_short', 'mar_short', 'apr_short', 'may_short', 'jun_short',
    'jul_short', 'aug_short', 'sep_short', 'oct_short', 'nov_short', 'dec_short',
  ].map((k) => AppTranslations.get(k)).toList();

  Timer? _timerInterval;
  String _timerDisplay = '00:00';
  Color _timerColor = const Color(0xFF4CAF50);

  Order get order => widget.order;

  Color get _accentColor {
    final t = order.type.toLowerCase();
    if (t.contains('livraison')) return const Color(0xFFFF9800);
    if (t.contains('emporter')) return const Color(0xFF4CAF50);
    if (t.contains('réservation') || t.contains('reservation')) return const Color(0xFF2196F3);
    return const Color(0xFFFF9800);
  }

  bool get _isReservation {
    final t = order.type.toLowerCase();
    return t.contains('réservation') || t.contains('reservation');
  }

  bool get _isDelivery => order.type.toLowerCase().contains('livraison');

  bool get _isTakeaway => order.type.toLowerCase().contains('emporter');

  bool get _isCancelled {
    final ef = (order.etatFacture ?? '').toLowerCase();
    return ef.contains('annul') && !order.etat.toLowerCase().contains('traité');
  }

  bool get _isServiceLate {
    final ds = order.dateService ?? order.reservationPour;
    if (ds == null) return false;
    return ds.isBefore(DateTime.now()) && !order.etat.toLowerCase().contains('traité');
  }

  bool get _isExpiredNotAccepted {
    if (!order.etat.toLowerCase().contains('nouvelle')) return false;
    final ds = order.dateService ?? order.reservationPour;
    if (ds == null) return false;
    return ds.add(const Duration(minutes: 120)).isBefore(DateTime.now());
  }

  bool get _isWaitingPrep => order.etat.toLowerCase().contains('en attente de préparation');

  bool get _isServiceActive => _isReservation && order.serviceStatus == 'service_demarre';

  @override
  void initState() {
    super.initState();
    if (_isServiceActive) {
      _startTimer();
    }
  }

  @override
  void didUpdateWidget(OrderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isServiceActive && _timerInterval == null) {
      _startTimer();
    } else if (!_isServiceActive && _timerInterval != null) {
      _timerInterval?.cancel();
      _timerInterval = null;
    }
  }

  @override
  void dispose() {
    _timerInterval?.cancel();
    super.dispose();
  }

  void _startTimer() {
    final startTime = order.serviceStartedAt ?? DateTime.now().millisecondsSinceEpoch;
    final dur = order.serviceDurationMin ?? 45;
    final extra = order.serviceExtraMin ?? 0;

    void update() {
      final elapsed = ((DateTime.now().millisecondsSinceEpoch - startTime) / 1000).floor();
      final mins = elapsed ~/ 60;
      final secs = elapsed % 60;
      final totalSec = (dur + extra) * 60;
      final remaining = totalSec - elapsed;

      Color color;
      if (remaining <= 0 || mins >= 45) {
        color = const Color(0xFFF44336);
      } else if (remaining <= 10 * 60 || mins >= 30) {
        color = const Color(0xFFFF9800);
      } else {
        color = const Color(0xFF4CAF50);
      }

      if (mounted) {
        setState(() {
          _timerDisplay = '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
          _timerColor = color;
        });
      }
    }

    update();
    _timerInterval = Timer.periodic(const Duration(seconds: 1), (_) => update());
  }

  String _formatCardDate(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final orderDay = DateTime(dt.year, dt.month, dt.day);
    if (orderDay == today) return AppTranslations.get('today');
    return 'Le ${dt.day} ${_monthsShort[dt.month - 1]} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String? _formatServiceDate() {
    if (order.reservationPour == null) return null;
    final d = order.reservationPour!;
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    final month = _monthsShort[d.month - 1];
    if (order.isGrouped) {
      return '${AppTranslations.get('for_date')} ${d.day} $month ${d.year} ${AppTranslations.get('at_time')} $h:$m';
    }
    return '${AppTranslations.get('for_date')} ${d.day} $month ${d.year} ${AppTranslations.get('from_time')} $h:$m';
  }

  int get _mealCount => order.repas.fold(0, (sum, r) => sum + r.quantite);

  ({Color bg, Color text})? get _statusBadgeColors {
    if (order.etatFacture == null) return null;
    final etat = order.etatFacture!.toLowerCase();
    if (etat.contains('payée') || etat.contains('payee')) {
      return (bg: const Color(0xFFE8F5E9), text: const Color(0xFF2E7D32));
    }
    if (etat.contains('no-show')) {
      return (bg: const Color(0xFFFFF3E0), text: const Color(0xFFE65100));
    }
    if (etat.contains('annulée') || etat.contains('annulee') || etat.contains('annulé')) {
      return (bg: const Color(0xFFE3F2FD), text: const Color(0xFF1565C0));
    }
    if (etat.contains('attente')) {
      return (bg: const Color(0xFFFFF3E0), text: const Color(0xFFE65100));
    }
    return (bg: const Color(0xFFF5F5F5), text: const Color(0xFF9E9E9E));
  }

  ({Color bg, Color text}) get _typeBadgeColors {
    final t = order.type.toLowerCase();
    if (t.contains('livraison')) {
      return (bg: const Color(0xFFF3E5F5), text: const Color(0xFF7B1FA2));
    }
    if (t.contains('emporter')) {
      return (bg: const Color(0xFFFFF3E0), text: const Color(0xFFE65100));
    }
    if (t.contains('réservation') || t.contains('reservation')) {
      return (bg: const Color(0xFFFCE4EC), text: const Color(0xFFC2185B));
    }
    return (bg: const Color(0xFFF5F5F5), text: const Color(0xFF9E9E9E));
  }

  IconData get _typeIcon {
    final t = order.type.toLowerCase();
    if (t.contains('livraison')) return Icons.local_shipping;
    if (t.contains('emporter')) return Icons.shopping_bag_outlined;
    if (t.contains('réservation') || t.contains('reservation')) return Icons.calendar_today;
    return Icons.restaurant;
  }

  _CTAData get _cta {
    final type = order.type.toLowerCase();
    final etat = order.etat.toLowerCase();
    final isGrouped = order.isGrouped;

    if (_isExpiredNotAccepted) {
      return _CTAData(label: AppTranslations.get('order_refused_expired'), color: const Color(0xFFE53935), textColor: Colors.white, cancelled: true);
    }

    if (_isCancelled) {
      return _CTAData(label: AppTranslations.get('archive_order'), color: const Color(0xFF9E9E9E), textColor: Colors.white, cancelled: true);
    }

    if (_isWaitingPrep) {
      return _CTAData(label: AppTranslations.get('waiting_preparation'), color: const Color(0xFF9E9E9E), textColor: Colors.white, disabled: true);
    }

    if (type.contains('réservation') || type.contains('reservation')) {
      if (etat.contains('nouvelle')) return _CTAData(label: AppTranslations.get('accept_reservation_q'), color: const Color(0xFF700CBF), textColor: Colors.white);
      if (etat.contains('traiter')) return _CTAData(label: AppTranslations.get('preparing_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
      if (etat.contains('service')) {
        final ss = order.serviceStatus ?? '';
        if (ss == 'service_demarre') return _CTAData(label: AppTranslations.get('close_service_q'), color: const Color(0xFFF44336), textColor: Colors.white);
        return _CTAData(label: AppTranslations.get('served_client_q'), color: const Color(0xFF700CBF), textColor: Colors.white);
      }
      if (etat.contains('traité')) return _CTAData(label: AppTranslations.get('reservation_done'), color: const Color(0xFF9E9E9E), textColor: Colors.white);
      return _CTAData(label: AppTranslations.get('see_reservation'), color: const Color(0xFF700CBF), textColor: Colors.white);
    }

    if (type.contains('livraison')) {
      if (isGrouped) {
        if (etat.contains('nouvelle')) return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
        if (etat.contains('traiter')) return _CTAData(label: AppTranslations.get('preparing_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
        if (etat.contains('service')) {
          final ss = order.serviceStatus ?? '';
          if (ss == 'en_livraison') return _CTAData(label: AppTranslations.get('track_order'), color: const Color(0xFF4CAF50), textColor: Colors.white);
          if (ss == 'attente_livreur') return _CTAData(label: AppTranslations.get('driver_handover_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
          return _CTAData(label: AppTranslations.get('is_ready_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
        }
        if (etat.contains('traité')) return _CTAData(label: AppTranslations.get('archive_order_arrow'), color: const Color(0xFF9E9E9E), textColor: Colors.white);
        return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
      }
      if (order.emergency && etat.contains('traiter')) {
        return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFF4CAF50), textColor: Colors.white);
      }
      if (etat.contains('nouvelle')) return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
      if (etat.contains('traiter')) return _CTAData(label: AppTranslations.get('preparing_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
      if (etat.contains('service')) {
        final ss = order.serviceStatus ?? '';
        if (ss == 'en_livraison') return _CTAData(label: AppTranslations.get('track_order'), color: const Color(0xFF4CAF50), textColor: const Color(0xFF4CAF50), outlined: true);
        if (ss == 'attente_livreur') return _CTAData(label: AppTranslations.get('driver_handover_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
        return _CTAData(label: AppTranslations.get('is_ready_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
      }
      if (etat.contains('traité')) return _CTAData(label: AppTranslations.get('archive_order_arrow'), color: const Color(0xFF9E9E9E), textColor: const Color(0xFF9E9E9E), outlined: true);
      return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
    }

    if (type.contains('emporter')) {
      if (etat.contains('nouvelle')) return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
      if (etat.contains('traiter')) return _CTAData(label: AppTranslations.get('preparing_q'), color: const Color(0xFFFF9800), textColor: Colors.white);
      if (etat.contains('service')) {
        final ss = order.serviceStatus ?? '';
        if (ss == 'en_preparation') return _CTAData(label: AppTranslations.get('in_preparation'), color: const Color(0xFFFF9800), textColor: Colors.white);
        if (ss == 'pret_a_recuperer') return _CTAData(label: AppTranslations.get('ready_pickup'), color: const Color(0xFF4CAF50), textColor: Colors.white);
        return _CTAData(label: AppTranslations.get('in_preparation'), color: const Color(0xFFFF9800), textColor: Colors.white);
      }
      if (etat.contains('traité')) return _CTAData(label: AppTranslations.get('order_picked_up'), color: const Color(0xFF9E9E9E), textColor: const Color(0xFF9E9E9E), outlined: true);
      return _CTAData(label: AppTranslations.get('accept_order_q'), color: const Color(0xFFFF9800), textColor: const Color(0xFFFF9800), outlined: true);
    }

    return _CTAData(label: AppTranslations.get('see_order'), color: const Color(0xFF700CBF), textColor: const Color(0xFF700CBF), outlined: true);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accentColor;
    final expired = _isExpiredNotAccepted;
    final cancelled = _isCancelled || expired;
    final borderColor = expired ? const Color(0xFFE53935) : (cancelled ? const Color(0xFF9E9E9E) : accent);

    return Padding(
      padding: EdgeInsets.only(bottom: widget.compact ? 6 : 10),
      child: Opacity(
        opacity: cancelled ? 0.85 : 1.0,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          elevation: 1,
          shadowColor: Colors.black12,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(14),
                          bottomLeft: Radius.circular(14),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: widget.compact ? const EdgeInsets.fromLTRB(12, 12, 12, 10) : const EdgeInsets.fromLTRB(16, 16, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (_isDelivery)
                              _buildDeliveryLayout(cancelled)
                            else if (_isReservation)
                              _buildReservationLayout(cancelled)
                            else if (_isTakeaway)
                              _buildTakeawayLayout(cancelled)
                            else
                              _buildGenericLayout(),
                            const SizedBox(height: 8),
                            _buildCTAButton(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryLayout(bool cancelled) {
    final dateLabel = _formatCardDate(order.date);
    final timeLabel = order.heure ?? _formatTime(order.date);
    final serviceDate = _formatServiceDate();
    final statusBadge = _statusBadgeColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${AppTranslations.get('order_word')} ${order.numeroCommande}',
                style: GoogleFonts.nunito(fontSize: widget.compact ? 14 : 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.2),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (statusBadge != null && order.etatFacture != null)
              _buildStatusBadge(order.etatFacture!, statusBadge.bg, statusBadge.text),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('$dateLabel, $timeLabel', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
            const SizedBox(width: 12),
            Flexible(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(children: [
                  TextSpan(text: '${AppTranslations.get('name')}: ', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  TextSpan(text: order.client, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ]),
              ),
            ),
          ],
        ),
        if (order.telephone.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RichText(
              text: TextSpan(children: [
                TextSpan(text: '${AppTranslations.get('phone_number_label')} ', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                TextSpan(text: order.telephone, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textTertiary)),
              ]),
            ),
          ),
        if (order.emergency && !cancelled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(AppTranslations.get('right_now_emergency'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.error)),
            ),
          ),
        if (_isServiceLate && !cancelled && !_isExpiredNotAccepted && order.etat.toLowerCase().contains('nouvelle'))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFCC02)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_filled, size: 12, color: Color(0xFFE65100)),
                  const SizedBox(width: 4),
                  Text(AppTranslations.get('order_late'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFE65100))),
                ],
              ),
            ),
          ),
        if (serviceDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(serviceDate, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
        if (!cancelled && order.repas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _buildMealsPreview(),
          ),
        if (order.commentaire != null && order.commentaire!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _buildCommentBox(const Color(0xFFF3E5F5)),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${order.prix.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.accent)),
            if (order.isGrouped)
              Text(AppTranslations.get('grouped_order_lower'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success, fontStyle: FontStyle.italic)),
          ],
        ),
      ],
    );
  }

  Widget _buildReservationLayout(bool cancelled) {
    final dateLabel = _formatCardDate(order.date);
    final timeLabel = order.heure ?? _formatTime(order.date);
    final serviceDate = _formatServiceDate();
    final statusBadge = _statusBadgeColors;
    final hasRepas = order.repas.isNotEmpty;
    final cardTitle = hasRepas ? '${AppTranslations.get('order_word')} ${order.numeroCommande}' : '${AppTranslations.get('reservation_word')} ${order.numeroCommande}';
    final isAttenteChoix = (order.etatFacture ?? '').toLowerCase().contains('attente du choix');
    final nbPersonnes = order.nombrePersonnes ?? 1;
    final depositPerPerson = order.empreinteCB ?? 5;
    final depositTotal = depositPerPerson * nbPersonnes;
    final hasQrCode = order.qrCode != null && order.qrCode!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                cardTitle,
                style: GoogleFonts.nunito(fontSize: widget.compact ? 14 : 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.2),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (statusBadge != null && order.etatFacture != null)
              _buildStatusBadge(order.etatFacture!, statusBadge.bg, statusBadge.text),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('$dateLabel, $timeLabel', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
            const SizedBox(width: 12),
            Flexible(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(children: [
                  TextSpan(text: '${AppTranslations.get('name')}: ', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  TextSpan(text: order.client, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ]),
              ),
            ),
          ],
        ),
        if (order.telephone.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RichText(
              text: TextSpan(children: [
                TextSpan(text: '${AppTranslations.get('phone_number_label')} ', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                TextSpan(text: order.telephone, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textTertiary)),
              ]),
            ),
          ),
        if (serviceDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(serviceDate, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (order.nombrePersonnes != null)
                    Text('${order.nombrePersonnes} ${nbPersonnes > 1 ? AppTranslations.get('guests_plural') : AppTranslations.get('guest_singular')}', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                  if (order.tableNumber != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(6)),
                      child: Text('Table ${order.tableNumber}', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF16A34A))),
                    ),
                  if (hasQrCode)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
                      child: Text(AppTranslations.get('qr_table'), style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                    ),
                  if (isAttenteChoix)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.credit_card, size: 13, color: Color(0xFFE65100)),
                          const SizedBox(width: 5),
                          Text('${AppTranslations.get('cb_imprint')} ${depositPerPerson.toStringAsFixed(0)}€/pers. (${depositTotal.toStringAsFixed(2)}€)', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFE65100))),
                        ],
                      ),
                    )
                  else
                    Text('${order.prix.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.accent)),
                ],
              ),
            ),
            if (order.isGrouped)
              Text(AppTranslations.get('grouped_order_lower'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.success, fontStyle: FontStyle.italic)),
          ],
        ),
        if (order.terrasse == true)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFE082)),
              ),
              child: Text(AppTranslations.get('terrace_if_possible'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFF57F17))),
            ),
          ),
        if (order.listeAttente == true)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFCC80)),
              ),
              child: Text(
                '${AppTranslations.get('on_waitlist')} (${order.listeAttentePosition ?? 1}${(order.listeAttentePosition ?? 1) == 1 ? 'er' : 'ème'} ${AppTranslations.get('on_of')} ${order.listeAttenteTotale ?? 10})',
                style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFFE65100)),
              ),
            ),
          ),
        if (_isServiceActive)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _timerColor, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.access_time, size: 14, color: _timerColor),
                  const SizedBox(width: 6),
                  Text(_timerDisplay, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: _timerColor)),
                  const SizedBox(width: 6),
                  Text(AppTranslations.get('in_service_label'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTakeawayLayout(bool cancelled) {
    final dateLabel = _formatCardDate(order.date);
    final timeLabel = order.heure ?? _formatTime(order.date);
    final serviceDate = _formatServiceDate();
    final statusBadge = _statusBadgeColors;
    final isSolidaire = order.repasSolidaire == true;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${AppTranslations.get('order_word')} ${order.numeroCommande}',
                style: GoogleFonts.nunito(fontSize: widget.compact ? 14 : 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary, letterSpacing: -0.2),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSolidaire)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
                      child: Text(AppTranslations.get('solidarity_meal'), style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: const Color(0xFF2E7D32))),
                    ),
                  ),
                if (statusBadge != null && order.etatFacture != null)
                  _buildStatusBadge(order.etatFacture!, statusBadge.bg, statusBadge.text),
              ],
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text('$dateLabel, $timeLabel', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontWeight: FontWeight.w500)),
            const SizedBox(width: 12),
            Flexible(
              child: RichText(
                overflow: TextOverflow.ellipsis,
                text: TextSpan(children: [
                  TextSpan(text: '${AppTranslations.get('name')}: ', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  TextSpan(text: order.client, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
                ]),
              ),
            ),
          ],
        ),
        if (order.telephone.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: RichText(
              text: TextSpan(children: [
                TextSpan(text: '${AppTranslations.get('phone_number_label')} ', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                TextSpan(text: order.telephone, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textTertiary)),
              ]),
            ),
          ),
        if (order.emergency && !cancelled)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(AppTranslations.get('right_now_emergency'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.error)),
            ),
          ),
        if (_isServiceLate && !cancelled && !_isExpiredNotAccepted && order.etat.toLowerCase().contains('nouvelle'))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFFFCC02)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time_filled, size: 12, color: Color(0xFFE65100)),
                  const SizedBox(width: 4),
                  Text(AppTranslations.get('order_late'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFFE65100))),
                ],
              ),
            ),
          ),
        if (serviceDate != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(serviceDate, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
        if (!cancelled && order.repas.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: _buildMealsPreview(),
          ),
        if (order.commentaire != null && order.commentaire!.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: _buildCommentBox(const Color(0xFFFFF8F0)),
          ),
        const SizedBox(height: 4),
        Text('${order.prix.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.accent)),
      ],
    );
  }

  Widget _buildGenericLayout() {
    final statusBadge = _statusBadgeColors;
    final typeBadge = _typeBadgeColors;
    final mealCount = _mealCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(order.numeroCommande, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: typeBadge.bg, borderRadius: BorderRadius.circular(6)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_typeIcon, size: 14, color: typeBadge.text),
                      const SizedBox(width: 4),
                      Text(order.typeLabel.toUpperCase(), style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: typeBadge.text, letterSpacing: 0.3)),
                    ],
                  ),
                ),
              ],
            ),
            Text('${order.prix.toStringAsFixed(2)} €', style: GoogleFonts.nunito(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.accent)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.person_outline, size: 16, color: AppColors.textTertiary),
            const SizedBox(width: 8),
            Text(order.client, style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(Icons.access_time, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 5),
            Text(order.heure ?? _formatTime(order.date), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
            const SizedBox(width: 16),
            const Icon(Icons.phone_outlined, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 5),
            Text(order.telephone, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
        if (order.repas.isNotEmpty) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.restaurant, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text('$mealCount ${mealCount > 1 ? AppTranslations.get('articles') : AppTranslations.get('article')}', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
              if (order.repas.isNotEmpty)
                Flexible(
                  child: Text(
                    ' — ${order.repas[0].nom}${order.repas.length > 1 ? ' +${order.repas.length - 1}' : ''}',
                    style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ],
        if (order.commentaire != null && order.commentaire!.isNotEmpty) ...[
          const SizedBox(height: 6),
          _buildCommentBox(AppColors.background),
        ],
        if (statusBadge != null && order.etatFacture != null) ...[
          const SizedBox(height: 8),
          _buildStatusBadge(order.etatFacture!, statusBadge.bg, statusBadge.text),
        ],
      ],
    );
  }

  Widget _buildMealsPreview() {
    final mealCount = _mealCount;
    return Row(
      children: [
        const Icon(Icons.restaurant, size: 14, color: AppColors.textTertiary),
        const SizedBox(width: 6),
        Text('$mealCount ${mealCount > 1 ? AppTranslations.get('articles') : AppTranslations.get('article')}', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        if (order.repas.isNotEmpty)
          Flexible(
            child: Text(
              ' — ${order.repas[0].nom}${order.repas.length > 1 ? ' +${order.repas.length - 1}' : ''}',
              style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
  }

  Widget _buildCommentBox(Color bgColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.chat_bubble_outline, size: 14, color: AppColors.accent),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              order.commentaire!,
              style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, Color bg, Color textColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: textColor)),
    );
  }

  Widget _buildCTAButton() {
    final cta = _cta;
    return SizedBox(
      width: double.infinity,
      child: cta.outlined
          ? OutlinedButton(
              onPressed: cta.disabled ? null : widget.onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: cta.textColor,
                side: BorderSide(color: cta.color, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                minimumSize: Size(0, widget.compact ? 38 : 44),
              ),
              child: Opacity(
                opacity: cta.disabled ? 0.55 : 1.0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(cta.label, style: GoogleFonts.nunito(fontSize: widget.compact ? 12 : 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                    if (!cta.disabled) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.chevron_right, size: 16, color: cta.textColor),
                    ],
                  ],
                ),
              ),
            )
          : ElevatedButton(
              onPressed: cta.disabled ? null : widget.onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: cta.color,
                foregroundColor: cta.textColor,
                disabledBackgroundColor: cta.color,
                disabledForegroundColor: cta.textColor,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: cta.disabled ? 0 : 2,
                shadowColor: Colors.black26,
                minimumSize: Size(0, widget.compact ? 38 : 44),
              ),
              child: Opacity(
                opacity: cta.disabled ? 0.55 : 1.0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(cta.label, style: GoogleFonts.nunito(fontSize: widget.compact ? 12 : 13, fontWeight: FontWeight.w600, color: cta.textColor), overflow: TextOverflow.ellipsis)),
                    if (!cta.disabled) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.chevron_right, size: 16, color: cta.textColor),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
