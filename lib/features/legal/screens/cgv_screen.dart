import 'package:flutter/material.dart';
import 'legal_page_screen.dart';

class CgvScreen extends StatelessWidget {
  const CgvScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalPageScreen(type: LegalPageType.cgv);
  }
}
