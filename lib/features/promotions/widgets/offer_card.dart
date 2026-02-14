import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../config/theme.dart';

const Map<String, Map<String, dynamic>> _colorMap = {
  'orange': {
    'start': Color(0xFFFF9800),
    'end': Color(0xFFFF5722),
    'badge': Color(0xFFE65100),
  },
  'green': {
    'start': Color(0xFF66BB6A),
    'end': Color(0xFF43A047),
    'badge': Color(0xFF2E7D32),
  },
  'purple': {
    'start': Color(0xFF9C27B0),
    'end': Color(0xFF7B1FA2),
    'badge': Color(0xFF4A148C),
  },
  'yellow': {
    'start': Color(0xFFFFC107),
    'end': Color(0xFFFF9800),
    'badge': Color(0xFFE65100),
  },
};

const Map<String, String> _categoryLabels = {
  'entrees': 'Entrées',
  'plats': 'Plats',
  'desserts': 'Desserts',
  'boissons': 'Boissons',
};

class OfferCard extends StatelessWidget {
  final Map<String, dynamic> offer;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onToggle;
  final bool confirmDelete;

  const OfferCard({
    super.key,
    required this.offer,
    required this.onEdit,
    required this.onDelete,
    this.onToggle,
    this.confirmDelete = false,
  });

  String _formatDate(dynamic d) {
    if (d == null) return '';
    try {
      final date = d is DateTime ? d : DateTime.parse(d.toString());
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return d.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorKey = (offer['color'] as String?) ?? 'orange';
    final colors = _colorMap[colorKey] ?? _colorMap['orange']!;
    final startColor = colors['start'] as Color;
    final endColor = colors['end'] as Color;
    final badgeColor = colors['badge'] as Color;

    final type = (offer['type'] as String?) ?? 'pourcentage';
    final value = offer['value'] ?? 0;
    final valueStr = type == 'pourcentage' ? '-$value%' : '-$value€';

    final cats = (offer['categories'] as List<dynamic>?) ?? [];
    final catLabels = cats.isNotEmpty
        ? cats.map((c) => _categoryLabels[c] ?? c.toString()).join(', ')
        : 'Toutes catégories';

    final minOrder = offer['minOrder'];
    final maxDiscount = offer['maxDiscount'];
    final isActive = offer['active'] == true;
    final allTime = offer['allTime'] == true;
    final dateActivation = offer['dateActivation'] ?? offer['activatedAt'];
    String? engagementInfo;
    if (isActive && dateActivation != null) {
      try {
        final activatedDate = DateTime.parse(dateActivation.toString());
        final engagementEnd = DateTime(activatedDate.year, activatedDate.month + 3, activatedDate.day);
        final now = DateTime.now();
        if (now.isBefore(engagementEnd)) {
          final remaining = engagementEnd.difference(now).inDays;
          engagementInfo = '$remaining jours restants d\'engagement';
        }
      } catch (_) {}
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [startColor, endColor],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    valueStr,
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  catLabels,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                if (minOrder != null && minOrder.toString().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        '≥${minOrder}€',
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      if (maxDiscount != null && maxDiscount.toString().isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Text(
                          'max -${maxDiscount}€',
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? AppColors.success.withValues(alpha: 0.12)
                                      : Colors.grey.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isActive ? 'Active' : 'Inactive',
                                  style: GoogleFonts.nunito(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isActive ? AppColors.success : Colors.grey,
                                  ),
                                ),
                              ),
                              if (onToggle != null) ...[
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: onToggle,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    width: 40,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: isActive ? AppColors.accent : const Color(0xFFCCCCCC),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: AnimatedAlign(
                                      duration: const Duration(milliseconds: 300),
                                      alignment: isActive ? Alignment.centerRight : Alignment.centerLeft,
                                      child: Container(
                                        margin: const EdgeInsets.all(2),
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle,
                                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 2)],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            allTime
                                ? 'Permanente'
                                : '${offer['startDate'] != null ? 'Du ${_formatDate(offer['startDate'])}' : ''}${offer['endDate'] != null ? ' au ${_formatDate(offer['endDate'])}' : ''}',
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textTertiary,
                            ),
                          ),
                          if ((offer['nom'] ?? offer['name'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              (offer['nom'] ?? offer['name'] ?? '').toString(),
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if ((offer['description'] ?? '').toString().isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              (offer['description'] ?? '').toString(),
                              style: GoogleFonts.nunito(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ActionButton(
                          icon: Icons.edit_outlined,
                          onTap: onEdit,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        _ActionButton(
                          icon: Icons.delete_outline,
                          onTap: onDelete,
                          color: confirmDelete ? AppColors.error : AppColors.textSecondary,
                          backgroundColor: confirmDelete
                              ? AppColors.error.withValues(alpha: 0.1)
                              : null,
                        ),
                      ],
                    ),
                  ],
                ),
                if (engagementInfo != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 12, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text(
                          engagementInfo,
                          style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color color;
  final Color? backgroundColor;

  const _ActionButton({
    required this.icon,
    required this.onTap,
    required this.color,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor ?? Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }
}
