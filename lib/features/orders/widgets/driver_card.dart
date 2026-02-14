import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';

class DriverCard extends StatelessWidget {
  final Map<String, dynamic> driver;
  final String? serviceStatus;
  final VoidCallback? onAction;

  const DriverCard({
    super.key,
    required this.driver,
    this.serviceStatus,
    this.onAction,
  });

  Color _getStatusColor(String? status) {
    final s = (status ?? '').toLowerCase();
    if (s.contains('arrivé') || s.contains('arrive')) return const Color(0xFF4CAF50);
    if (s.contains('route')) return const Color(0xFFFF9800);
    if (s.contains('livraison')) return const Color(0xFF700CBF);
    return const Color(0xFF9E9E9E);
  }

  Color _getStatusBg(String? status) {
    final s = (status ?? '').toLowerCase();
    if (s.contains('arrivé') || s.contains('arrive')) return const Color(0xFFE8F5E9);
    if (s.contains('route')) return const Color(0xFFFFF3E0);
    if (s.contains('livraison')) return const Color(0xFFF3E5F5);
    return const Color(0xFFF5F5F5);
  }

  ({String label, Color color}) _getCTA(String? ss) {
    if (ss == 'attente_livreur') {
      return (label: 'Remise au livreur ?', color: const Color(0xFFFF9800));
    }
    if (ss == 'en_livraison') {
      return (label: 'Suivre la commande', color: const Color(0xFF4CAF50));
    }
    return (label: "C'est prêt ?", color: const Color(0xFFFF9800));
  }

  @override
  Widget build(BuildContext context) {
    final driverName = driver['nom'] as String? ?? '';
    final driverStatus = driver['status'] as String?;
    final driverNumero = driver['numero'] as String?;

    final statusColor = _getStatusColor(driverStatus);
    final statusBg = _getStatusBg(driverStatus);
    final cta = _getCTA(serviceStatus);

    return Container(
      constraints: const BoxConstraints(minWidth: 140, maxWidth: 180),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.accent, AppColors.accentDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Icon(Icons.people, size: 22, color: Colors.white),
          ),
          const SizedBox(height: 8),
          if (driverStatus != null && driverStatus.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                driverStatus,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            driverName,
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (driverNumero != null && driverNumero.isNotEmpty) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'N° $driverNumero',
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          if (onAction != null) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: cta.color,
                  side: BorderSide(color: cta.color, width: 1.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 40),
                ),
                child: Text(
                  cta.label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: cta.color,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
