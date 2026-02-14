import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../data/tables.dart';

class ManualReservationPopup extends StatefulWidget {
  final FloorTable table;
  final VoidCallback onClose;
  final Function(Map<String, dynamic> data) onConfirm;
  final DateTime? planDate;
  final String? planTime;

  const ManualReservationPopup({
    super.key,
    required this.table,
    required this.onClose,
    required this.onConfirm,
    this.planDate,
    this.planTime,
  });

  @override
  State<ManualReservationPopup> createState() => _ManualReservationPopupState();
}

class _ManualReservationPopupState extends State<ManualReservationPopup> {
  static const _purple = Color(0xFF700CBF);
  static const _orange = Color(0xFFFF9800);

  late TextEditingController _clientNameController;
  late TextEditingController _phoneController;
  late TextEditingController _notesController;
  late int _persons;
  late DateTime _date;
  late String _time;
  bool _showTimePicker = false;

  final List<String> _timeSlots = [];

  @override
  void initState() {
    super.initState();
    _clientNameController = TextEditingController();
    _phoneController = TextEditingController();
    _notesController = TextEditingController();
    _persons = 1;

    final now = DateTime.now();
    _date = widget.planDate ?? DateTime(now.year, now.month, now.day);

    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute < 30 ? '00' : '30';
    _time = widget.planTime ?? '$h:$m';

    for (int hour = 7; hour <= 23; hour++) {
      for (int min = 0; min < 60; min += 30) {
        _timeSlots.add('${hour.toString().padLeft(2, '0')}:${min.toString().padLeft(2, '0')}');
      }
    }
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    if (_clientNameController.text.trim().isEmpty) return;

    widget.onConfirm({
      'tableId': widget.table.id,
      'clientName': _clientNameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'persons': _persons,
      'date': '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
      'time': _time,
      'notes': _notesController.text.trim(),
    });
  }

  String _formatDate(DateTime d) {
    const months = [
      'janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin',
      'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.table;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                    'Réservation manuelle',
                    style: GoogleFonts.nunito(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1A1A2E),
                    ),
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
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _purple.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _purple.withValues(alpha: 0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.table_restaurant, size: 20, color: _purple),
                        const SizedBox(width: 8),
                        Text(
                          '${t.name} — N°${t.number}',
                          style: GoogleFonts.nunito(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _purple,
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.people, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${t.capacity} places',
                          style: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[700]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  _label('Nom du client', required: true),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _clientNameController,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: _inputDecoration('Nom du client'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  _label('Téléphone'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: _inputDecoration('Numéro de téléphone'),
                  ),
                  const SizedBox(height: 16),
                  _label('Nombre de personnes', required: true),
                  const SizedBox(height: 6),
                  _buildStepper(),
                  const SizedBox(height: 16),
                  _label('Date', required: true),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          _formatDate(_date),
                          style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF1A1A2E)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Heure', required: true),
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => setState(() => _showTimePicker = !_showTimePicker),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 8),
                          Text(
                            _time,
                            style: GoogleFonts.nunito(fontSize: 14, color: const Color(0xFF1A1A2E)),
                          ),
                          const Spacer(),
                          Icon(
                            _showTimePicker ? Icons.expand_less : Icons.expand_more,
                            size: 20,
                            color: Colors.grey[600],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_showTimePicker)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      constraints: const BoxConstraints(maxHeight: 180),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _timeSlots.length,
                        itemBuilder: (context, index) {
                          final slot = _timeSlots[index];
                          final isActive = slot == _time;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _time = slot;
                                _showTimePicker = false;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              color: isActive ? _purple.withValues(alpha: 0.1) : Colors.transparent,
                              child: Text(
                                slot,
                                style: GoogleFonts.nunito(
                                  fontSize: 14,
                                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                                  color: isActive ? _purple : const Color(0xFF1A1A2E),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  _label('Notes (optionnel)'),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    style: GoogleFonts.nunito(fontSize: 14),
                    decoration: _inputDecoration('Notes supplémentaires...'),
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
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _clientNameController.text.trim().isEmpty ? null : _handleConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey[300],
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                        textStyle: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      child: const Text('Confirmer la réservation'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: widget.onClose,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey[700],
                        textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      child: const Text('Annuler'),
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
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6B7280),
          ),
          children: const [TextSpan(text: ' *', style: TextStyle(color: Color(0xFFE53935), fontWeight: FontWeight.w700))],
        ),
      );
    }
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF6B7280),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.nunito(color: Colors.grey),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _purple, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Widget _buildStepper() {
    return Row(
      children: [
        _stepperButton(Icons.remove, _persons > 1 ? () => setState(() => _persons--) : null),
        const SizedBox(width: 16),
        Text(
          '$_persons',
          style: GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 16),
        _stepperButton(
          Icons.add,
          _persons < widget.table.capacity ? () => setState(() => _persons++) : null,
        ),
        const SizedBox(width: 12),
        Text(
          '/ ${widget.table.capacity} max',
          style: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[500]),
        ),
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
          color: onTap != null ? _purple : Colors.grey[300],
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}
