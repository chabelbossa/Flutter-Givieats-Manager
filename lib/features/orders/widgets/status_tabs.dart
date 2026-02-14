import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';

class StatusTabs extends StatelessWidget {
  final String selected;
  final String orderType;
  final ValueChanged<String> onChanged;
  final Map<String, int> statusCounts;

  const StatusTabs({
    super.key,
    required this.selected,
    required this.orderType,
    required this.onChanged,
    this.statusCounts = const {},
  });

  List<_StatusColumn> _getColumnsForType() {
    switch (orderType) {
      case 'livraison':
        return const [
          _StatusColumn(key: 'upcoming', label: 'À venir', icon: Icons.calendar_today, color: Color(0xFFFF9800)),
          _StatusColumn(key: 'pending', label: 'À traiter maintenant', icon: Icons.access_time, color: Color(0xFFE91E63)),
          _StatusColumn(key: 'service', label: 'En cours de service', icon: Icons.delivery_dining, color: Color(0xFF4CAF50)),
          _StatusColumn(key: 'completed', label: 'Livrées', icon: Icons.check_circle_outline, color: Color(0xFF2196F3)),
        ];
      case 'emporter':
        return const [
          _StatusColumn(key: 'upcoming', label: 'À venir', icon: Icons.calendar_today, color: Color(0xFFFF9800)),
          _StatusColumn(key: 'pending', label: 'À traiter maintenant', icon: Icons.access_time, color: Color(0xFFE91E63)),
          _StatusColumn(key: 'service', label: 'En cours de service', icon: Icons.shopping_bag_outlined, color: Color(0xFF4CAF50)),
          _StatusColumn(key: 'completed', label: 'Récupérées', icon: Icons.check_circle_outline, color: Color(0xFF2196F3)),
        ];
      case 'reservation':
        return const [
          _StatusColumn(key: 'upcoming', label: 'À venir', icon: Icons.calendar_today, color: Color(0xFFFF9800)),
          _StatusColumn(key: 'pending', label: 'À traiter maintenant', icon: Icons.access_time, color: Color(0xFFE91E63)),
          _StatusColumn(key: 'service', label: 'En cours de service', icon: Icons.restaurant, color: Color(0xFF4CAF50)),
          _StatusColumn(key: 'completed', label: 'Clôturées', icon: Icons.check_circle_outline, color: Color(0xFF2196F3)),
        ];
      default:
        return const [
          _StatusColumn(key: 'upcoming', label: 'À venir', icon: Icons.calendar_today, color: Color(0xFFFF9800)),
          _StatusColumn(key: 'pending', label: 'À traiter maintenant', icon: Icons.access_time, color: Color(0xFFE91E63)),
          _StatusColumn(key: 'service', label: 'En cours de service', icon: Icons.restaurant, color: Color(0xFF4CAF50)),
          _StatusColumn(key: 'completed', label: 'Terminées', icon: Icons.check_circle_outline, color: Color(0xFF2196F3)),
        ];
    }
  }

  static List<(String, String)> getSubStatusOptions(String statusColumn, String orderType) {
    switch (statusColumn) {
      case 'upcoming':
        return [
          ('all', 'Toutes les commandes à venir'),
          ('en_attente_acceptation', "En attente d'acceptation"),
          ('en_attente_preparation', 'En attente de préparation'),
          ('annule', 'Annulée'),
        ];
      case 'pending':
        return [
          ('all', 'Toutes les commandes à traiter'),
          ('urgente', 'Urgente'),
          ('standard', 'Standard'),
        ];
      case 'service':
        if (orderType == 'livraison') {
          return [
            ('all', 'Toutes les commandes en cours'),
            ('en_cuisine', 'En cuisine / préparation'),
            ('attente_livreur', 'En attente du livreur'),
            ('en_livraison', 'En cours de livraison'),
          ];
        } else if (orderType == 'emporter') {
          return [
            ('all', 'Toutes les commandes en cours'),
            ('en_cuisine', 'En cuisine / préparation'),
            ('pret_a_recuperer', 'Prêt à récupérer'),
          ];
        } else if (orderType == 'reservation') {
          return [
            ('all', 'Toutes les commandes en cours'),
            ('en_cuisine', 'En cuisine / préparation'),
            ('service_demarre', 'Service démarré'),
          ];
        }
        return [
          ('all', 'Toutes les commandes en cours'),
          ('en_cuisine', 'En cuisine / préparation'),
          ('service_demarre', 'Service démarré'),
          ('pret_a_recuperer', 'Prêt à récupérer'),
          ('attente_livreur', 'En attente du livreur'),
          ('en_livraison', 'En cours de livraison'),
        ];
      case 'completed':
        if (orderType == 'livraison') {
          return [
            ('all', 'Toutes les commandes'),
            ('livree', 'Livrée'),
            ('refusee', 'Refusée'),
          ];
        } else if (orderType == 'emporter') {
          return [
            ('all', 'Toutes les commandes'),
            ('livree', 'Récupérée'),
            ('refusee', 'Refusée'),
          ];
        } else if (orderType == 'reservation') {
          return [
            ('all', 'Toutes les commandes'),
            ('livree', 'Clôturée'),
            ('refusee', 'Refusée'),
          ];
        }
        return [
          ('all', 'Toutes les commandes'),
          ('livree', 'Terminée'),
          ('refusee', 'Refusée'),
        ];
      default:
        return [('all', 'Toutes')];
    }
  }

  @override
  Widget build(BuildContext context) {
    final columns = _getColumnsForType();
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: columns.map((col) {
            final isActive = selected == col.key;
            final count = statusCounts[col.key] ?? 0;

            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => onChanged(col.key),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.accent : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: isActive
                        ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 8, offset: const Offset(0, 2))]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: isActive ? Colors.white : col.color.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        col.icon,
                        size: 18,
                        color: isActive ? Colors.white : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        col.label,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive ? Colors.white : AppColors.textSecondary,
                        ),
                      ),
                      if (count > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isActive
                                ? Colors.white.withValues(alpha: 0.3)
                                : col.color,
                            borderRadius: BorderRadius.circular(90),
                          ),
                          child: Text(
                            '$count',
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _StatusColumn {
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  const _StatusColumn({
    required this.key,
    required this.label,
    required this.icon,
    required this.color,
  });
}
