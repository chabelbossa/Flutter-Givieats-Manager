import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../models/order.dart';
import 'receipt_popup.dart';

class CompletedOrderModal extends StatelessWidget {
  final Order order;
  final List<Order>? allOrders;
  final void Function(Order)? onSwitchOrder;
  final VoidCallback onClose;

  const CompletedOrderModal({
    super.key,
    required this.order,
    this.allOrders,
    this.onSwitchOrder,
    required this.onClose,
  });

  static List<String> get _days => [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  ].map((k) => AppTranslations.get(k)).toList();
  static List<String> get _months => [
    'january', 'february', 'march', 'april', 'may', 'june',
    'july', 'august', 'september', 'october', 'november', 'december',
  ].map((k) => AppTranslations.get(k)).toList();

  String _formatDate(DateTime date) {
    final dayName = _days[date.weekday - 1];
    final monthName = _months[date.month - 1];
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '$dayName ${date.day} $monthName ${date.year}, $hh:$mm';
  }

  String _getDeliveryStatusLabel() {
    final ef = (order.etatFacture ?? '').toLowerCase();
    final er = (order.etatReel ?? '').toLowerCase();
    final etat = order.etat.toLowerCase();
    if (ef.contains('annul') || er.contains('annul')) return 'annulée';
    if (er.contains('refus')) return 'refusée';
    final serviceDate = order.dateService ?? order.reservationPour;
    if (etat.contains('nouvelle') && serviceDate != null && serviceDate.isBefore(DateTime.now())) {
      return 'refusée';
    }
    if (er.contains('livré') || er.contains('servi') || er.contains('clôturé')) return 'livrée';
    return er.isNotEmpty ? er : etat;
  }

  Color _statusColor(String status) {
    if (status.contains('annul') || status.contains('refus')) return const Color(0xFFC62828);
    if (status.contains('livré') || status.contains('servi') || status.contains('clôturé')) return const Color(0xFF2E7D32);
    return const Color(0xFF616161);
  }

  Color _statusBgColor(String status) {
    if (status.contains('annul') || status.contains('refus')) return const Color(0xFFFFEBEE);
    if (status.contains('livré') || status.contains('servi') || status.contains('clôturé')) return const Color(0xFFE8F5E9);
    return const Color(0xFFF5F5F5);
  }

  Color _statusBorderColor(String status) {
    if (status.contains('annul')) return const Color(0xFFEF9A9A);
    if (status.contains('refus')) return const Color(0xFFEF9A9A);
    if (status.contains('livré') || status.contains('servi') || status.contains('clôturé')) return const Color(0xFFA5D6A7);
    return const Color(0xFFE0E0E0);
  }

  @override
  Widget build(BuildContext context) {
    final status = _getDeliveryStatusLabel();
    final isRefusedOrCancelled = status.contains('annul') || status.contains('refus');
    final isGrouped = order.isGrouped;
    final isWide = MediaQuery.of(context).size.width > 768;

    final groupMembers = isGrouped && order.groupId != null && allOrders != null
        ? allOrders!.where((o) =>
            o.groupId == order.groupId &&
            o.id != order.id).toList()
        : <Order>[];

    return GestureDetector(
      onTap: onClose,
      child: Material(
        color: Colors.black54,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: isWide ? 960 : MediaQuery.of(context).size.width * 0.95,
              constraints: BoxConstraints(
                maxWidth: 960,
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  Flexible(
                    child: isWide
                        ? _buildDesktopBody(status, isRefusedOrCancelled, isGrouped, groupMembers, context)
                        : _buildMobileBody(status, isRefusedOrCancelled, isGrouped, groupMembers, context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Commande ${order.numeroCommande.isNotEmpty ? order.numeroCommande : order.id}',
                style: GoogleFonts.nunito(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              if (order.isGrouped) ...[
                const SizedBox(width: 8),
                const Icon(Icons.people, size: 18, color: AppColors.primary),
              ],
            ],
          ),
          Positioned(
            right: 0,
            child: InkWell(
              onTap: onClose,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                child: const Icon(Icons.close, size: 24, color: AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopBody(String status, bool isRefusedOrCancelled, bool isGrouped, List<Order> groupMembers, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 240,
            child: SingleChildScrollView(
              child: _buildLeftPanel(status, isGrouped, groupMembers),
            ),
          ),
          Container(
            width: 3,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(left: 24),
              child: _buildRightPanel(status, isRefusedOrCancelled, context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody(String status, bool isRefusedOrCancelled, bool isGrouped, List<Order> groupMembers, BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLeftPanel(status, isGrouped, groupMembers),
          const SizedBox(height: 16),
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          _buildRightPanel(status, isRefusedOrCancelled, context),
        ],
      ),
    );
  }

  Widget _buildLeftPanel(String status, bool isGrouped, List<Order> groupMembers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                order.client,
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            if (isGrouped && order.groupRole != null) ...[
              const SizedBox(width: 6),
              Text(
                '(${order.groupRole == 'hote' ? 'Hôte' : 'Guest'})',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: order.groupRole == 'hote' ? AppColors.accent : AppColors.accentLight,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text(
          order.telephone,
          style: GoogleFonts.nunito(fontSize: 15, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 20),
        _buildInfoFields(status),
        const SizedBox(height: 16),
        _buildStatusBadge(status),
        if (isGrouped && groupMembers.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildGroupNav(groupMembers),
        ],
      ],
    );
  }

  Widget _buildInfoFields(String status) {
    final isReservation = order.type.toLowerCase().contains('reservation') || order.type.toLowerCase().contains('réservation');
    return Column(
      children: [
        _infoField('Date', _formatDate(order.date)),
        _infoField('ID client', order.id),
        _infoField('Total', '${order.prix.toStringAsFixed(2)} €'),
        _infoField('Type de commande', '${order.typeLabel.toLowerCase()}${order.isGrouped ? ' groupée' : ''}'),
        if (isReservation && order.nombrePersonnes != null)
          _infoField('Nombre de personnes', '${order.nombrePersonnes}'),
        if (isReservation && order.tableNumber != null)
          _infoField('Table', order.tableNumber!),
      ],
    );
  }

  Widget _infoField(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: _statusBgColor(status),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _statusBorderColor(status)),
      ),
      child: Text(
        status.isNotEmpty ? status[0].toUpperCase() + status.substring(1) : '',
        style: GoogleFonts.nunito(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: _statusColor(status),
        ),
      ),
    );
  }

  Widget _buildGroupNav(List<Order> groupMembers) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F5FF),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: const Color(0xFFE8D5F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                order.client,
                style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 6),
              Text(
                '(${order.groupRole == 'hote' ? 'Hôte' : 'Guest'})',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: order.groupRole == 'hote' ? AppColors.accent : AppColors.accentLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...groupMembers.map((member) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(
                  member.client,
                  style: GoogleFonts.nunito(fontSize: 13),
                ),
                Text(
                  '(${member.groupRole == 'hote' ? 'Hôte' : 'Guest'})',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: member.groupRole == 'hote' ? AppColors.accent : AppColors.accentLight,
                  ),
                ),
                InkWell(
                  onTap: () => onSwitchOrder?.call(member),
                  child: Text(
                    'Réservation: ${member.id}',
                    style: GoogleFonts.nunito(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildRightPanel(String status, bool isRefusedOrCancelled, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMealsHeader(),
        const SizedBox(height: 12),
        _buildMealsList(),
        if (order.commentaire != null && order.commentaire!.isNotEmpty) ...[
          const SizedBox(height: 20),
          _buildCommentBox(),
        ],
        if (!isRefusedOrCancelled) ...[
          const SizedBox(height: 20),
          _buildPrintButton(context),
        ],
      ],
    );
  }

  Widget _buildMealsHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Plats',
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
          SizedBox(
            width: 80,
            child: Text(
              'Quantité',
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
          SizedBox(
            width: 100,
            child: Text(
              'Sous-total',
              textAlign: TextAlign.end,
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealsList() {
    return Column(
      children: order.repas.asMap().entries.map((entry) {
        final meal = entry.value;
        final subtotal = meal.prix * (meal.quantite > 0 ? meal.quantite : 1);
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Stack(
                        children: [
                          const Center(
                            child: Icon(Icons.restaurant, size: 24, color: AppColors.textTertiary),
                          ),
                          Positioned(
                            bottom: 4,
                            left: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.accentLight,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                              ),
                              child: Text(
                                '${meal.prix.toStringAsFixed(2).replaceAll('.', ',')}€',
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meal.nom,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (meal.toppings.isNotEmpty)
                            ...meal.toppings.expand((t) => [
                              Padding(
                                padding: const EdgeInsets.only(left: 4, top: 2),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '+ ${t.nom}',
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ),
                                    if (t.prix > 0)
                                      Text(
                                        '+${t.prix.toStringAsFixed(2)} €',
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              ...t.sousToppings.map((st) => Padding(
                                padding: const EdgeInsets.only(left: 16, top: 1),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '- ${st.nom}',
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                    ),
                                    if (st.prix > 0)
                                      Text(
                                        '+${st.prix.toStringAsFixed(2)} €',
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          color: AppColors.textTertiary,
                                        ),
                                      ),
                                  ],
                                ),
                              )),
                            ]),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                child: Text(
                  'x${meal.quantite > 0 ? meal.quantite : 1}',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              SizedBox(
                width: 100,
                child: Text(
                  '${subtotal.toStringAsFixed(2).replaceAll('.', ',')} €',
                  textAlign: TextAlign.end,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCommentBox() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Commentaire client :',
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '• ${order.commentaire}',
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrintButton(BuildContext context) {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => ReceiptPopup(order: order, onClose: () => Navigator.of(context).pop()),
          );
        },
        icon: const Icon(Icons.print, size: 18),
        label: Text(
          'Imprimer le ticket de caisse',
          style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
          minimumSize: const Size(0, 44),
        ),
      ),
    );
  }
}
