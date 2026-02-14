import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ReadOnlyBanner extends StatelessWidget {
  const ReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: Color(0xFFFFF3E0),
        border: Border(bottom: BorderSide(color: Color(0xFFFFCC80))),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, size: 16, color: Color(0xFFFF9800)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Mode lecture seule — Vous pouvez consulter mais pas modifier les données de cette page.',
              style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFE65100)),
            ),
          ),
        ],
      ),
    );
  }
}
