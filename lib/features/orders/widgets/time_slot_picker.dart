import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';

class TimeSlotPicker extends StatefulWidget {
  final List<String> selectedSlots;
  final ValueChanged<List<String>> onSlotsChange;

  const TimeSlotPicker({
    super.key,
    required this.selectedSlots,
    required this.onSlotsChange,
  });

  @override
  State<TimeSlotPicker> createState() => _TimeSlotPickerState();
}

class _TimeSlotPickerState extends State<TimeSlotPicker> {
  bool _open = false;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  static const Map<String, List<String>> _deliveryTimeSlots = {
    'PETIT DÉJEUNER': ['09:00', '09:30', '10:00', '10:30'],
    'DÉJEUNER': [
      '11:00', '11:30', '12:00', '12:30',
      '13:00', '13:30', '14:00', '14:30',
      '15:00', '15:30',
    ],
    'HAPPY HOUR': ['16:00', '16:30', '17:00', '17:30'],
    'DÎNER': [
      '18:00', '18:30', '19:00', '19:30',
      '20:00', '20:30', '21:00', '21:30',
    ],
  };

  String get _label {
    if (widget.selectedSlots.isEmpty) return 'Toutes les heures';
    if (widget.selectedSlots.length == 1) return widget.selectedSlots[0];
    return '${widget.selectedSlots.length} créneaux';
  }

  void _toggleSlot(String slot) {
    final slots = List<String>.from(widget.selectedSlots);
    if (slots.contains(slot)) {
      slots.remove(slot);
    } else {
      slots.add(slot);
    }
    widget.onSlotsChange(slots);
  }

  void _togglePanel() {
    if (_open) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
  }

  void _showOverlay() {
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _removeOverlay,
              behavior: HitTestBehavior.opaque,
              child: const SizedBox.expand(),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            offset: const Offset(0, 46),
            child: Material(
              elevation: 0,
              color: Colors.transparent,
              child: _buildPanel(),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _open = true);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (mounted) setState(() => _open = false);
  }

  @override
  void dispose() {
    _removeOverlay();
    super.dispose();
  }

  Widget _buildPanel() {
    return StatefulBuilder(
      builder: (context, setOverlayState) {
        return Container(
          width: 340,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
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
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _removeOverlay,
                    child: Container(
                      width: 32,
                      height: 32,
                      margin: const EdgeInsets.only(top: 2),
                      child: const Icon(
                        Icons.chevron_left,
                        size: 18,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Choisir une heure ou une tranche d'heure",
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Cliquez un par un sur les heures souhaitées pour filtrer',
                          style: GoogleFonts.nunito(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 400),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _deliveryTimeSlots.entries.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.key,
                              style: GoogleFonts.nunito(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textTertiary,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 4,
                              runSpacing: 4,
                              children: entry.value.map((slot) {
                                final isSelected = widget.selectedSlots.contains(slot);
                                return GestureDetector(
                                  onTap: () {
                                    _toggleSlot(slot);
                                    setOverlayState(() {});
                                    _overlayEntry?.markNeedsBuild();
                                  },
                                  child: Container(
                                    constraints: const BoxConstraints(minWidth: 52, minHeight: 36),
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.accent : AppColors.surface,
                                      borderRadius: BorderRadius.circular(AppRadius.sm),
                                      border: Border.all(
                                        color: isSelected ? AppColors.accent : AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      slot,
                                      style: GoogleFonts.nunito(
                                        fontSize: 12,
                                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                        color: isSelected ? Colors.white : AppColors.textPrimary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (widget.selectedSlots.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    widget.onSlotsChange([]);
                    setOverlayState(() {});
                    _overlayEntry?.markNeedsBuild();
                  },
                  child: Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 36),
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Effacer la sélection',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                        decoration: TextDecoration.underline,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _togglePanel,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.access_time, size: 14, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Text(
                _label,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
