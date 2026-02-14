import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';
import 'chairs_painter.dart';

class AddTablePopup extends StatefulWidget {
  final VoidCallback onClose;
  final Function(FloorTable) onAdd;
  final FloorTable? existingTable;
  final Function(FloorTable)? onLiveUpdate;
  final List<int>? allTableNumbers;
  final Function(FloorTable)? onOpenQR;

  const AddTablePopup({
    super.key,
    required this.onClose,
    required this.onAdd,
    this.existingTable,
    this.onLiveUpdate,
    this.allTableNumbers,
    this.onOpenQR,
  });

  @override
  State<AddTablePopup> createState() => _AddTablePopupState();
}

class _AddTablePopupState extends State<AddTablePopup> {
  late TextEditingController _numberController;
  late int _capacity;
  late String _shape;
  late double _width;
  late double _height;
  late double _rotation;
  late bool _pmr;
  String? _numberError;

  bool get _isEdit => widget.existingTable != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existingTable;
    _numberController = TextEditingController(text: t != null ? '${t.number}' : '');
    if (t == null) {
      // Auto-suggest next available number
      final used = Set<int>.from(widget.allTableNumbers ?? []);
      int next = 1;
      while (used.contains(next)) {
        next++;
      }
      _numberController.text = '$next';
    }
    _capacity = t?.capacity ?? 4;
    _shape = t?.shape ?? 'circle';
    _width = t?.width ?? 80;
    _height = t?.height ?? 80;
    _rotation = t?.rotation ?? 0;
    _pmr = t?.pmr ?? false;
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  String get _tableName {
    final num = int.tryParse(_numberController.text);
    return num != null ? 'Table $num' : 'Table';
  }

  FloorTable _buildTable() {
    final num = int.tryParse(_numberController.text) ?? 0;
    final w = _shape == 'circle' ? _width : _width;
    final h = _shape == 'circle' ? _width : _height;
    return FloorTable(
      id: widget.existingTable?.id ?? 't-${DateTime.now().millisecondsSinceEpoch}',
      name: _tableName,
      number: num,
      capacity: _capacity,
      shape: _shape,
      x: widget.existingTable?.x ?? (100 + math.Random().nextDouble() * 300),
      y: widget.existingTable?.y ?? (100 + math.Random().nextDouble() * 200),
      tableState: widget.existingTable?.tableState ?? 'disponible',
      pinStatus: widget.existingTable?.pinStatus ?? 'libre',
      size: math.max(w, h),
      width: w,
      height: h,
      rotation: _rotation,
      pmr: _pmr,
    );
  }

  void _validateNumber(String val) {
    final n = int.tryParse(val);
    if (n == null) {
      setState(() => _numberError = null);
      return;
    }
    final usedNumbers = (widget.allTableNumbers ?? [])
        .where((x) => _isEdit ? x != widget.existingTable!.number : true)
        .toList();
    if (usedNumbers.contains(n)) {
      setState(() => _numberError = 'Le numéro $n est déjà utilisé');
    } else {
      setState(() => _numberError = null);
    }
  }

  void _onFieldChanged() {
    if (_isEdit && widget.onLiveUpdate != null) {
      widget.onLiveUpdate!(_buildTable());
    }
  }

  void _handleSubmit() {
    if (_numberController.text.isEmpty || _numberError != null) return;
    widget.onAdd(_buildTable());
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _isEdit ? 'Modifier la table' : 'Ajouter une table',
                    style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close, size: 22),
                ),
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
                  _sectionLabel('Numéro de la table', required: true),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _numberController,
                    keyboardType: TextInputType.number,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Numéro de la table',
                      hintStyle: GoogleFonts.nunito(color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: _numberError != null ? Colors.red : const Color(0xFFE5E7EB))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: purple, width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      errorText: _numberError,
                      errorStyle: GoogleFonts.nunito(fontSize: 12, color: Colors.red),
                    ),
                    onChanged: (val) {
                      _validateNumber(val);
                      _onFieldChanged();
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('Nombre de places', required: true),
                  const SizedBox(height: 6),
                  _buildStepper(
                    value: _capacity,
                    min: 1,
                    max: 20,
                    onChanged: (v) {
                      setState(() => _capacity = v);
                      _onFieldChanged();
                    },
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('Forme', required: true),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: tableShapes.entries.map((e) {
                      final selected = _shape == e.key;
                      return GestureDetector(
                        onTap: () {
                          setState(() => _shape = e.key);
                          _onFieldChanged();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: selected ? orange : Colors.grey[100],
                            borderRadius: BorderRadius.circular(90),
                            border: Border.all(color: selected ? orange : const Color(0xFFE5E7EB)),
                          ),
                          child: Text(
                            e.value,
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : const Color(0xFF1A1A2E),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  _sectionLabel('Dimensions'),
                  const SizedBox(height: 6),
                  if (_shape == 'circle') ...[
                    _sliderRow('Diamètre', _width, 30, 300, (v) {
                      setState(() { _width = v; _height = v; });
                      _onFieldChanged();
                    }),
                  ] else ...[
                    _sliderRow('Largeur', _width, 30, 400, (v) {
                      setState(() => _width = v);
                      _onFieldChanged();
                    }),
                    const SizedBox(height: 8),
                    _sliderRow('Hauteur', _height, 30, 400, (v) {
                      setState(() => _height = v);
                      _onFieldChanged();
                    }),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _sectionLabel('Rotation : ${_rotation.round()}°')),
                      IconButton(
                        icon: const Icon(Icons.rotate_left, size: 20),
                        onPressed: () {
                          setState(() => _rotation = (_rotation - 45).clamp(0, 360));
                          _onFieldChanged();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.rotate_right, size: 20),
                        onPressed: () {
                          setState(() => _rotation = (_rotation + 45) % 361);
                          _onFieldChanged();
                        },
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderThemeData(activeTrackColor: purple, thumbColor: purple, inactiveTrackColor: purple.withValues(alpha: 0.2)),
                    child: Slider(
                      value: _rotation,
                      min: 0,
                      max: 360,
                      onChanged: (v) {
                        setState(() => _rotation = v);
                        _onFieldChanged();
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.accessible, size: 20, color: Color(0xFF3B82F6)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Accès PMR',
                          style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Switch(
                        value: _pmr,
                        onChanged: (v) {
                          setState(() => _pmr = v);
                          _onFieldChanged();
                        },
                        activeColor: purple,
                      ),
                    ],
                  ),
                  Text(
                    'Accessible aux Personnes à Mobilité Réduite',
                    style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey),
                  ),
                  if (_isEdit && widget.onOpenQR != null) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          widget.onOpenQR!(_buildTable());
                        },
                        icon: const Icon(Icons.qr_code, size: 18),
                        label: Text('Gérer le QR Code', style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: purple,
                          side: const BorderSide(color: purple),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  _sectionLabel('Aperçu'),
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
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (_numberController.text.isEmpty || _numberError != null) ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                    textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: Text(_isEdit ? 'Modifier' : 'Ajouter la table'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text, {bool required = false}) {
    if (required) {
      return RichText(
        text: TextSpan(
          text: text,
          style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
          children: const [TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700))],
        ),
      );
    }
    return Text(
      text,
      style: GoogleFonts.nunito(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF6B7280)),
    );
  }

  Widget _buildStepper({required int value, required int min, required int max, required ValueChanged<int> onChanged}) {
    return Row(
      children: [
        _stepperButton(Icons.remove, value > min ? () => onChanged(value - 1) : null),
        const SizedBox(width: 16),
        Text('$value', style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(width: 16),
        _stepperButton(Icons.add, value < max ? () => onChanged(value + 1) : null),
      ],
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: onTap != null ? const Color(0xFF700CBF) : Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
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
    final previewW = _shape == 'circle' ? _width.clamp(40, 200).toDouble() : _width.clamp(40, 200).toDouble();
    final previewH = _shape == 'circle' ? _width.clamp(40, 200).toDouble() : _height.clamp(40, 150).toDouble();

    final stateColor = Color(tableStates[widget.existingTable?.tableState ?? 'disponible']?['color'] as int? ?? 0xFF22C55E);

    BorderRadius borderRadius;
    if (_shape == 'circle') {
      borderRadius = BorderRadius.circular(previewW / 2);
    } else if (_shape == 'losange') {
      borderRadius = BorderRadius.circular(4);
    } else {
      borderRadius = BorderRadius.circular(8);
    }

    final previewTable = FloorTable(
      id: 'preview',
      name: _tableName,
      number: int.tryParse(_numberController.text) ?? 0,
      capacity: _capacity,
      shape: _shape,
      x: 0,
      y: 0,
      width: previewW,
      height: previewH,
    );

    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Center(
        child: SizedBox(
          width: previewW + 30,
          height: previewH + 30,
          child: CustomPaint(
            painter: ChairsPainter(table: previewTable),
            child: Center(
              child: Transform.rotate(
                angle: _rotation * math.pi / 180,
                child: Transform(
                  alignment: Alignment.center,
                  transform: _shape == 'losange' ? (Matrix4.identity()..rotateZ(math.pi / 4)) : Matrix4.identity(),
                  child: Container(
                    width: previewW,
                    height: previewH,
                    decoration: BoxDecoration(
                      color: stateColor,
                      borderRadius: borderRadius,
                      border: Border.all(color: const Color(0xFF700CBF), width: 3),
                    ),
                    child: Center(
                      child: Transform(
                        alignment: Alignment.center,
                        transform: _shape == 'losange' ? (Matrix4.identity()..rotateZ(-math.pi / 4)) : Matrix4.identity(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _tableName,
                              style: GoogleFonts.nunito(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                decoration: TextDecoration.underline,
                                decorationColor: Colors.white,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.people, size: 11, color: Colors.white70),
                                const SizedBox(width: 2),
                                Text(
                                  '$_capacity places',
                                  style: GoogleFonts.nunito(fontSize: 10, color: Colors.white70),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
