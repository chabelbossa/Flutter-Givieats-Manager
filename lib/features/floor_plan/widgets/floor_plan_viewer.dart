import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../core/responsive.dart';
import '../../../data/tables.dart';
import 'chairs_painter.dart';
import 'table_timer_widget.dart';
import 'table_action_popup.dart';
import 'plan_date_picker.dart';
import 'plan_time_picker.dart';
import 'manual_reservation_popup.dart';

const List<String> _monthAbbrFr = [
  'Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun',
  'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc',
];

const List<String> _dayAbbrFr = [
  'Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim',
];

String _formatDateLabel(DateTime date) {
  final dayName = _dayAbbrFr[(date.weekday - 1) % 7];
  final day = date.day.toString().padLeft(2, '0');
  final month = _monthAbbrFr[date.month - 1];
  return '$dayName. $day $month.';
}

String _stepTime(String current, int direction) {
  final parts = current.split(':');
  if (parts.length != 2) return '12:00';
  int h = int.tryParse(parts[0]) ?? 12;
  int m = int.tryParse(parts[1]) ?? 0;
  int totalMin = h * 60 + m + (direction * 30);
  const minTime = 7 * 60;
  const maxTime = 23 * 60 + 30;
  if (totalMin < minTime) totalMin = minTime;
  if (totalMin > maxTime) totalMin = maxTime;
  final newH = totalMin ~/ 60;
  final newM = totalMin % 60;
  return '${newH.toString().padLeft(2, '0')}:${newM.toString().padLeft(2, '0')}';
}

class FloorPlanViewer extends StatefulWidget {
  final List<FloorRoom> rooms;
  final int selectedRoomIndex;
  final Function(int) onRoomChanged;
  final DateTime selectedDate;
  final String selectedTime;
  final Function(DateTime) onDateChanged;
  final Function(String) onTimeChanged;
  final Map<String, int> tableColors;
  final Map<String, int> pinColors;
  final bool assignMode;
  final Map<String, dynamic>? assignOrder;
  final VoidCallback? onBack;
  final Function(FloorTable, String action)? onTableAction;
  final Function(FloorTable, Map<String, dynamic>)? onManualReserve;
  final VoidCallback? onNavigateToReservations;

  const FloorPlanViewer({
    super.key,
    required this.rooms,
    required this.selectedRoomIndex,
    required this.onRoomChanged,
    required this.selectedDate,
    required this.selectedTime,
    required this.onDateChanged,
    required this.onTimeChanged,
    required this.tableColors,
    required this.pinColors,
    this.assignMode = false,
    this.assignOrder,
    this.onBack,
    this.onTableAction,
    this.onManualReserve,
    this.onNavigateToReservations,
  });

  @override
  State<FloorPlanViewer> createState() => _FloorPlanViewerState();
}

class _FloorPlanViewerState extends State<FloorPlanViewer> {
  final TransformationController _transformController = TransformationController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final ScrollController _roomTabsScroll = ScrollController();

  bool _showDatePicker = false;
  bool _showTimePicker = false;
  // ignore: unused_field
  FloorTable? _selectedTable;
  // ignore: unused_field
  FloorTable? _manualReserveTable;
  bool _searchFocused = false;
  String? _blinkingTableId;
  Timer? _blinkTimer;

  FloorRoom get _activeRoom {
    if (widget.rooms.isEmpty) {
      return FloorRoom(id: 'empty', name: 'Vide');
    }
    final idx = widget.selectedRoomIndex.clamp(0, widget.rooms.length - 1);
    return widget.rooms[idx];
  }

  double get _currentZoom {
    final scale = _transformController.value.getMaxScaleOnAxis();
    return scale;
  }

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() {
      setState(() => _searchFocused = _searchFocus.hasFocus);
    });
    _transformController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _transformController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    _roomTabsScroll.dispose();
    _blinkTimer?.cancel();
    super.dispose();
  }

  void _zoomIn() {
    final currentScale = _currentZoom;
    final newScale = (currentScale + 0.2).clamp(0.4, 3.0);
    final scaleFactor = newScale / currentScale;
    final matrix = _transformController.value.clone();
    matrix.scale(scaleFactor, scaleFactor);
    _transformController.value = matrix;
  }

  void _zoomOut() {
    final currentScale = _currentZoom;
    final newScale = (currentScale - 0.2).clamp(0.4, 3.0);
    final scaleFactor = newScale / currentScale;
    final matrix = _transformController.value.clone();
    matrix.scale(scaleFactor, scaleFactor);
    _transformController.value = matrix;
  }

  void _zoomReset() {
    _transformController.value = Matrix4.identity();
  }

  List<Map<String, dynamic>> get _searchResults {
    final query = _searchController.text.trim().toLowerCase();
    if (query.length < 2) return [];
    final results = <Map<String, dynamic>>[];

    for (int ri = 0; ri < widget.rooms.length; ri++) {
      final room = widget.rooms[ri];
      for (final t in room.tables) {
        if (t.assignedClient == null && t.manualReservation == null) continue;
        final client = t.assignedClient?.toLowerCase() ?? '';
        final manualClient = t.manualReservation?['client']?.toString().toLowerCase() ?? '';
        final tName = t.name.toLowerCase();
        final tNum = t.number.toString();
        if (client.contains(query) || manualClient.contains(query) || tName.contains(query) || tNum.contains(query)) {
          results.add({
            'table': t,
            'room': room,
            'roomIndex': ri,
            'matchType': 'client',
          });
        }
      }
    }
    return results.take(10).toList();
  }

  void _onSearchResultTap(Map<String, dynamic> result) {
    _searchController.clear();
    _searchFocus.unfocus();
    final roomIndex = result['roomIndex'] as int;
    widget.onRoomChanged(roomIndex);
    final table = result['table'] as FloorTable?;
    if (table != null) {
      _blinkTimer?.cancel();
      setState(() => _blinkingTableId = table.id);
      _blinkTimer = Timer(const Duration(seconds: 7), () {
        if (mounted) setState(() => _blinkingTableId = null);
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _openTableAction(table);
      });
    }
  }

  void _openTableAction(FloorTable table) {
    setState(() => _selectedTable = table);
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: TableActionPopup(
            table: table,
            onClose: () {
              Navigator.pop(context);
              setState(() => _selectedTable = null);
            },
            onAction: (action, tableOrData) {
              Navigator.pop(context);
              setState(() => _selectedTable = null);
              if (action == 'reserve_manual') {
                final t = tableOrData is FloorTable ? tableOrData : table;
                _openManualReservation(t);
                return;
              }
              if (action == 'open_order_modal' && tableOrData is Map) {
                return;
              }
              widget.onTableAction?.call(table, action);
            },
            tableColors: widget.tableColors,
            pinColors: widget.pinColors,
          ),
        ),
      ),
    );
  }

  void _openManualReservation(FloorTable table) {
    setState(() => _manualReserveTable = table);
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 480,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: ManualReservationPopup(
            table: table,
            planDate: widget.selectedDate,
            planTime: widget.selectedTime,
            onClose: () {
              Navigator.pop(context);
              setState(() => _manualReserveTable = null);
            },
            onConfirm: (data) {
              Navigator.pop(context);
              setState(() => _manualReserveTable = null);
              widget.onManualReserve?.call(table, data);
            },
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _capacityCounts {
    final counts = <String, Map<String, dynamic>>{};
    for (final room in widget.rooms) {
      for (final t in room.tables) {
        final cap = t.capacity;
        final available = t.tableState == 'disponible' &&
            (t.pinStatus == 'libre' || t.pinStatus == 'libre_bientot');
        final key = cap <= 2 ? 'solo' : cap <= 4 ? 'double' : '${cap}pl';
        counts.putIfAbsent(key, () => {'total': 0, 'available': 0, 'cap': cap});
        counts[key]!['total'] = (counts[key]!['total'] as int) + 1;
        if (available) {
          counts[key]!['available'] = (counts[key]!['available'] as int) + 1;
        }
      }
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => (a.value['cap'] as int).compareTo(b.value['cap'] as int));
    return sorted.map((e) => {'key': e.key, ...e.value}).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.rooms.isEmpty) {
      return Center(
        child: Text(
          'Aucune salle configurée',
          style: GoogleFonts.nunito(fontSize: 16, color: Colors.grey[600]),
        ),
      );
    }

    final isTablet = Responsive.isTablet(context);

    return Stack(
      children: [
        Column(
          children: [
            _buildRoomTabs(isTablet),
            _buildDateTimeBar(isTablet),
            if (widget.assignMode && widget.assignOrder != null) _buildAssignBanner(),
            if (!widget.assignMode && !isTablet) _buildSearchBar(isTablet),
            _buildLegendAndCapacity(isTablet),
            _buildCanvas(isTablet),
          ],
        ),
        if (_showDatePicker) _buildDatePickerOverlay(),
        if (_showTimePicker) _buildTimePickerOverlay(),
        if (isTablet && _searchFocused && _searchController.text.trim().length >= 2)
          Positioned(
            top: (isTablet ? 38 : 34) + 40,
            right: 8,
            child: _buildSearchResults(),
          ),
      ],
    );
  }

  Widget _buildRoomTabs(bool isTablet) {
    return Container(
      height: isTablet ? 38 : 34,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _roomTabsScroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: List.generate(widget.rooms.length, (i) {
                  final room = widget.rooms[i];
                  final isActive = i == widget.selectedRoomIndex;
                  return GestureDetector(
                    onTap: () => widget.onRoomChanged(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isActive ? AppColors.primary : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        room.name,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                          color: isActive ? AppColors.primary : Colors.grey[600],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          if (widget.onNavigateToReservations != null && isTablet)
            GestureDetector(
              onTap: widget.onNavigateToReservations,
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.list, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      'Vue liste réservations',
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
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

  Widget _buildDateTimeBar(bool isTablet) {
    final dateLabel = _formatDateLabel(widget.selectedDate);
    final hPadding = isTablet ? 8.0 : 4.0;
    final iconSize = isTablet ? 14.0 : 12.0;
    final fontSize = isTablet ? 12.0 : 10.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Wrap(
        spacing: isTablet ? 8 : 4,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _navArrow(Icons.chevron_left, () {
                widget.onDateChanged(
                  widget.selectedDate.subtract(const Duration(days: 1)),
                );
              }),
              GestureDetector(
                onTap: () => setState(() => _showDatePicker = true),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 10 : 8, vertical: isTablet ? 6 : 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today, size: iconSize, color: Colors.grey[700]),
                      SizedBox(width: isTablet ? 6 : 3),
                      Text(
                        dateLabel,
                        style: GoogleFonts.nunito(fontSize: fontSize, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(width: isTablet ? 4 : 2),
                      Icon(Icons.keyboard_arrow_down, size: iconSize, color: Colors.grey[600]),
                    ],
                  ),
                ),
              ),
              _navArrow(Icons.chevron_right, () {
                widget.onDateChanged(
                  widget.selectedDate.add(const Duration(days: 1)),
                );
              }),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _navArrow(Icons.chevron_left, () {
                widget.onTimeChanged(_stepTime(widget.selectedTime, -1));
              }),
              GestureDetector(
                onTap: () => setState(() => _showTimePicker = true),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 10 : 8, vertical: isTablet ? 6 : 4),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.access_time, size: iconSize, color: Colors.grey[700]),
                      SizedBox(width: isTablet ? 6 : 3),
                      Text(
                        widget.selectedTime,
                        style: GoogleFonts.nunito(fontSize: fontSize, fontWeight: FontWeight.w600),
                      ),
                      SizedBox(width: isTablet ? 4 : 2),
                      Icon(Icons.keyboard_arrow_down, size: iconSize, color: Colors.grey[600]),
                    ],
                  ),
                ),
              ),
              _navArrow(Icons.chevron_right, () {
                widget.onTimeChanged(_stepTime(widget.selectedTime, 1));
              }),
            ],
          ),
          if (isTablet && !widget.assignMode)
            Expanded(
              child: Container(
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 8),
                    Icon(Icons.search, size: 14, color: Colors.grey[500]),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocus,
                        onChanged: (_) => setState(() {}),
                        style: GoogleFonts.nunito(fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'Rechercher...',
                          hintStyle: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[400]),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        ),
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

  Widget _navArrow(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Icon(icon, size: 18, color: Colors.grey[700]),
      ),
    );
  }

  Widget _buildAssignBanner() {
    final order = widget.assignOrder!;
    final client = order['client'] ?? '?';
    final convives = order['nombrePersonnes'] ?? '?';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: AppColors.accent.withValues(alpha: 0.15),
      child: Row(
        children: [
          Expanded(
            child: RichText(
              text: TextSpan(
                style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[800]),
                children: [
                  const TextSpan(text: 'Assigner une table pour : '),
                  TextSpan(
                    text: '$client',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' ($convives convives)'),
                ],
              ),
            ),
          ),
          if (widget.onBack != null)
            GestureDetector(
              onTap: widget.onBack,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Text(
                  AppTranslations.get('cancel'),
                  style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isTablet) {
    final results = _searchResults;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isTablet ? 12 : 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const SizedBox(width: 10),
                Icon(Icons.search, size: 16, color: Colors.grey[500]),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.nunito(fontSize: 12),
                    decoration: InputDecoration(
                      hintText: 'Rechercher par nom, prénom ou n° commande...',
                      hintStyle: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[400]),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_searchFocused && _searchController.text.trim().length >= 2)
            Container(
              constraints: const BoxConstraints(maxHeight: 220),
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Aucun résultat',
                        style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[500]),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length,
                      itemBuilder: (_, idx) {
                        final r = results[idx];
                        final table = r['table'] as FloorTable;
                        final room = r['room'] as FloorRoom;
                        final name = table.assignedClient ?? (table.manualReservation?['client'] as String?) ?? table.name;
                        final reservationTime = table.nextReservationTime ?? (table.manualReservation?['time'] as String?);
                        return InkWell(
                          onTap: () => _onSearchResultTap(r),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF1A1A2E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.location_on, size: 11, color: Colors.grey[500]),
                                    const SizedBox(width: 3),
                                    Text(
                                      reservationTime != null
                                          ? 'Table ${table.number} · ${room.name} · $reservationTime'
                                          : 'Table ${table.number} · ${room.name}',
                                      style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }

  Widget _buildLegendAndCapacity(bool isTablet) {
    final counts = _capacityCounts;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ...pinStatuses.entries.map((entry) {
                    final color = Color(widget.pinColors[entry.key] ??
                        entry.value['color'] as int? ?? 0xFF9E9E9E);
                    final label = entry.value['label'] as String? ?? entry.key;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            label,
                            style: GoogleFonts.nunito(fontSize: 10, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (counts.isNotEmpty) ...[
                    Container(
                      width: 1,
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      color: Colors.grey.shade300,
                    ),
                    ...counts.map((c) {
                      return Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.nunito(fontSize: 10, color: Colors.grey[700]),
                            children: [
                              TextSpan(text: '${c['key']}: '),
                              TextSpan(
                                text: '${c['available']}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: '/${c['total']}'),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCanvas(bool isTablet) {
    final room = _activeRoom;
    final bgColor = Color(room.bgColor);
    final zoomPercent = (_currentZoom * 100).round();
    final canvasWidth = isTablet ? 800.0 : 600.0;
    final canvasHeight = isTablet ? 600.0 : 450.0;

    return Expanded(
      child: Stack(
        children: [
          Container(
            color: bgColor,
            width: double.infinity,
            height: double.infinity,
            child: InteractiveViewer(
              transformationController: _transformController,
              minScale: 0.3,
              maxScale: 4.0,
              boundaryMargin: const EdgeInsets.all(300),
              panEnabled: true,
              scaleEnabled: true,
              constrained: false,
              child: SizedBox(
                width: canvasWidth,
                height: canvasHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ...room.decorations.map((d) => _buildDecoration(d)),
                    ...room.tables.map((t) => _buildTable(t, room, isTablet)),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          top: isTablet ? 8 : 6,
          right: isTablet ? 8 : 6,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _zoomButton(Icons.add, _zoomIn, isTablet),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: isTablet ? 6 : 4, vertical: isTablet ? 2 : 1),
                  child: Text(
                    '$zoomPercent%',
                    style: GoogleFonts.nunito(
                      fontSize: isTablet ? 10 : 9,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                _zoomButton(Icons.remove, _zoomOut, isTablet),
                const Divider(height: 1),
                _zoomButton(Icons.fullscreen, _zoomReset, isTablet),
              ],
            ),
          ),
        ),
        ],
      ),
    );
  }

  Widget _zoomButton(IconData icon, VoidCallback onTap, bool isTablet) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: EdgeInsets.all(isTablet ? 6 : 4),
        child: Icon(icon, size: isTablet ? 18 : 16, color: Colors.grey[700]),
      ),
    );
  }

  Widget _buildDecoration(FloorDecoration d) {
    final emoji = decorationTypes
        .firstWhere(
          (dt) => dt['key'] == d.type,
          orElse: () => {'emoji': '', 'label': d.label},
        )['emoji'] ?? '';

    return Positioned(
      left: d.x,
      top: d.y,
      child: Transform.rotate(
        angle: d.rotation * math.pi / 180,
        child: Opacity(
          opacity: 0.7,
          child: Container(
            width: d.width,
            height: d.height,
            decoration: BoxDecoration(
              color: Color(d.color),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: Text(
              emoji.isNotEmpty ? '$emoji ${d.label}' : d.label,
              style: GoogleFonts.nunito(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTable(FloorTable t, FloorRoom room, bool isTablet) {
    final stateColorVal = widget.tableColors[t.tableState] ??
        (tableStates[t.tableState]?['color'] as int?) ?? 0xFF999999;
    final stateColor = Color(stateColorVal);
    final pinColorVal = widget.pinColors[t.pinStatus] ??
        (pinStatuses[t.pinStatus]?['color'] as int?) ?? 0xFF999999;
    final pinColor = Color(pinColorVal);
    final w = t.width;
    final h = t.height;
    final isCircle = t.shape == 'circle';
    final isLosange = t.shape == 'losange';
    final isBlocked = t.tableState == 'bloquee';
    final isBlinking = _blinkingTableId == t.id;
    final totalRotation = t.rotation + (isLosange ? 45 : 0);

    final hasClient = t.assignedClient != null &&
        (t.pinStatus == 'occupee' ||
            t.pinStatus == 'libre_bientot' ||
            t.pinStatus == 'reservee');

    const chairPadding = 20.0;

    return Positioned(
      left: t.x - chairPadding,
      top: t.y - chairPadding,
      child: GestureDetector(
        onTap: () => _openTableAction(t),
        child: Transform.rotate(
          angle: totalRotation * math.pi / 180,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: w + chairPadding * 2,
            height: h + chairPadding * 2,
            decoration: isBlinking
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(isCircle ? 100 : 12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.5),
                        blurRadius: 15,
                        spreadRadius: 3,
                      ),
                    ],
                  )
                : null,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(w + chairPadding * 2, h + chairPadding * 2),
                  painter: _OffsetChairsPainter(
                    table: t,
                    offset: chairPadding,
                  ),
                ),
                Positioned(
                  left: chairPadding,
                  top: chairPadding,
                  child: Opacity(
                    opacity: isBlocked ? 0.5 : 1.0,
                    child: Container(
                      width: w,
                      height: h,
                      decoration: BoxDecoration(
                        color: stateColor,
                        borderRadius: isCircle
                            ? BorderRadius.circular(w / 2)
                            : BorderRadius.circular(8),
                        border: Border.all(color: stateColor, width: 3),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: -6,
                            right: -6,
                            child: Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: pinColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  t.name.isNotEmpty ? t.name : 'T${t.number}',
                                  style: GoogleFonts.nunito(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: isTablet ? 11 : 10,
                                    height: 1.1,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (hasClient) ...[
                                  Text(
                                    t.assignedClient!,
                                    style: GoogleFonts.nunito(
                                      color: Colors.white.withValues(alpha: 0.95),
                                      fontSize: isTablet ? 9 : 8,
                                      fontWeight: FontWeight.w600,
                                      height: 1.1,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    '${t.convives ?? '?'}/${t.capacity}',
                                    style: GoogleFonts.nunito(
                                      color: const Color(0xFFFFE082),
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (t.groupOrders == true)
                                    Text(
                                      'Groupe',
                                      style: GoogleFonts.nunito(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        fontSize: 8,
                                        fontStyle: FontStyle.italic,
                                      ),
                                    ),
                                ] else
                                  Text(
                                    '${t.capacity} pl.',
                                    style: GoogleFonts.nunito(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (t.serviceStartedAt != null)
                  Positioned(
                    bottom: 0,
                    left: chairPadding,
                    right: chairPadding,
                    child: Transform.rotate(
                      angle: -(totalRotation * math.pi / 180),
                      child: Center(
                        child: TableTimerWidget(
                          startedAt: t.serviceStartedAt!,
                          durationMin: t.serviceDurationMin ?? 45,
                          extraMin: t.serviceExtraMin ?? 0,
                        ),
                      ),
                    ),
                  ),
                if (t.nextClient != null && t.nextReservationTime != null)
                  Positioned(
                    top: -8,
                    left: chairPadding - 4,
                    child: Transform.rotate(
                      angle: -(totalRotation * math.pi / 180),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2196F3),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule, size: 9, color: Colors.white),
                            const SizedBox(width: 2),
                            Text(
                              '${t.nextReservationTime} ${t.nextClient}',
                              style: GoogleFonts.nunito(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    final results = _searchResults;
    return Container(
      width: 320,
      constraints: const BoxConstraints(maxHeight: 220),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: results.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Aucun résultat',
                style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey[500]),
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              itemCount: results.length,
              itemBuilder: (_, idx) {
                final r = results[idx];
                final table = r['table'] as FloorTable;
                final room = r['room'] as FloorRoom;
                final name = table.assignedClient ?? (table.manualReservation?['client'] as String?) ?? table.name;
                final reservationTime = table.nextReservationTime ?? (table.manualReservation?['time'] as String?);
                return InkWell(
                  onTap: () => _onSearchResultTap(r),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: GoogleFonts.nunito(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1A1A2E),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(Icons.location_on, size: 11, color: Colors.grey[500]),
                            const SizedBox(width: 3),
                            Text(
                              reservationTime != null
                                  ? 'Table ${table.number} · ${room.name} · $reservationTime'
                                  : 'Table ${table.number} · ${room.name}',
                              style: GoogleFonts.nunito(fontSize: 11, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildDatePickerOverlay() {
    return Positioned.fill(
      child: PlanDatePicker(
        value: widget.selectedDate,
        onChange: (date) {
          widget.onDateChanged(date);
          setState(() => _showDatePicker = false);
        },
        onClose: () => setState(() => _showDatePicker = false),
      ),
    );
  }

  Widget _buildTimePickerOverlay() {
    return Positioned.fill(
      child: PlanTimePicker(
        value: widget.selectedTime,
        onChange: (time) {
          widget.onTimeChanged(time);
          setState(() => _showTimePicker = false);
        },
        onClose: () => setState(() => _showTimePicker = false),
      ),
    );
  }
}

class _OffsetChairsPainter extends CustomPainter {
  final FloorTable table;
  final double offset;

  _OffsetChairsPainter({required this.table, required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(offset, offset);
    final innerSize = Size(size.width - offset * 2, size.height - offset * 2);
    ChairsPainter(table: table).paint(canvas, innerSize);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OffsetChairsPainter oldDelegate) =>
      table.capacity != oldDelegate.table.capacity ||
      table.shape != oldDelegate.table.shape ||
      table.width != oldDelegate.table.width ||
      table.height != oldDelegate.table.height;
}
