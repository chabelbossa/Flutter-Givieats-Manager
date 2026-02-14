import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const List<String> _monthsFr = [
  'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
  'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
];

const List<String> _daysFr = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

class PlanDatePicker extends StatefulWidget {
  final DateTime value;
  final Function(DateTime) onChange;
  final VoidCallback onClose;

  const PlanDatePicker({
    super.key,
    required this.value,
    required this.onChange,
    required this.onClose,
  });

  @override
  State<PlanDatePicker> createState() => _PlanDatePickerState();
}

class _PlanDatePickerState extends State<PlanDatePicker> {
  static const _purple = Color(0xFF700CBF);

  late int _viewMonth;
  late int _viewYear;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = DateTime(widget.value.year, widget.value.month, widget.value.day);
    _viewMonth = _selected.month;
    _viewYear = _selected.year;
  }

  void _prevMonth() {
    setState(() {
      if (_viewMonth == 1) {
        _viewMonth = 12;
        _viewYear--;
      } else {
        _viewMonth--;
      }
    });
  }

  void _nextMonth() {
    setState(() {
      if (_viewMonth == 12) {
        _viewMonth = 1;
        _viewYear++;
      } else {
        _viewMonth++;
      }
    });
  }

  void _selectDay(int day) {
    final date = DateTime(_viewYear, _viewMonth, day);
    setState(() => _selected = date);
    widget.onChange(date);
    widget.onClose();
  }

  void _goToday() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    setState(() {
      _selected = today;
      _viewMonth = today.month;
      _viewYear = today.year;
    });
    widget.onChange(today);
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    final daysInMonth = DateTime(_viewYear, _viewMonth + 1, 0).day;
    final firstDayOfWeek = (DateTime(_viewYear, _viewMonth, 1).weekday - 1) % 7;

    final cells = <int?>[];
    for (int i = 0; i < firstDayOfWeek; i++) {
      cells.add(null);
    }
    for (int d = 1; d <= daysInMonth; d++) {
      cells.add(d);
    }

    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black26,
        child: Center(
          child: GestureDetector(
            onTap: () {},
            child: Container(
              width: 320,
              padding: const EdgeInsets.all(16),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        onPressed: _prevMonth,
                        icon: const Icon(Icons.chevron_left, size: 24),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      Text(
                        '${_monthsFr[_viewMonth - 1]} $_viewYear',
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1A1A2E),
                        ),
                      ),
                      IconButton(
                        onPressed: _nextMonth,
                        icon: const Icon(Icons.chevron_right, size: 24),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: _daysFr.map((d) {
                      return Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[500],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 4,
                      crossAxisSpacing: 4,
                    ),
                    itemCount: cells.length,
                    itemBuilder: (context, index) {
                      final day = cells[index];
                      if (day == null) return const SizedBox.shrink();

                      final date = DateTime(_viewYear, _viewMonth, day);
                      final isSelected = date == _selected;
                      final isToday = date == todayDate;

                      return GestureDetector(
                        onTap: () => _selectDay(day),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected ? _purple : Colors.transparent,
                            shape: BoxShape.circle,
                            border: isToday && !isSelected
                                ? Border.all(color: _purple, width: 2)
                                : null,
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : isToday
                                        ? _purple
                                        : const Color(0xFF1A1A2E),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: _goToday,
                      style: TextButton.styleFrom(
                        foregroundColor: _purple,
                        textStyle: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      child: const Text("Aujourd'hui"),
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
