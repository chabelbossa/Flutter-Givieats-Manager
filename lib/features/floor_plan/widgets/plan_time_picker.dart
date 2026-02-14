import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Map<String, List<String>> _timeSlots = {
  'Petit déj.': [
    '07:00', '07:30', '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
  ],
  'Déjeuner': [
    '11:00', '11:30', '12:00', '12:30', '13:00', '13:30', '14:00', '14:30',
  ],
  'Happy Hour': [
    '15:00', '15:30', '16:00', '16:30', '17:00', '17:30', '18:00', '18:30',
  ],
  'Dîner': [
    '19:00', '19:30', '20:00', '20:30', '21:00', '21:30', '22:00', '22:30', '23:00', '23:30',
  ],
};

class PlanTimePicker extends StatelessWidget {
  final String value;
  final Function(String) onChange;
  final VoidCallback onClose;

  const PlanTimePicker({
    super.key,
    required this.value,
    required this.onChange,
    required this.onClose,
  });

  static const _purple = Color(0xFF700CBF);

  String _getCurrentTimeSlot() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute < 30 ? '00' : '30';
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClose,
      child: Container(
        color: Colors.black26,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 340,
              constraints: const BoxConstraints(maxHeight: 500),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Choisir une heure',
                            style: GoogleFonts.nunito(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: onClose,
                          icon: const Icon(Icons.close, size: 20),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      'Créneaux de 30 min par service',
                      style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: _timeSlots.entries.map((entry) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key,
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF6B7280),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: entry.value.map((slot) {
                                    final isSelected = value == slot;
                                    return GestureDetector(
                                      onTap: () {
                                        onChange(slot);
                                        onClose();
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: isSelected ? _purple : Colors.grey[100],
                                          borderRadius: BorderRadius.circular(90),
                                          border: Border.all(
                                            color: isSelected ? _purple : const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: Text(
                                          slot,
                                          style: GoogleFonts.nunito(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected ? Colors.white : const Color(0xFF1A1A2E),
                                          ),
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          onChange(_getCurrentTimeSlot());
                          onClose();
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: _purple,
                          textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        child: const Text('Maintenant'),
                      ),
                    ),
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
