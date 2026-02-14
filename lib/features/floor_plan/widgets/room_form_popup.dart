import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';

class RoomFormPopup extends StatefulWidget {
  final VoidCallback onClose;
  final Function(String name, int bgColor, String? bgImage) onSave;
  final FloorRoom? existingRoom;

  const RoomFormPopup({
    super.key,
    required this.onClose,
    required this.onSave,
    this.existingRoom,
  });

  @override
  State<RoomFormPopup> createState() => _RoomFormPopupState();
}

class _RoomFormPopupState extends State<RoomFormPopup> {
  static const _presetColors = [
    0xFFF5E6D3, 0xFFE8D5B7, 0xFFD4E6F1, 0xFFFADBD8, 0xFFD5F5E3,
    0xFFF9E79F, 0xFFE8DAEF, 0xFFD6DBDF, 0xFFF5CBA7, 0xFFAED6F1,
    0xFFABEBC6, 0xFFF1948A, 0xFFBB8FCE, 0xFF85C1E9, 0xFF82E0AA,
  ];

  late TextEditingController _nameController;
  late int _bgColor;
  late TextEditingController _bgImageController;

  bool get _isEdit => widget.existingRoom != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existingRoom?.name ?? '');
    _bgColor = widget.existingRoom?.bgColor ?? 0xFFF5E6D3;
    _bgImageController = TextEditingController(text: widget.existingRoom?.bgImage ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bgImageController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (_nameController.text.trim().isEmpty) return;
    final bgImage = _bgImageController.text.trim().isNotEmpty ? _bgImageController.text.trim() : null;
    widget.onSave(_nameController.text.trim(), _bgColor, bgImage);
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
                    _isEdit ? 'Modifier la salle' : 'Ajouter une nouvelle salle',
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
                  _label('Nom', required: true),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _nameController,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Ex: Terrasse',
                      hintStyle: GoogleFonts.nunito(color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple, width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),
                  _label('Couleur de fond de la salle'),
                  const SizedBox(height: 4),
                  Text('Sélectionnez une couleur disponible', style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _presetColors.map((c) {
                      final selected = _bgColor == c;
                      return GestureDetector(
                        onTap: () => setState(() => _bgColor = c),
                        child: Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: Color(c),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected ? purple : Colors.grey[300]!,
                              width: selected ? 3 : 1,
                            ),
                          ),
                          child: selected ? const Icon(Icons.check, size: 16, color: Colors.white) : null,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  _label('Image de fond (optionnel)'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _bgImageController,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'URL de l\'image...',
                      hintStyle: GoogleFonts.nunito(color: Colors.grey),
                      prefixIcon: const Icon(Icons.image_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple, width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Aperçu'),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Color(_bgColor),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Center(
                      child: Text(
                        _nameController.text.isNotEmpty ? _nameController.text : 'Nouvelle salle',
                        style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
                      ),
                    ),
                  ),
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
                  Expanded(
                    child: OutlinedButton(
                      onPressed: widget.onClose,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                        side: BorderSide(color: Colors.grey[300]!),
                      ),
                      child: Text('Annuler', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _nameController.text.trim().isEmpty ? null : _handleSave,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orange,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                        textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      child: const Text('Enregistrer'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false}) {
    if (required) {
      return RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
          children: const [TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700))],
        ),
      );
    }
    return Text(text, style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)));
  }
}
