import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';
import '../../../providers/orders_provider.dart';
import '../../../providers/delivery_provider.dart';
import '../../../widgets/app_feedback.dart';
import '../../../core/responsive.dart';
import 'package:url_launcher/url_launcher.dart';
import 'receipt_popup.dart';

class OrderModal extends ConsumerStatefulWidget {
  final Order order;
  final String modalAction;
  final List<Order>? allOrders;
  final void Function(Order)? onSwitchOrder;
  final void Function(Order)? onOpenPlanForAssign;
  final VoidCallback onClose;

  const OrderModal({
    super.key,
    required this.order,
    required this.modalAction,
    this.allOrders,
    this.onSwitchOrder,
    this.onOpenPlanForAssign,
    required this.onClose,
  });

  @override
  ConsumerState<OrderModal> createState() => _OrderModalState();
}

class _OrderModalState extends ConsumerState<OrderModal> with TickerProviderStateMixin {
  static List<String> get _months => [
    'january', 'february', 'march', 'april', 'may', 'june',
    'july', 'august', 'september', 'october', 'november', 'december',
  ].map((k) => AppTranslations.get(k)).toList();
  static List<String> get _monthsShort => [
    'jan_short', 'feb_short', 'mar_short', 'apr_short', 'may_short', 'jun_short',
    'jul_short', 'aug_short', 'sep_short', 'oct_short', 'nov_short', 'dec_short',
  ].map((k) => AppTranslations.get(k)).toList();
  static List<String> get _days => [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  ].map((k) => AppTranslations.get(k)).toList();

  bool _isLoading = false;
  bool _showSuccess = false;
  String _successMessage = '';
  bool _showCancelConfirm = false;
  bool _showNoshowConfirm = false;
  bool _showReceiptPopup = false;
  final TextEditingController _refuseReasonController = TextEditingController();
  final TextEditingController _tableController = TextEditingController();
  Timer? _serviceTimer;
  Duration _serviceDuration = Duration.zero;
  late AnimationController _successAnimController;
  late Animation<double> _successScaleAnim;
  int _selectedPrepTime = 15;
  bool _avecCouverts = false;

  bool get _isReservation {
    final t = widget.order.type.toLowerCase();
    return t.contains('réservation') || t.contains('reservation');
  }

  bool get _isDelivery => widget.order.type.toLowerCase().contains('livraison');
  bool get _isTakeaway => widget.order.type.toLowerCase().contains('emporter');
  bool get _isCompleted => widget.modalAction == 'completed';

  bool get _isCancelled {
    final ef = (widget.order.etatFacture ?? '').toLowerCase();
    return ef.contains('annul');
  }

  bool get _isOrderLate {
    if (_isCancelled) return false;
    final etat = widget.order.etat.toLowerCase();
    if (etat.contains('traité')) return false;
    final er = (widget.order.etatReel ?? '').toLowerCase();
    if (er.contains('annul') || er.contains('refus')) return false;
    final ds = widget.order.dateService ?? widget.order.reservationPour;
    if (ds == null) return false;
    return ds.isBefore(DateTime.now());
  }

  bool get _showReceipt {
    if (_isCancelled) return false;
    final etat = widget.order.etat.toLowerCase();
    return !etat.contains('nouvelle') && widget.modalAction != 'accept' && widget.modalAction != 'accept_reservation';
  }

  bool get _showPrepTimeGrid {
    return widget.modalAction == 'accept' || widget.modalAction == 'accept_reservation' || widget.modalAction == 'waiting_prep';
  }

  bool get _showCutlerySelector {
    return !_isReservation && (widget.modalAction == 'accept' || widget.modalAction == 'waiting_prep');
  }

  bool get _showTableInput {
    return _isReservation && (widget.modalAction == 'accept_reservation' || widget.modalAction == 'reservation_service' || widget.modalAction == 'reservation_active_service');
  }

  String get _title {
    if (_isReservation && widget.order.repas.isEmpty) {
      return '${AppTranslations.get('reservation_word')} ${widget.order.numeroCommande}';
    }
    return '${AppTranslations.get('order_word')} ${widget.order.numeroCommande}';
  }

  @override
  void initState() {
    super.initState();
    _successAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _successScaleAnim = CurvedAnimation(
      parent: _successAnimController,
      curve: Curves.elasticOut,
    );
    final hasActiveService = _isReservation && (widget.order.serviceStatus == 'service_demarre' || widget.modalAction == 'reservation_active_service');
    if (hasActiveService) {
      final startMs = widget.order.serviceStartedAt;
      if (startMs != null && startMs > 0) {
        final elapsed = DateTime.now().millisecondsSinceEpoch - startMs;
        _serviceDuration = Duration(milliseconds: elapsed > 0 ? elapsed : 0);
      }
      _startServiceTimer();
    }
    _tableController.text = widget.order.tableNumber ?? '';
    _avecCouverts = widget.order.avecCouverts ?? false;
    _selectedPrepTime = widget.order.prepTime ?? 15;
  }

  @override
  void dispose() {
    _refuseReasonController.dispose();
    _tableController.dispose();
    _serviceTimer?.cancel();
    _successAnimController.dispose();
    super.dispose();
  }

  void _startServiceTimer() {
    _serviceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _serviceDuration += const Duration(seconds: 1);
        });
      }
    });
  }

  String _formatFullDate(DateTime dt) {
    final dayName = _days[dt.weekday - 1];
    final month = _months[dt.month - 1];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$dayName ${dt.day} $month ${dt.year}, $h:$m';
  }

  String _formatServiceDate(DateTime dt) {
    final month = _monthsShort[dt.month - 1];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${AppTranslations.get('for_date')} ${dt.day} $month ${dt.year} ${AppTranslations.get('from_time')} $h:$m';
  }

  String _formatTimer(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  Future<void> _handleAction(Future<bool> Function() action, String successMsg) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      final ok = await action();
      if (!mounted) return;
      setState(() => _isLoading = false);
      if (ok) {
        _showSuccessAnimation(successMsg);
      } else {
        AppFeedback.apiError(context, AppTranslations.get('action_failed'));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      AppFeedback.error(context, '${AppTranslations.get('error_prefix')} : ${e.toString().replaceAll('Exception: ', '')}');
    }
  }

  void _showSuccessAnimation(String message) {
    setState(() {
      _showSuccess = true;
      _successMessage = message;
    });
    _successAnimController.forward(from: 0);
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) widget.onClose();
    });
  }

  ({Color bg, Color text, String label}) get _typeBadge {
    if (_isDelivery) return (bg: const Color(0xFFF3E5F5), text: const Color(0xFF7B1FA2), label: AppTranslations.get('delivery'));
    if (_isTakeaway) return (bg: const Color(0xFFFFF3E0), text: const Color(0xFFE65100), label: AppTranslations.get('takeaway'));
    if (_isReservation) return (bg: const Color(0xFFFCE4EC), text: const Color(0xFFC2185B), label: AppTranslations.get('reservation'));
    return (bg: const Color(0xFFF5F5F5), text: const Color(0xFF9E9E9E), label: widget.order.type);
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    if (_showSuccess) return _buildSuccessOverlay(!isTablet);
    if (_showReceiptPopup) return ReceiptPopup(order: widget.order, onClose: () => setState(() => _showReceiptPopup = false));
    if (_showCancelConfirm) return _buildSubDialog(isPhone: !isTablet, child: _buildCancelConfirmContent());
    if (_showNoshowConfirm) return _buildSubDialog(isPhone: !isTablet, child: _buildNoshowConfirmContent());

    final content = Container(
      width: isTablet ? 880 : double.infinity,
      height: !isTablet ? double.infinity : null,
      constraints: isTablet ? BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92) : null,
      decoration: BoxDecoration(
        color: _isCompleted ? const Color(0xFFF8F6FC) : AppColors.surface,
        borderRadius: !isTablet ? null : BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: !isTablet ? MainAxisSize.max : MainAxisSize.min,
        children: [
          _buildHeader(),
          Expanded(
            child: isTablet ? _buildTwoColumnLayout() : _buildSingleColumnLayout(),
          ),
          if (!_isCompleted) _buildActionSection(),
        ],
      ),
    );

    if (!isTablet) {
      return Material(color: Colors.black54, child: SafeArea(child: content));
    }
    return Material(color: Colors.black54, child: Center(child: content));
  }

  Widget _buildTwoColumnLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildClientHeader(),
                if (widget.order.isGrouped && widget.allOrders != null && widget.allOrders!.length > 1)
                  _buildGroupNavigation(),
                _buildContextualContent(),
                if (_showReceipt) _buildReceiptButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        Container(width: 1, color: AppColors.border),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                _buildMealsHeader(),
                if (widget.order.repas.isNotEmpty)
                  _buildMealsList()
                else if (_isReservation)
                  _buildReservationEmptyMeals(),
                if (widget.order.commentaire != null && widget.order.commentaire!.isNotEmpty)
                  _buildCommentSection(),
                _buildPrintButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSingleColumnLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildClientHeader(),
          if (widget.order.isGrouped && widget.allOrders != null && widget.allOrders!.length > 1)
            _buildGroupNavigation(),
          _buildContextualContent(),
          if (widget.order.repas.isNotEmpty)
            _buildMealsSection()
          else if (_isReservation)
            _buildReservationEmptyMeals(),
          if (widget.order.commentaire != null && widget.order.commentaire!.isNotEmpty)
            _buildCommentSection(),
          if (_showReceipt) _buildReceiptButton(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  bool get _showReservationInfoColumn {
    return _isReservation && (widget.modalAction == 'accept_reservation' || widget.modalAction == 'reservation_service' || widget.modalAction == 'reservation_active_service');
  }

  Widget _buildContextualContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_showReservationInfoColumn) _buildReservationInfoColumn(),
        if (_showCutlerySelector) _buildCutlerySelector(),
        if (_showPrepTimeGrid) _buildPrepTimeGrid(),
        if (_showTableInput) _buildTableInput(),
        if (_isReservation && (widget.order.serviceStatus == 'service_demarre' || widget.modalAction == 'reservation_active_service')) _buildServiceTimerSection(),
        if (widget.modalAction == 'delivery_tracking') _buildDeliveryTrackingInfo(),
        if (widget.modalAction == 'delivery_handoff') _buildDriverInfo(),
      ],
    );
  }

  String get _reservationStatut {
    final order = widget.order;
    final ef = (order.etatFacture ?? '').toLowerCase();
    final isAttenteChoix = ef.contains('attente du choix');
    final isWaitingPrep = order.etat.toLowerCase().contains('en attente de préparation');
    if (isAttenteChoix) return AppTranslations.get('waiting_dish_choice');
    if (isWaitingPrep) return AppTranslations.get('waiting_preparation');
    if (_isDelivery && order.serviceStatus == 'en_cuisine') return AppTranslations.get('in_preparation_status');
    if (_isDelivery && order.serviceStatus == 'attente_livreur') return AppTranslations.get('waiting_driver_status');
    if (_isDelivery && order.serviceStatus == 'en_livraison') return AppTranslations.get('delivery_in_progress_status');
    if (_isReservation && order.serviceStatus == 'service_demarre') return AppTranslations.get('service_active_status');
    if (_isReservation && order.serviceStatus == 'en_service') return AppTranslations.get('waiting_start_status');
    if (order.etat.toLowerCase().contains('nouvelle')) return AppTranslations.get('waiting_acceptance_status');
    return (order.etatFacture ?? order.etatReel ?? order.etat).toLowerCase();
  }

  Widget _buildReservationInfoColumn() {
    final order = widget.order;
    final ef = (order.etatFacture ?? '').toLowerCase();
    final isAttenteChoix = ef.contains('attente du choix');
    final depositPerPerson = order.empreinteCB ?? 5.0;
    final nbPersonnes = order.nombrePersonnes ?? 1;
    final depositTotal = depositPerPerson * nbPersonnes;

    String orderTypeLabel;
    if (_isReservation && order.repas.isEmpty) {
      orderTypeLabel = AppTranslations.get('reservation_no_order');
    } else {
      orderTypeLabel = order.type.toLowerCase();
      if (order.commandeGroupee) orderTypeLabel += AppTranslations.get('grouped_suffix');
      if (_isReservation && order.repas.isNotEmpty) orderTypeLabel += AppTranslations.get('dine_in_suffix');
    }

    Widget infoField(String label, String value, {bool highlight = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              child: Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            ),
            Expanded(
              child: Text(value, style: GoogleFonts.nunito(fontSize: 13, fontWeight: highlight ? FontWeight.w700 : FontWeight.w500, color: highlight ? AppColors.accent : AppColors.textPrimary)),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        infoField(AppTranslations.get('date_field'), _formatFullDate(order.date)),
        infoField(AppTranslations.get('client_id_field'), order.clientId ?? '—'),
        if (isAttenteChoix)
          infoField(AppTranslations.get('cb_imprint_field'), '${depositPerPerson.toStringAsFixed(0)}€ / convive × $nbPersonnes = ${depositTotal.toStringAsFixed(2)} €', highlight: true)
        else
          infoField(AppTranslations.get('total_field'), '${order.prix} €'),
        infoField(AppTranslations.get('order_type_field'), orderTypeLabel),
        infoField(AppTranslations.get('status_field'), _reservationStatut),
        if (_isReservation) ...[
          infoField(AppTranslations.get('reservation_date_field'), order.reservationPourLabel ?? (order.reservationPour != null ? _formatFullDate(order.reservationPour!) : _formatFullDate(order.date))),
          infoField(AppTranslations.get('persons_count_field'), order.nombrePersonnes?.toString() ?? '—'),
          if (order.terrasse == true)
            infoField(AppTranslations.get('preference_field'), AppTranslations.get('terrace_preference')),
        ],
        const SizedBox(height: 4),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildSuccessOverlay(bool isPhone) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          width: isPhone ? double.infinity : 400,
          margin: isPhone ? const EdgeInsets.all(32) : null,
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
          child: ScaleTransition(
            scale: _successScaleAnim,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
                  child: const Icon(Icons.check, color: AppColors.success, size: 40),
                ),
                const SizedBox(height: 20),
                Text(_successMessage, textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubDialog({required bool isPhone, required Widget child}) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Container(
          width: isPhone ? double.infinity : 480,
          margin: isPhone ? const EdgeInsets.all(24) : null,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
          child: child,
        ),
      ),
    );
  }

  Widget _buildCancelConfirmContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56, height: 56,
          decoration: const BoxDecoration(color: AppColors.warningLight, shape: BoxShape.circle),
          child: const Icon(Icons.warning_amber_rounded, color: AppColors.accent, size: 32),
        ),
        const SizedBox(height: 16),
        Text(AppTranslations.get('client_cancelled_phone_q'), textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(8)),
          child: Text(AppTranslations.get('order_archived_cancelled_desc'), textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _showCancelConfirm = false),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)), side: const BorderSide(color: AppColors.border)),
                child: Text(AppTranslations.get('back'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : () {
                  _handleAction(() => ref.read(ordersProvider.notifier).cancelOrder(widget.order.id), AppTranslations.get('order_cancelled_success'));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(AppTranslations.get('confirm_cancellation'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNoshowConfirmContent() {
    final deposit = widget.order.empreinteCB ?? 15.0;
    final persons = widget.order.nombrePersonnes ?? 1;
    final totalDeposit = deposit * persons;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56, height: 56,
          decoration: const BoxDecoration(color: AppColors.warningLight, shape: BoxShape.circle),
          child: const Icon(Icons.person_off, color: AppColors.accent, size: 32),
        ),
        const SizedBox(height: 16),
        Text(AppTranslations.get('no_show_30min_q'), textAlign: TextAlign.center, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.warningLight, borderRadius: BorderRadius.circular(8)),
          child: Column(
            children: [
              Text('${AppTranslations.get('cb_per_person')} : ${deposit.toStringAsFixed(2)}€ × $persons ${persons > 1 ? AppTranslations.get('persons_label') : AppTranslations.get('person_label')}', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 4),
              Text('${AppTranslations.get('total_amount')} ${totalDeposit.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => setState(() => _showNoshowConfirm = false),
                style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)), side: const BorderSide(color: AppColors.border)),
                child: Text(AppTranslations.get('back'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _isLoading ? null : () {
                  _handleAction(() => ref.read(ordersProvider.notifier).cancelOrder(widget.order.id), AppTranslations.get('absence_confirmed'));
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
                child: _isLoading
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(AppTranslations.get('confirm_absence'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
      decoration: BoxDecoration(
        color: _isCompleted ? const Color(0xFFF0EBF8) : AppColors.surface,
        border: const Border(bottom: BorderSide(color: AppColors.border)),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(_title, style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                if (widget.order.isGrouped) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: AppColors.primaryLight.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.people, size: 18, color: AppColors.primary),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onClose,
            icon: const Icon(Icons.close, size: 22),
            style: IconButton.styleFrom(backgroundColor: AppColors.background, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
          ),
        ],
      ),
    );
  }

  Widget _buildClientHeader() {
    final order = widget.order;
    final badge = _typeBadge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(order.client, style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                  ),
                  if (order.isGrouped && order.groupRole != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: order.isGroupHost ? AppColors.primary.withValues(alpha: 0.1) : AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        order.isGroupHost ? AppTranslations.get('host') : AppTranslations.get('guest'),
                        style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: order.isGroupHost ? AppColors.primary : AppColors.accent),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (order.telephone.isNotEmpty)
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text(order.telephone, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
            ],
          ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.badge_outlined, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 6),
            Text('ID: ${order.id}', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 14, color: AppColors.textTertiary),
            const SizedBox(width: 6),
            Flexible(child: Text(_formatFullDate(order.date), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary))),
          ],
        ),
        if (order.reservationPour != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.primary),
              const SizedBox(width: 6),
              Flexible(child: Text(_formatServiceDate(order.reservationPour!), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary))),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: badge.bg, borderRadius: BorderRadius.circular(20)),
              child: Text(badge.label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: badge.text)),
            ),
            if (_isReservation && order.tableNumber != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.table_restaurant, size: 14, color: Color(0xFF1565C0)),
                    const SizedBox(width: 4),
                    Text('Table ${order.tableNumber}', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF1565C0))),
                  ],
                ),
              ),
            if (_isReservation && order.nombrePersonnes != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFCE4EC), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.people, size: 14, color: Color(0xFFC2185B)),
                    const SizedBox(width: 4),
                    Text('${order.nombrePersonnes} ${order.nombrePersonnes! > 1 ? AppTranslations.get('persons_label') : AppTranslations.get('person_label')}', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFC2185B))),
                  ],
                ),
              ),
            if (order.terrasse == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFFE082))),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wb_sunny, size: 14, color: Color(0xFFF57F17)),
                    const SizedBox(width: 4),
                    Text(AppTranslations.get('terrace_badge'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFF57F17))),
                  ],
                ),
              ),
            if (_isOrderLate)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFFCC02))),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time_filled, size: 14, color: Color(0xFFE65100)),
                    const SizedBox(width: 4),
                    Text(AppTranslations.get('order_late'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFFE65100))),
                  ],
                ),
              ),
            if (order.repasSolidaire == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.favorite, size: 14, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 4),
                    Text(AppTranslations.get('solidarity_badge'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                  ],
                ),
              ),
            if (order.listeAttente == true)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hourglass_empty, size: 14, color: Color(0xFFE65100)),
                    const SizedBox(width: 4),
                    Text('${AppTranslations.get('waitlist_badge')} (${order.listeAttentePosition ?? 1}/${order.listeAttenteTotale ?? 10})', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFE65100))),
                  ],
                ),
              ),
          ],
        ),
        if (_isReservation && order.empreinteCB != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.credit_card, size: 14, color: AppColors.textTertiary),
              const SizedBox(width: 6),
              Text('${AppTranslations.get('cb_per_person')} : ${order.empreinteCB!.toStringAsFixed(2)}€ ${AppTranslations.get('per_person')}', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
        ],
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildCutlerySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(AppTranslations.get('cutlery_label'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildCutleryOption(true, AppTranslations.get('with_cutlery'), Icons.restaurant),
            const SizedBox(width: 10),
            _buildCutleryOption(false, AppTranslations.get('without_cutlery'), Icons.block),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildCutleryOption(bool value, String label, IconData icon) {
    final selected = _avecCouverts == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _avecCouverts = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border, width: selected ? 2 : 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: selected ? AppColors.primary : AppColors.textTertiary),
              const SizedBox(width: 8),
              Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? AppColors.primary : AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrepTimeGrid() {
    const times = [5, 10, 15, 20, 25, 30, 40, 45, 60];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(AppTranslations.get('estimated_prep_time'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: times.map((t) {
            final selected = _selectedPrepTime == t;
            return GestureDetector(
              onTap: () => setState(() => _selectedPrepTime = t),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: selected ? AppColors.primary : AppColors.border),
                ),
                child: Text('${t} min', style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : AppColors.textSecondary)),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildTableInput() {
    final currentTable = _tableController.text.isNotEmpty ? _tableController.text : '—';
    final hasTable = _tableController.text.isNotEmpty;
    final order = widget.order;
    final hasTableRequest = _isReservation && order.commentaire != null && order.commentaire!.toLowerCase().contains('table');
    String? tableRequestText;
    if (hasTableRequest) {
      final comment = order.commentaire!.toLowerCase();
      if (comment.contains('terrasse')) {
        tableRequestText = AppTranslations.get('client_table_terrace');
      } else if (comment.contains('fenêtre') || comment.contains('fenetre')) {
        tableRequestText = AppTranslations.get('client_table_window');
      } else {
        tableRequestText = AppTranslations.get('client_table_inside');
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        if (tableRequestText != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(tableRequestText, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.accent, fontStyle: FontStyle.italic)),
          ),
        Row(
          children: [
            Text(AppTranslations.get('table_number'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: hasTable ? AppColors.primary : AppColors.border),
                ),
                child: Text(currentTable, style: GoogleFonts.nunito(fontSize: 14, fontWeight: hasTable ? FontWeight.w700 : FontWeight.w400, color: hasTable ? AppColors.textPrimary : AppColors.textTertiary)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              widget.onOpenPlanForAssign?.call(widget.order);
            },
            icon: const Icon(Icons.map, size: 16),
            label: Text(hasTable ? AppTranslations.get('change_table') : AppTranslations.get('view_floor_plan'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildServiceTimerSection() {
    final totalMin = (widget.order.serviceDurationMin ?? 45) + (widget.order.serviceExtraMin ?? 0);
    final elapsedMin = _serviceDuration.inMinutes;
    final progress = totalMin > 0 ? (elapsedMin / totalMin).clamp(0.0, 1.0) : 0.0;

    Color timerColor;
    if (progress >= 1.0) {
      timerColor = AppColors.error;
    } else if (progress >= 0.7) {
      timerColor = AppColors.accent;
    } else {
      timerColor = AppColors.success;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Text(AppTranslations.get('service_in_progress_title'), style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: timerColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: timerColor.withValues(alpha: 0.2)),
          ),
          child: Column(
            children: [
              Text(_formatTimer(_serviceDuration), style: GoogleFonts.nunito(fontSize: 36, fontWeight: FontWeight.w800, color: timerColor, letterSpacing: 2)),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(timerColor),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0 min', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                  Text('${widget.order.serviceDurationMin ?? 45} min', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  if ((widget.order.serviceExtraMin ?? 0) > 0)
                    Text('+${widget.order.serviceExtraMin} min', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent)),
                  Text('$totalMin min', style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildDeliveryTrackingInfo() {
    final deliveryState = ref.watch(deliveryProvider);
    final livraison = deliveryState.getLivraisonForOrder(widget.order.id);
    final driverName = livraison?.nomLivreur ?? widget.order.livreur?['nom'];
    final driverPhone = livraison?.telephoneLivreur ?? widget.order.livreur?['telephone'];
    final trackingLink = livraison?.trackingMapLink ?? widget.order.trackingMapLink;
    final providerName = livraison?.prestataireName ?? widget.order.deliveryProviderName;
    const pendingValue = '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.successLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.local_shipping, size: 22, color: AppColors.success),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTranslations.get('delivery_in_progress_title'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.success)),
                    Text(AppTranslations.get('driver_en_route'), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
                    if (providerName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6)),
                          child: Text(providerName, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
          child: Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.delivery_dining, size: 20, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('${AppTranslations.get('driver_name_label')}: ', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                        Text(driverName ?? pendingValue, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: driverName != null ? AppColors.textPrimary : AppColors.textTertiary)),
                        if (driverName == null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(AppTranslations.get('pending_data'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontStyle: FontStyle.italic)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text('${AppTranslations.get('driver_phone_label')}: ', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                        Text(driverPhone ?? pendingValue, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: driverPhone != null ? AppColors.textPrimary : AppColors.textTertiary)),
                        if (driverPhone == null)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Text(AppTranslations.get('pending_data'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontStyle: FontStyle.italic)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (driverPhone != null)
                GestureDetector(
                  onTap: () => launchUrl(Uri.parse('tel:$driverPhone')),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.phone, size: 18, color: AppColors.success),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (trackingLink != null && trackingLink.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openTrackingLink(trackingLink),
              icon: const Icon(Icons.map_outlined, size: 18),
              label: Text(AppTranslations.get('open_tracking'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
              ),
            ),
          )
        else
          Container(
            width: double.infinity,
            height: 160,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_outlined, size: 40, color: AppColors.textTertiary),
                  const SizedBox(height: 8),
                  Text(AppTranslations.get('tracking_map'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary)),
                  const SizedBox(height: 4),
                  Text(AppTranslations.get('pending_data'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  void _openTrackingLink(String url) {
    launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _buildDriverInfo() {
    final deliveryState = ref.watch(deliveryProvider);
    final livraison = deliveryState.getLivraisonForOrder(widget.order.id);
    final driverName = livraison?.nomLivreur ?? widget.order.livreur?['nom'];
    final providerName = livraison?.prestataireName ?? widget.order.deliveryProviderName;
    const pendingValue = '—';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.delivery_dining, size: 22, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTranslations.get('assigned_driver'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    Text(driverName ?? '$pendingValue ${AppTranslations.get('pending_data')}', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                    if (providerName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text('${AppTranslations.get('delivery_provider_label')}: $providerName', style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildGroupNavigation() {
    final allOrders = widget.allOrders ?? [];
    final currentId = widget.order.id;
    final otherOrders = allOrders.where((o) => o.id != currentId).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.people, size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(AppTranslations.get('grouped_order'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary)),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.person, size: 16, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(widget.order.client, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: widget.order.isGroupHost ? AppColors.primary.withValues(alpha: 0.1) : AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(widget.order.isGroupHost ? AppTranslations.get('host') : AppTranslations.get('guest'), style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: widget.order.isGroupHost ? AppColors.primary : AppColors.accent)),
                    ),
                    const Spacer(),
                    Text(AppTranslations.get('current_marker'), style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary)),
                  ],
                ),
              ),
              ...otherOrders.map((o) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                  child: Row(
                    children: [
                      const Icon(Icons.person_outline, size: 16, color: AppColors.textTertiary),
                      const SizedBox(width: 6),
                      Expanded(child: Text(o.client, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: o.isGroupHost ? AppColors.primary.withValues(alpha: 0.1) : AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(o.isGroupHost ? AppTranslations.get('host') : AppTranslations.get('guest'), style: GoogleFonts.nunito(fontSize: 10, fontWeight: FontWeight.w700, color: o.isGroupHost ? AppColors.primary : AppColors.accent)),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => widget.onSwitchOrder?.call(o),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6)),
                          child: Text(AppTranslations.get('see'), style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildReservationEmptyMeals() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        AppTranslations.get('no_meals_reservation'),
        style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary, fontStyle: FontStyle.italic),
      ),
    );
  }

  Widget _buildMealsHeader() {
    final count = widget.order.repas.fold<int>(0, (sum, r) => sum + r.quantite);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(AppTranslations.get('ordered_items'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
          child: Text('$count ${count > 1 ? AppTranslations.get('articles') : AppTranslations.get('article')}', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textTertiary)),
        ),
      ],
    );
  }

  Widget _buildMealsList() {
    final items = widget.order.repas;
    double total = 0;
    for (final item in items) {
      total += item.prix * item.quantite;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        ...items.map((item) => _buildMealItem(item)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTranslations.get('total_field'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              Text('${total.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildMealsSection() {
    final items = widget.order.repas;
    double total = 0;
    for (final item in items) {
      total += item.prix * item.quantite;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        _buildMealsHeader(),
        const SizedBox(height: 10),
        ...items.map((item) => _buildMealItem(item)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppTranslations.get('total_field'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
              Text('${total.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
      ],
    );
  }

  Widget _buildMealItem(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.restaurant, size: 20, color: AppColors.textTertiary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: Text(item.nom, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                          const SizedBox(width: 8),
                          Text('${(item.prix * item.quantite).toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text('${AppTranslations.get('qty_short')} : ${item.quantite} × ${item.prix.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                      if (item.infos != null && item.infos!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(item.infos!, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic), maxLines: 3, overflow: TextOverflow.ellipsis),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (item.toppings.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppTranslations.get('supplements_extras'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 4),
                    ...item.toppings.expand((t) => [
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Row(
                          children: [
                            Container(
                              width: 6, height: 6,
                              decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.5), shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(t.nom, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary))),
                            if (t.prix > 0)
                              Text('+${t.prix.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
                          ],
                        ),
                      ),
                      ...t.sousToppings.map((st) => Padding(
                        padding: const EdgeInsets.only(top: 2, left: 14),
                        child: Row(
                          children: [
                            Text('↳ ', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                            Expanded(child: Text(st.nom, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary))),
                            if (st.prix > 0)
                              Text('+${st.prix.toStringAsFixed(2)}€', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary)),
                          ],
                        ),
                      )),
                    ]),
                  ],
                ),
              ),
            ],
            if (item.commentaire != null && item.commentaire!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 14, color: Color(0xFFF9A825)),
                  const SizedBox(width: 6),
                  Expanded(child: Text(item.commentaire!, style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary, fontStyle: FontStyle.italic))),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCommentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(AppTranslations.get('client_comment_title'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDE7),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFFFF176).withValues(alpha: 0.5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.chat_bubble_outline, size: 16, color: Color(0xFFF9A825)),
              const SizedBox(width: 8),
              Expanded(child: Text(widget.order.commentaire!, style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textPrimary, fontStyle: FontStyle.italic))),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildPrintButton() {
    if (!_showReceipt) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: OutlinedButton.icon(
        onPressed: () => setState(() => _showReceiptPopup = true),
        icon: const Icon(Icons.print, size: 18),
        label: Text(AppTranslations.get('print_ticket'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(double.infinity, 0),
        ),
      ),
    );
  }

  Widget _buildReceiptButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: OutlinedButton.icon(
        onPressed: () => setState(() => _showReceiptPopup = true),
        icon: const Icon(Icons.print, size: 18),
        label: Text(AppTranslations.get('print_receipt'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textSecondary,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size(double.infinity, 0),
        ),
      ),
    );
  }

  Widget _buildActionSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: _buildActionButtons(),
    );
  }

  Widget _buildActionButtons() {
    switch (widget.modalAction) {
      case 'accept':
        return _buildAcceptActions();
      case 'accept_reservation':
        return _buildAcceptReservationActions();
      case 'refuse':
        return _buildRefuseActions();
      case 'waiting_prep':
        return _buildWaitingPrepActions();
      case 'preparation':
        return _buildPreparationActions();
      case 'takeaway_prep':
        return _buildTakeawayPrepActions();
      case 'takeaway_ready':
        return _buildTakeawayReadyActions();
      case 'ready':
        return _buildReadyActions();
      case 'delivery_ready':
        return _buildDeliveryReadyActions();
      case 'delivery_handoff':
        return _buildDeliveryHandoffActions();
      case 'delivery_tracking':
        return _buildDeliveryTrackingActions();
      case 'reservation_service':
        return _buildReservationServiceActions();
      case 'reservation_active_service':
        return _buildReservationActiveServiceActions();
      case 'cancel':
        return _buildCancelActions();
      case 'noshow':
        return _buildNoshowActions();
      case 'archive':
        return _buildArchiveActions();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildAcceptActions() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).refuseOrder(widget.order.id), AppTranslations.get('order_refused_success'));
            },
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)), side: const BorderSide(color: AppColors.error)),
            child: Text(AppTranslations.get('refuse'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).acceptOrder(widget.order.id), AppTranslations.get('order_accepted_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: _isDelivery ? AppColors.primary : AppColors.success, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('accept'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildAcceptReservationActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).acceptOrder(widget.order.id), AppTranslations.get('reservation_accepted_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('accept_reservation_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isLoading ? null : () {
                  _handleAction(() => ref.read(ordersProvider.notifier).refuseOrder(widget.order.id), AppTranslations.get('order_refused_success'));
                },
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)), side: const BorderSide(color: AppColors.error)),
                child: Text(AppTranslations.get('refuse_reservation_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onClose,
                style: OutlinedButton.styleFrom(foregroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)), side: const BorderSide(color: AppColors.accent)),
                child: Text(AppTranslations.get('waitlist_position_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 12), textAlign: TextAlign.center),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text('${AppTranslations.get('processed_by_server')} Romain Dubois', style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildRefuseActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _refuseReasonController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: AppTranslations.get('refuse_reason_hint'),
            hintStyle: GoogleFonts.nunito(color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
            contentPadding: const EdgeInsets.all(12),
          ),
          style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textPrimary),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).refuseOrder(widget.order.id, reason: _refuseReasonController.text.trim()), AppTranslations.get('order_refused_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('confirm_refusal'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingPrepActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: null,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE0E0E0),
              disabledBackgroundColor: const Color(0xFFE0E0E0),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
            ),
            child: Text(AppTranslations.get('order_already_accepted'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textSecondary)),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () => setState(() => _showCancelConfirm = true),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(AppTranslations.get('client_cancelled_phone'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.error, decoration: TextDecoration.underline, decorationColor: AppColors.error)),
          ),
        ),
      ],
    );
  }

  Widget _buildPreparationActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('preparing_order_q'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('update_status_msg'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).startPreparation(widget.order.id), AppTranslations.get('in_service_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('order_in_prep_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildTakeawayPrepActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('order_being_prepared'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('once_ready_update_msg'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).markReady(widget.order.id), AppTranslations.get('order_ready_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('its_ready'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildTakeawayReadyActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('order_is_ready_title'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('client_pickup_msg'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).markConsumed(widget.order.id), AppTranslations.get('order_picked_up_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('order_picked_up_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
        if (_showReceipt) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _showReceiptPopup = true),
              icon: const Icon(Icons.print, size: 16),
              label: Text(AppTranslations.get('print_receipt'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildReadyActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('is_order_ready_q'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('update_status_msg'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).markReady(widget.order.id), AppTranslations.get('processed_success'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('mark_processed'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryReadyActions() {
    final deliveryState = ref.watch(deliveryProvider);
    final isDispatching = deliveryState.isDispatching && deliveryState.dispatchingOrderId == widget.order.id;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('is_delivery_ready_q'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('update_notify_all'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        if (isDispatching)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)),
                const SizedBox(width: 10),
                Text(AppTranslations.get('auto_dispatching'), style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.primary)),
              ],
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : () {
                _handleAction(() async {
                  await ref.read(ordersProvider.notifier).markReady(widget.order.id);
                  final result = await ref.read(deliveryProvider.notifier).autoDispatchForOrder(widget.order.id);
                  if (result != null) {
                    if (mounted) AppFeedback.success(context, AppTranslations.get('delivery_dispatched'));
                  } else {
                    final error = ref.read(deliveryProvider).error;
                    if (mounted && error != null) AppFeedback.warning(context, error);
                  }
                  return true;
                }, AppTranslations.get('its_ready'));
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
              child: _isLoading
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(AppTranslations.get('its_ready'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
            ),
          ),
      ],
    );
  }

  Widget _buildDeliveryHandoffActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('driver_arrived_q'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('update_tracking_msg'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).startDelivery(widget.order.id), AppTranslations.get('order_to_driver_msg'));
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
            child: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('order_to_driver_msg'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
          ),
        ),
      ],
    );
  }

  Widget _buildDeliveryTrackingActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : () {
          _handleAction(() => ref.read(ordersProvider.notifier).markDelivered(widget.order.id), AppTranslations.get('order_archived_success'));
        },
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
        child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(AppTranslations.get('archive_order_full'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
      ),
    );
  }


  Widget _buildReservationServiceActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppTranslations.get('table_is_ready'), style: GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        Text(AppTranslations.get('start_service_timer'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).startService(widget.order.id), AppTranslations.get('service_started_success'));
            },
            icon: const Icon(Icons.play_arrow, size: 18, color: Colors.white),
            label: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('start_service_btn'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => setState(() => _showNoshowConfirm = true),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Text(AppTranslations.get('no_show_30min_link'), style: GoogleFonts.nunito(fontSize: 13, color: AppColors.error, decoration: TextDecoration.underline, decorationColor: AppColors.error)),
          ),
        ),
        const SizedBox(height: 8),
        if (_showReceipt)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _showReceiptPopup = true),
              icon: const Icon(Icons.print, size: 16),
              label: Text(AppTranslations.get('print_receipt'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReservationActiveServiceActions() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _isLoading ? null : () {
              _handleAction(() => ref.read(ordersProvider.notifier).endOrExtendService(widget.order.id, action: 'end'), AppTranslations.get('service_closed_success'));
            },
            icon: const Icon(Icons.stop, size: 16, color: Colors.white),
            label: _isLoading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(AppTranslations.get('close_service'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
          ),
        ),
        if (_showReceipt) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _showReceiptPopup = true),
              icon: const Icon(Icons.print, size: 16),
              label: Text(AppTranslations.get('print_receipt'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600, fontSize: 13)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCancelActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : () => setState(() => _showCancelConfirm = true),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
        child: Text(AppTranslations.get('confirm_cancellation'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
      ),
    );
  }

  Widget _buildNoshowActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : () => setState(() => _showNoshowConfirm = true),
        style: ElevatedButton.styleFrom(backgroundColor: AppColors.accent, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
        child: Text(AppTranslations.get('confirm_absence'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
      ),
    );
  }

  Widget _buildArchiveActions() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : () {
          _handleAction(() => ref.read(ordersProvider.notifier).cancelOrder(widget.order.id), AppTranslations.get('order_archived_success'));
        },
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF9E9E9E), padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90))),
        child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
            : Text(AppTranslations.get('archive_order'), style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white)),
      ),
    );
  }
}
