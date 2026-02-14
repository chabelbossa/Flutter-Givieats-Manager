import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../models/order.dart';

class CompletedOrderTable extends StatelessWidget {
  final List<Order> orders;
  final void Function(Order) onOrderClick;

  const CompletedOrderTable({
    super.key,
    required this.orders,
    required this.onOrderClick,
  });

  static List<String> get _months => [
    'jan_short', 'feb_short', 'mar_short', 'apr_short', 'may_short', 'jun_short',
    'jul_short', 'aug_short', 'sep_short', 'oct_short', 'nov_short', 'dec_short',
  ].map((k) => AppTranslations.get(k)).toList();

  static String _formatDateShort(DateTime? dateService) {
    if (dateService == null) return '—';
    try {
      final d = dateService;
      final h = d.hour.toString().padLeft(2, '0');
      final m = d.minute.toString().padLeft(2, '0');
      return 'le ${d.day} ${_months[d.month - 1]} ${d.year}, à $h:$m';
    } catch (_) {
      return '—';
    }
  }

  static String _formatOrderDate(DateTime? date, String? heure) {
    if (date == null) return '—';
    try {
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final dStart = DateTime(date.year, date.month, date.day);
      final diffDays = todayStart.difference(dStart).inDays;
      final heureStr = heure ?? '';
      if (diffDays == 0) return "Aujourd'hui, $heureStr";
      if (diffDays == 1) return 'Hier, $heureStr';
      return '${date.day} ${_months[date.month - 1]}, $heureStr';
    } catch (_) {
      return '${date.toIso8601String()}, ${heure ?? ''}';
    }
  }

  static String _getDeliveryStatusLabel(Order order) {
    final ds = order.deliveryStatus;
    if (ds != null && ds.isNotEmpty) return ds;
    final ef = (order.etatFacture ?? '').toLowerCase();
    final er = (order.etatReel ?? '').toLowerCase();
    final etat = order.etat.toLowerCase();
    if (ef.contains('no-show') || er.contains('absent')) return 'Client absent';
    if (ef.contains('annul') || er.contains('annul')) return 'Annulée';
    if (er.contains('refus')) return 'Refusée';
    final serviceDate = order.dateService ?? order.reservationPour;
    if (etat.contains('nouvelle') && serviceDate != null && serviceDate.isBefore(DateTime.now())) {
      return 'Refusée';
    }
    if (er.contains('livré') || er.contains('servi') || er.contains('clôturé')) return 'Livrée';
    return '';
  }

  static Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('absent')) return AppColors.accent;
    if (s.contains('annul')) return AppColors.accent;
    if (s.contains('refus')) return AppColors.error;
    if (s.contains('livr')) return AppColors.textSecondary;
    return AppColors.textPrimary;
  }

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Text('✅', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 8),
              Text(
                'Aucune commande',
                style: GoogleFonts.nunito(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Aucune commande dans cette catégorie pour le moment',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      itemCount: orders.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final order = orders[index];
        final status = _getDeliveryStatusLabel(order);
        final statusColor = _getStatusColor(status);
        final priceStr = order.prix.toStringAsFixed(2).replaceAll('.', ',');

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  SizedBox(
                    width: 120,
                    child: GestureDetector(
                      onTap: () => onOrderClick(order),
                      child: Text(
                        '#${order.numeroCommande.isNotEmpty ? order.numeroCommande : order.id}',
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 160,
                    child: Text(
                      _formatOrderDate(order.date, order.heure),
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: Text(
                      status,
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: statusColor,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _formatDateShort(order.dateService),
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  Text(
                    '$priceStr €',
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
