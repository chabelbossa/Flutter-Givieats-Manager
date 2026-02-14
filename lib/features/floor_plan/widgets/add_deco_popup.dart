import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';

class AddDecoPopup extends StatefulWidget {
  final VoidCallback onClose;
  final Function(FloorDecoration) onAdd;
  final FloorDecoration? existingDeco;

  const AddDecoPopup({
    super.key,
    required this.onClose,
    required this.onAdd,
    this.existingDeco,
  });

  @override
  State<AddDecoPopup> createState() => _AddDecoPopupState();
}

class _AddDecoPopupState extends State<AddDecoPopup> {
  static const _decoShapes = {'rect': 'Rectangle', 'circle': 'Cercle', 'square': 'Carré'};

  static const _presetColors = [
    0xFF0CC054, 0xFF8B4513, 0xFF5D4037, 0xFF22C55E, 0xFFE64A19,
    0xFFA8A29E, 0xFF6B7280, 0xFF93C5FD, 0xFF16A34A, 0xFF6B21A8,
    0xFFEF4444, 0xFF3B82F6, 0xFFFF9800, 0xFF700CBF, 0xFF9E9E9E, 0xFF000000,
  ];

  late String _type;
  late TextEditingController _labelController;
  late String _shape;
  late double _width;
  late double _height;
  late int _color;
  late double _rotation;

  bool get _isEdit => widget.existingDeco != null;

  @override
  void initState() {
    super.initState();
    final d = widget.existingDeco;
    _type = d?.type ?? decorationTypes[0]['key']!;
    _labelController = TextEditingController(text: d?.label ?? '');
    _shape = 'rect';
    _width = d?.width ?? 80;
    _height = d?.height ?? 120;
    _color = d?.color ?? 0xFF0CC054;
    _rotation = d?.rotation ?? 0;
  }

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Map<String, String>? get _selectedType => decorationTypes.firstWhere((d) => d['key'] == _type, orElse: () => decorationTypes[0]);

  FloorDecoration _buildDeco() {
    final w = _shape == 'circle' ? _width : _width;
    final h = _shape == 'circle' ? _width : _shape == 'square' ? _width : _height;
    return FloorDecoration(
      id: widget.existingDeco?.id ?? 'd-${DateTime.now().millisecondsSinceEpoch}',
      type: _type,
      label: _labelController.text.trim().isNotEmpty ? _labelController.text.trim() : (_selectedType?['label'] ?? 'Élément'),
      x: widget.existingDeco?.x ?? (100 + math.Random().nextDouble() * 300),
      y: widget.existingDeco?.y ?? (100 + math.Random().nextDouble() * 200),
      width: w,
      height: h,
      color: _color,
      rotation: _rotation,
    );
  }

  void _handleSave() {
    widget.onAdd(_buildDeco());
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF700CBF);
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
                  child: Text(
                    _isEdit ? 'Modifier la décoration' : 'Ajouter un élément décoratif',
                    style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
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
                  _label("Type d'élément"),
                  const SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1,
                    children: decorationTypes.map((d) {
                      final selected = _type == d['key'];
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _type = d['key']!;
                            if (_labelController.text.isEmpty) _labelController.text = d['label']!;
                          });
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: selected ? purple.withValues(alpha: 0.1) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: selected ? purple : const Color(0xFFE5E7EB), width: selected ? 2 : 1),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(d['emoji']!, style: const TextStyle(fontSize: 24)),
                              const SizedBox(height: 4),
                              Text(d['label']!, style: GoogleFonts.nunito(fontSize: 11, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? purple : Colors.grey[700])),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _label('Nom / Label'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _labelController,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Ex: Entrée principale, Mur séparation...',
                      hintStyle: GoogleFonts.nunito(color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple, width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Forme'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _decoShapes.entries.map((e) {
                      final selected = _shape == e.key;
                      return GestureDetector(
                        onTap: () => setState(() => _shape = e.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? orange : Colors.grey[100],
                            borderRadius: BorderRadius.circular(90),
                            border: Border.all(color: selected ? orange : const Color(0xFFE5E7EB)),
                          ),
                          child: Text(e.value, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: selected ? Colors.white : const Color(0xFF1A1A2E))),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _label('Dimensions'),
                  const SizedBox(height: 6),
                  if (_shape == 'circle' || _shape == 'square') ...[
                    _sliderRow(_shape == 'circle' ? 'Diamètre' : 'Taille', _width, 20, 300, (v) {
                      setState(() { _width = v; _height = v; });
                    }),
                  ] else ...[
                    _sliderRow('Largeur', _width, 20, 500, (v) => setState(() => _width = v)),
                    const SizedBox(height: 8),
                    _sliderRow('Hauteur', _height, 20, 500, (v) => setState(() => _height = v)),
                  ],
                  const SizedBox(height: 16),
                  _label('Couleur'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presetColors.map((c) {
                      final selected = _color == c;
                      return GestureDetector(
                        onTap: () => setState(() => _color = c),
                        child: Container(
                          width: 32, height: 32,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: Border.all(color: selected ? purple : Colors.grey[300]!, width: selected ? 3 : 1),
                          ),
                          child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _label('Rotation : ${_rotation.round()}°')),
                      IconButton(
                        icon: const Icon(Icons.rotate_left, size: 20),
                        onPressed: () => setState(() => _rotation = (_rotation - 45).clamp(0, 360)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.rotate_right, size: 20),
                        onPressed: () => setState(() => _rotation = (_rotation + 45) % 361),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderThemeData(activeTrackColor: purple, thumbColor: purple, inactiveTrackColor: purple.withValues(alpha: 0.2)),
                    child: Slider(value: _rotation, min: 0, max: 360, onChanged: (v) => setState(() => _rotation = v)),
                  ),
                  const SizedBox(height: 16),
                  _label('Aperçu'),
                  const SizedBox(height: 8),
                  _buildPreview(),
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
                  if (_isEdit)
                    TextButton.icon(
                      onPressed: () {
                        widget.onAdd(FloorDecoration(id: widget.existingDeco!.id, type: '__delete__', x: 0, y: 0, label: ''));
                        widget.onClose();
                      },
                      icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red),
                      label: Text('Supprimer', style: GoogleFonts.nunito(color: Colors.red, fontWeight: FontWeight.w600)),
                    ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                      textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('Enregistrer'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) {
    return Text(text, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)));
  }

  Widget _sliderRow(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[600])),
            Text('${value.round()} px', style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: const Color(0xFF700CBF),
            thumbColor: const Color(0xFF700CBF),
            inactiveTrackColor: const Color(0xFF700CBF).withValues(alpha: 0.2),
          ),
          child: Slider(value: value, min: min, max: max, onChanged: onChanged),
        ),
      ],
    );
  }

  Widget _buildPreview() {
    final rawW = _shape == 'circle' ? _width : _width;
    final rawH = _shape == 'circle' ? _width : _shape == 'square' ? _width : _height;
    final previewW = rawW.clamp(30, 200).toDouble();
    final previewH = rawH.clamp(30, 150).toDouble();

    BorderRadius borderRadius;
    if (_shape == 'circle') {
      borderRadius = BorderRadius.circular(previewW / 2);
    } else if (_shape == 'square') {
      borderRadius = BorderRadius.circular(8);
    } else {
      borderRadius = BorderRadius.circular(6);
    }

    return Container(
      width: double.infinity,
      height: 180,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: Transform.rotate(
          angle: _rotation * math.pi / 180,
          child: Container(
            width: previewW,
            height: _shape == 'square' ? previewW : previewH,
            decoration: BoxDecoration(
              color: Color(_color),
              borderRadius: borderRadius,
            ),
            child: Center(
              child: Text(
                '${_selectedType?['emoji'] ?? ''} ${_labelController.text.isNotEmpty ? _labelController.text : (_selectedType?['label'] ?? 'Élément')}',
                style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
