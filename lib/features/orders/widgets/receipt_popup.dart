import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../models/order.dart';

class ReceiptPopup extends StatelessWidget {
  final Order order;
  final VoidCallback onClose;

  const ReceiptPopup({
    super.key,
    required this.order,
    required this.onClose,
  });

  String _formatReceiptDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final yyyy = date.year.toString();
    final hh = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy $hh:$min';
  }

  double _calcMealTotal(OrderItem meal) {
    return meal.subtotal;
  }

  @override
  Widget build(BuildContext context) {
    final isCancelledOrRefused =
        (order.etatFacture ?? '').toLowerCase().contains('annul') ||
        (order.etatReel ?? '').toLowerCase().contains('annul') ||
        (order.etatReel ?? '').toLowerCase().contains('refus');
    final isAccepted = !order.etat.toLowerCase().contains('nouvelle');

    if (!isAccepted || isCancelledOrRefused) {
      return const SizedBox.shrink();
    }

    final repas = order.repas;
    final total = repas.fold<double>(0.0, (sum, r) => sum + _calcMealTotal(r));
    const tvaRate = 10;
    final tvaAmount = total * tvaRate / (100 + tvaRate);
    final totalHT = total - tvaAmount;
    final isGrouped = order.isGrouped;
    final isReservation = order.type.toLowerCase().contains('reservation') ||
        order.type.toLowerCase().contains('réservation');

    return GestureDetector(
      onTap: onClose,
      child: Material(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 380,
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.95,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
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
                  _buildNavBar(),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                      child: _buildReceiptContent(total, tvaAmount, totalHT, isGrouped, isReservation),
                    ),
                  ),
                  _buildBottomBar(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: onClose,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: const Icon(Icons.chevron_left, size: 20, color: AppColors.textPrimary),
            ),
          ),
          Text(
            'Ticket de caisse',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          InkWell(
            onTap: onClose,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              child: const Icon(Icons.close, size: 20, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptContent(double total, double tvaAmount, double totalHT, bool isGrouped, bool isReservation) {
    return Column(
      children: [
        _buildRestaurantHeader(),
        const SizedBox(height: 12),
        _buildOrderInfo(),
        const SizedBox(height: 8),
        _buildGiveatsBadge(isReservation),
        const SizedBox(height: 8),
        _buildTraiteInfo(),
        if (isGrouped) ...[
          const SizedBox(height: 8),
          _buildGroupLabel(),
        ],
        const SizedBox(height: 16),
        _buildClientSection(),
        const SizedBox(height: 8),
        _buildDashedDivider(),
        const SizedBox(height: 8),
        _buildItemsSection(),
        const SizedBox(height: 8),
        _buildDashedDivider(),
        const SizedBox(height: 14),
        _buildTotalSection(total),
        const SizedBox(height: 8),
        _buildTvaSection(tvaAmount, totalHT, total),
        const SizedBox(height: 8),
        _buildPaymentSection(total),
        const SizedBox(height: 8),
        _buildGeedsSection(),
        if (order.commentaire != null && order.commentaire!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildCommentSection(),
        ],
        const SizedBox(height: 16),
        _buildDashedDivider(),
        const SizedBox(height: 12),
        Text(
          'Merci de votre visite !',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Powered by Giveats',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 11,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }

  Widget _buildRestaurantHeader() {
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Text(
            'Giveats Restaurant',
            style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Ticket de caisse',
            style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.background,
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Commande N° ${order.numeroCommande.isNotEmpty ? order.numeroCommande : order.id} - ${order.typeLabel}',
          style: GoogleFonts.nunito(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildGiveatsBadge(bool isReservation) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.accentLight,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                'G',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: AppColors.accentLight,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              'Giveats${isReservation && order.tableNumber != null ? ' - Table n° ${order.tableNumber}' : ''}',
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTraiteInfo() {
    final isDelivery = order.type.toLowerCase().contains('livraison');
    final isReservation = order.type.toLowerCase().contains('reservation') ||
        order.type.toLowerCase().contains('réservation');
    return Column(
      children: [
        Text(
          'Traité par (serveur): ${order.client}',
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
        ),
        if (isDelivery)
          Text(
            'Type: Livraison',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
          ),
        if (isReservation && order.tableNumber != null)
          Text(
            'Table : ${order.tableNumber}',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
          ),
        if (isReservation && order.nombrePersonnes != null && order.nombrePersonnes! > 0)
          Text(
            '${order.nombrePersonnes} convive${order.nombrePersonnes! > 1 ? 's' : ''}',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
          ),
      ],
    );
  }

  Widget _buildGroupLabel() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F5FF),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        'Commande Groupée - ${order.groupRole == 'hote' ? 'Hôte' : 'Guest'}',
        style: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildClientSection() {
    return Column(
      children: [
        Text(
          order.client,
          style: GoogleFonts.nunito(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'Prévue pour le',
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          _formatReceiptDate(order.date),
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontStyle: FontStyle.italic,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildDashedDivider() {
    return LayoutBuilder(
      builder: (context, constraints) {
        const dashWidth = 5.0;
        final dashCount = (constraints.maxWidth / (dashWidth * 2)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(dashCount, (_) => Container(
            width: dashWidth,
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: dashWidth / 2),
            color: AppColors.border,
          )),
        );
      },
    );
  }

  Widget _buildItemsSection() {
    return Column(
      children: order.repas.map((meal) {
        final qty = meal.quantite > 0 ? meal.quantite : 1;
        final mealBase = meal.prix * qty;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$qty  ${meal.nom}',
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    mealBase.toStringAsFixed(2),
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              ...meal.toppings.expand((t) => [
                Padding(
                  padding: const EdgeInsets.only(left: 14, top: 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '+ ${t.nom}',
                          style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ),
                      if (t.prix > 0)
                        Text(
                          '+${t.prix.toStringAsFixed(2)} €',
                          style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
                        ),
                    ],
                  ),
                ),
                ...t.sousToppings.map((st) => Padding(
                  padding: const EdgeInsets.only(left: 28, top: 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '- ${st.nom}',
                          style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                        ),
                      ),
                      if (st.prix > 0)
                        Text(
                          '+${st.prix.toStringAsFixed(2)} €',
                          style: GoogleFonts.nunito(fontSize: 11, color: AppColors.textTertiary),
                        ),
                    ],
                  ),
                )),
              ]),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTotalSection(double total) {
    return Center(
      child: Text(
        'PAYÉ : ${total.toStringAsFixed(2)} €',
        style: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildTvaSection(double tvaAmount, double totalHT, double total) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TVA %', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text('TVA €', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text('Total HT', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text('Total TTC', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 6),
          Container(height: 1, color: AppColors.borderLight),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('10%', style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
              Text(tvaAmount.toStringAsFixed(2), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
              Text(totalHT.toStringAsFixed(2), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
              Text(total.toStringAsFixed(2), style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection(double total) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Moyen de paiement',
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MasterCard',
                    style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                  ),
                  Text(
                    '**** **** **** 5468',
                    style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textTertiary),
                  ),
                ],
              ),
              Text(
                '${total.toStringAsFixed(2)} €',
                style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGeedsSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          Text(
            'Geeds',
            style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            'Thanks to this order you win :',
            style: GoogleFonts.nunito(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Text(
              '40 geeds',
              style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Commentaire :',
            style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            order.commentaire ?? '',
            style: GoogleFonts.nunito(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: Center(
        child: TextButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.print, size: 18),
          label: Text(
            'Imprimer',
            style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600),
          ),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.textSecondary,
            minimumSize: const Size(0, 36),
          ),
        ),
      ),
    );
  }
}
