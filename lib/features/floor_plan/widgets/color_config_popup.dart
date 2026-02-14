import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';

class ColorConfigPopup extends StatefulWidget {
  final VoidCallback onClose;
  final Map<String, int> tableColors;
  final Map<String, int> pinColors;
  final Function(Map<String, int>, Map<String, int>) onApply;

  const ColorConfigPopup({
    super.key,
    required this.onClose,
    required this.tableColors,
    required this.pinColors,
    required this.onApply,
  });

  @override
  State<ColorConfigPopup> createState() => _ColorConfigPopupState();
}

class _ColorConfigPopupState extends State<ColorConfigPopup> {
  static const _presetColors = [
    0xFF22C55E, 0xFFEF4444, 0xFF9E9E9E, 0xFFFF9800, 0xFF3B82F6,
    0xFF700CBF, 0xFFE91E63, 0xFF00BCD4, 0xFF4CAF50, 0xFFFF5722,
    0xFF9C27B0, 0xFF607D8B, 0xFFFFC107, 0xFF795548, 0xFF8BC34A,
    0xFF2196F3,
  ];

  late Map<String, int> _tColors;
  late Map<String, int> _pColors;
  String? _editingKey;

  @override
  void initState() {
    super.initState();
    _tColors = Map<String, int>.from(widget.tableColors);
    _pColors = Map<String, int>.from(widget.pinColors);
  }

  void _resetDefaults() {
    setState(() {
      _tColors = Map<String, int>.from(defaultTableColors);
      _pColors = Map<String, int>.from(defaultPinColors);
      _editingKey = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF9800);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Charte graphique plan de table', style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E))),
                      Text('Code couleur des tables', style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                IconButton(onPressed: widget.onClose, icon: const Icon(Icons.close, size: 22)),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader('Couleurs des états de table'),
                  const SizedBox(height: 10),
                  ...tableStates.entries.map((e) => _colorRow(
                    key: 'table_${e.key}',
                    label: (e.value['label'] as String?) ?? e.key,
                    color: _tColors[e.key] ?? (e.value['color'] as int),
                    onColorChanged: (c) => setState(() => _tColors[e.key] = c),
                  )),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  _sectionHeader('Couleurs des statuts pin'),
                  const SizedBox(height: 10),
                  ...pinStatuses.entries.map((e) => _colorRow(
                    key: 'pin_${e.key}',
                    label: (e.value['label'] as String?) ?? e.key,
                    color: _pColors[e.key] ?? (e.value['color'] as int),
                    onColorChanged: (c) => setState(() => _pColors[e.key] = c),
                  )),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: _resetDefaults,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text('Réinitialiser', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                    style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      widget.onApply(_tColors, _pColors);
                      widget.onClose();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                      textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('Appliquer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(text, style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)));
  }

  Widget _colorRow({required String key, required String label, required int color, required ValueChanged<int> onColorChanged}) {
    final isEditing = _editingKey == key;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(child: Text(label, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w500))),
              GestureDetector(
                onTap: () => setState(() => _editingKey = isEditing ? null : key),
                child: Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: Color(color),
                    shape: BoxShape.circle,
                    border: Border.all(color: isEditing ? const Color(0xFF700CBF) : Colors.grey[300]!, width: isEditing ? 2.5 : 1.5),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Color(color),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(label, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
            ],
          ),
        ),
        if (isEditing)
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetColors.map((c) {
                final selected = color == c;
                return GestureDetector(
                  onTap: () {
                    onColorChanged(c);
                    setState(() => _editingKey = null);
                  },
                  child: Container(
                    width: 30, height: 30,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? const Color(0xFF700CBF) : Colors.grey[300]!, width: selected ? 3 : 1),
                    ),
                    child: selected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
