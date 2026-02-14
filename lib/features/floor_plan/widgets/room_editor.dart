import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../data/tables.dart';
import 'chairs_painter.dart';
import 'add_table_popup.dart';
import 'add_deco_popup.dart';
import 'qr_code_generator.dart';
import '../../../widgets/app_feedback.dart';

class RoomEditor extends StatefulWidget {
  final FloorRoom room;
  final List<FloorRoom> allRooms;
  final Function(FloorRoom) onUpdateRoom;
  final VoidCallback onBack;
  final Function(String roomId) onNavigateRoom;
  final Map<String, int> tableColors;
  final Map<String, int> pinColors;
  final Function(FloorRoom room, FloorTable table)? onCreateTable;
  final Function(String tableId)? onDeleteTable;
  final Function(FloorTable table)? onUpdateTableApi;
  final Function(FloorRoom room, FloorDecoration deco)? onCreateDecoration;
  final Function(FloorDecoration deco)? onUpdateDecorationApi;
  final Function(String decoId)? onDeleteDecoration;

  const RoomEditor({
    super.key,
    required this.room,
    required this.allRooms,
    required this.onUpdateRoom,
    required this.onBack,
    required this.onNavigateRoom,
    required this.tableColors,
    required this.pinColors,
    this.onCreateTable,
    this.onDeleteTable,
    this.onUpdateTableApi,
    this.onCreateDecoration,
    this.onUpdateDecorationApi,
    this.onDeleteDecoration,
  });

  @override
  State<RoomEditor> createState() => _RoomEditorState();
}

class _RoomEditorState extends State<RoomEditor> {
  String? _selectedId;
  String? _selectedType;
  bool _showAddTable = false;
  bool _showAddDeco = false;
  FloorTable? _showEditTable;
  FloorDecoration? _showEditDeco;
  FloorTable? _showQR;
  double _zoom = 1.0;

  FloorRoom get room => widget.room;

  int get _currentIndex => widget.allRooms.indexWhere((r) => r.id == room.id);
  bool get _canGoPrev => _currentIndex > 0;
  bool get _canGoNext => _currentIndex < widget.allRooms.length - 1;

  List<int> get _allTableNumbers =>
      widget.allRooms.expand((r) => r.tables.map((t) => t.number)).toList();

  FloorTable? get _selectedTable {
    if (_selectedType != 'table' || _selectedId == null) return null;
    try {
      return room.tables.firstWhere((t) => t.id == _selectedId);
    } catch (_) {
      return null;
    }
  }

  FloorDecoration? get _selectedDeco {
    if (_selectedType != 'deco' || _selectedId == null) return null;
    try {
      return room.decorations.firstWhere((d) => d.id == _selectedId);
    } catch (_) {
      return null;
    }
  }

  List<Map<String, dynamic>> _getTableCounts() {
    final counts = <String, int>{};
    for (final t in room.tables) {
      final cap = t.capacity;
      if (cap <= 2) {
        counts['solo'] = (counts['solo'] ?? 0) + 1;
      } else if (cap <= 4) {
        counts['double'] = (counts['double'] ?? 0) + 1;
      } else {
        final key = '$cap places';
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }
    final base = [
      {'key': 'solo', 'label': 'solo', 'count': counts['solo'] ?? 0},
      {'key': 'double', 'label': 'double', 'count': counts['double'] ?? 0},
    ];
    final extras = counts.entries
        .where((e) => e.key != 'solo' && e.key != 'double')
        .toList()
      ..sort((a, b) {
        final aNum = int.tryParse(a.key.split(' ').first) ?? 0;
        final bNum = int.tryParse(b.key.split(' ').first) ?? 0;
        return aNum.compareTo(bNum);
      });
    for (final e in extras) {
      base.add({'key': e.key, 'label': e.key, 'count': e.value});
    }
    return base;
  }

  int _getNextAvailableNumber() {
    int num = 1;
    while (_allTableNumbers.contains(num)) {
      num++;
    }
    return num;
  }

  void _handleTableAction(String action, FloorTable table) {
    if (action == 'delete') {
      if (table.tableState != 'disponible' || table.pinStatus != 'libre') {
        AppFeedback.error(context, "Impossible de supprimer une table qui n'est pas disponible et libre.");
        return;
      }
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppTranslations.get('confirm')),
          content: Text('Supprimer "${table.name}" ?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppTranslations.get('cancel'))),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                final newTables = room.tables.where((t) => t.id != table.id).toList();
                widget.onUpdateRoom(FloorRoom(
                  id: room.id,
                  name: room.name,
                  bgColor: room.bgColor,
                  bgImage: room.bgImage,
                  tables: newTables,
                  decorations: room.decorations,
                ));
                widget.onDeleteTable?.call(table.id);
                setState(() {
                  _selectedId = null;
                  _selectedType = null;
                });
              },
              child: Text(AppTranslations.get('delete'), style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    } else if (action == 'rotate') {
      final newRotation = ((table.rotation) + 45) % 360;
      final newTables = room.tables.map((t) {
        if (t.id == table.id) {
          t.rotation = newRotation;
        }
        return t;
      }).toList();
      widget.onUpdateRoom(FloorRoom(
        id: room.id,
        name: room.name,
        bgColor: room.bgColor,
        bgImage: room.bgImage,
        tables: newTables,
        decorations: room.decorations,
      ));
      widget.onUpdateTableApi?.call(table);
    } else if (action == 'qr') {
      setState(() => _showQR = table);
    } else if (action == 'edit') {
      setState(() => _showEditTable = table);
    } else if (action == 'toggle_block') {
      final newState = table.tableState == 'bloquee' ? 'disponible' : 'bloquee';
      final newPin = newState == 'bloquee' ? 'bloquee' : 'libre';
      final newTables = room.tables.map((t) {
        if (t.id == table.id) {
          t.tableState = newState;
          t.pinStatus = newPin;
        }
        return t;
      }).toList();
      widget.onUpdateRoom(FloorRoom(
        id: room.id,
        name: room.name,
        bgColor: room.bgColor,
        bgImage: room.bgImage,
        tables: newTables,
        decorations: room.decorations,
      ));
      widget.onUpdateTableApi?.call(table);
    } else if (action == 'duplicate') {
      final nextNum = _getNextAvailableNumber();
      final dup = table.copyWith(
        id: 't-${DateTime.now().millisecondsSinceEpoch}',
        name: 'Table $nextNum',
        number: nextNum,
        x: table.x + 30,
        y: table.y + 30,
        tableState: 'disponible',
        pinStatus: 'libre',
      );
      final newTables = [...room.tables, dup];
      widget.onUpdateRoom(FloorRoom(
        id: room.id,
        name: room.name,
        bgColor: room.bgColor,
        bgImage: room.bgImage,
        tables: newTables,
        decorations: room.decorations,
      ));
      widget.onCreateTable?.call(room, dup);
    }
  }

  void _handleDecoAction(String action, FloorDecoration deco) {
    if (action == 'delete') {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(AppTranslations.get('confirm')),
          content: Text('Supprimer "${deco.label}" ?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppTranslations.get('cancel'))),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                final newDecos = room.decorations.where((d) => d.id != deco.id).toList();
                widget.onUpdateRoom(FloorRoom(
                  id: room.id,
                  name: room.name,
                  bgColor: room.bgColor,
                  bgImage: room.bgImage,
                  tables: room.tables,
                  decorations: newDecos,
                ));
                widget.onDeleteDecoration?.call(deco.id);
                setState(() {
                  _selectedId = null;
                  _selectedType = null;
                });
              },
              child: Text(AppTranslations.get('delete'), style: const TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    } else if (action == 'rotate') {
      final newRotation = ((deco.rotation) + 45) % 360;
      final newDecos = room.decorations.map((d) {
        if (d.id == deco.id) {
          d.rotation = newRotation;
        }
        return d;
      }).toList();
      widget.onUpdateRoom(FloorRoom(
        id: room.id,
        name: room.name,
        bgColor: room.bgColor,
        bgImage: room.bgImage,
        tables: room.tables,
        decorations: newDecos,
      ));
      widget.onUpdateDecorationApi?.call(deco);
    }
  }

  void _handleAddTable(FloorTable newTable) {
    final newTables = [...room.tables, newTable];
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: newTables,
      decorations: room.decorations,
    ));
    widget.onCreateTable?.call(room, newTable);
  }

  void _handleEditTable(FloorTable updatedTable) {
    final newTables = room.tables.map((t) => t.id == updatedTable.id ? updatedTable : t).toList();
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: newTables,
      decorations: room.decorations,
    ));
    setState(() => _selectedId = updatedTable.id);
    widget.onUpdateTableApi?.call(updatedTable);
  }

  void _handleLiveUpdateTable(FloorTable updatedTable) {
    final newTables = room.tables.map((t) => t.id == updatedTable.id ? updatedTable : t).toList();
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: newTables,
      decorations: room.decorations,
    ));
    setState(() => _selectedId = updatedTable.id);
  }

  void _handleAddDeco(FloorDecoration newDeco) {
    final newDecos = [...room.decorations, newDeco];
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: room.tables,
      decorations: newDecos,
    ));
    widget.onCreateDecoration?.call(room, newDeco);
  }

  void _handleEditDeco(FloorDecoration updatedDeco) {
    final newDecos = room.decorations.map((d) => d.id == updatedDeco.id ? updatedDeco : d).toList();
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: room.tables,
      decorations: newDecos,
    ));
    setState(() => _selectedId = updatedDeco.id);
    widget.onUpdateDecorationApi?.call(updatedDeco);
  }

  void _onDragUpdateTable(FloorTable table, DragUpdateDetails details) {
    final dx = details.delta.dx / _zoom;
    final dy = details.delta.dy / _zoom;
    final newX = math.max(0.0, table.x + dx);
    final newY = math.max(0.0, table.y + dy);
    table.x = newX;
    table.y = newY;
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: room.tables,
      decorations: room.decorations,
    ));
  }

  void _onDragUpdateDeco(FloorDecoration deco, DragUpdateDetails details) {
    final dx = details.delta.dx / _zoom;
    final dy = details.delta.dy / _zoom;
    final newX = math.max(0.0, deco.x + dx);
    final newY = math.max(0.0, deco.y + dy);
    deco.x = newX;
    deco.y = newY;
    widget.onUpdateRoom(FloorRoom(
      id: room.id,
      name: room.name,
      bgColor: room.bgColor,
      bgImage: room.bgImage,
      tables: room.tables,
      decorations: room.decorations,
    ));
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF700CBF);

    return Stack(
      children: [
        Column(
          children: [
            _buildHeader(purple),
            _buildToolbar(purple),
            if (_selectedTable != null) _buildTableSelectionBar(purple),
            if (_selectedDeco != null) _buildDecoSelectionBar(purple),
            Expanded(child: _buildCanvas()),
          ],
        ),
        if (_showAddTable) _buildPopupOverlay(
          AddTablePopup(
            onClose: () => setState(() => _showAddTable = false),
            onAdd: (t) {
              _handleAddTable(t);
              setState(() => _showAddTable = false);
            },
            allTableNumbers: _allTableNumbers,
          ),
        ),
        if (_showEditTable != null) _buildPopupOverlay(
          AddTablePopup(
            existingTable: _showEditTable,
            onClose: () => setState(() => _showEditTable = null),
            onAdd: (t) {
              _handleEditTable(t);
              setState(() => _showEditTable = null);
            },
            onLiveUpdate: _handleLiveUpdateTable,
            allTableNumbers: _allTableNumbers,
            onOpenQR: (t) {
              setState(() {
                _showEditTable = null;
                _showQR = t;
              });
            },
          ),
        ),
        if (_showAddDeco) _buildPopupOverlay(
          AddDecoPopup(
            onClose: () => setState(() => _showAddDeco = false),
            onAdd: (d) {
              _handleAddDeco(d);
              setState(() => _showAddDeco = false);
            },
          ),
        ),
        if (_showEditDeco != null) _buildPopupOverlay(
          AddDecoPopup(
            existingDeco: _showEditDeco,
            onClose: () => setState(() => _showEditDeco = null),
            onAdd: (d) {
              _handleEditDeco(d);
              setState(() => _showEditDeco = null);
            },
          ),
        ),
        if (_showQR != null) _buildPopupOverlay(
          QRCodeGeneratorPopup(
            table: _showQR!,
            onClose: () => setState(() => _showQR = null),
          ),
        ),
      ],
    );
  }

  Widget _buildPopupOverlay(Widget popup) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () {},
        child: Container(
          color: Colors.black54,
          alignment: Alignment.bottomCenter,
          child: Material(
            color: Colors.transparent,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              child: popup,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color purple) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _canGoPrev
                      ? () => widget.onNavigateRoom(widget.allRooms[_currentIndex - 1].id)
                      : null,
                  icon: Icon(Icons.chevron_left, size: 22,
                      color: _canGoPrev ? Colors.black87 : Colors.grey.shade300),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
                const SizedBox(width: 4),
                Text(
                  room.name,
                  style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
                ),
                const SizedBox(width: 6),
                Text(
                  '${_currentIndex + 1}/${widget.allRooms.length}',
                  style: GoogleFonts.nunito(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(width: 4),
                IconButton(
                  onPressed: _canGoNext
                      ? () => widget.onNavigateRoom(widget.allRooms[_currentIndex + 1].id)
                      : null,
                  icon: Icon(Icons.chevron_right, size: 22,
                      color: _canGoNext ? Colors.black87 : Colors.grey.shade300),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: widget.onBack,
            icon: const Icon(Icons.close, size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(Color purple) {
    final tableCounts = _getTableCounts();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...tableCounts.map((tc) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${tc['label']}: ${tc['count']}',
              style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
            ),
          )),
          const SizedBox(width: 4),
          SizedBox(
            height: 32,
            child: ElevatedButton.icon(
              onPressed: () => setState(() => _showAddTable = true),
              icon: const Icon(Icons.add, size: 14),
              label: Text(AppTranslations.get('add_table'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: purple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          SizedBox(
            height: 32,
            child: OutlinedButton.icon(
              onPressed: () => setState(() => _showAddDeco = true),
              icon: const Icon(Icons.add, size: 14),
              label: Text(AppTranslations.get('add_decoration'), style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                foregroundColor: purple,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: BorderSide(color: purple),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableSelectionBar(Color purple) {
    final table = _selectedTable!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6FC),
        border: Border(bottom: BorderSide(color: purple.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          Text(
            table.name,
            style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _selBtn(Icons.rotate_right, null, () => _handleTableAction('rotate', table), tooltip: AppTranslations.get('rotation_45')),
                  _selBtn(null, AppTranslations.get('edit'), () => _handleTableAction('edit', table)),
                  _selBtn(Icons.copy, 'Dupliquer', () => _handleTableAction('duplicate', table)),
                  _selBtn(Icons.qr_code, 'QR Code', () => _handleTableAction('qr', table)),
                  _selBtn(Icons.delete_outline, null, () => _handleTableAction('delete', table), danger: true, tooltip: AppTranslations.get('delete')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDecoSelectionBar(Color purple) {
    final deco = _selectedDeco!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F6FC),
        border: Border(bottom: BorderSide(color: purple.withValues(alpha: 0.2))),
      ),
      child: Row(
        children: [
          Text(
            deco.label,
            style: GoogleFonts.nunito(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A2E)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _selBtn(Icons.rotate_right, null, () => _handleDecoAction('rotate', deco), tooltip: AppTranslations.get('rotation_45')),
                  _selBtn(null, AppTranslations.get('edit'), () {
                    setState(() {
                      _showEditDeco = deco;
                      _selectedId = deco.id;
                      _selectedType = 'deco';
                    });
                  }),
                  _selBtn(Icons.delete_outline, null, () => _handleDecoAction('delete', deco), danger: true, tooltip: AppTranslations.get('delete')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _selBtn(IconData? icon, String? label, VoidCallback onTap, {bool danger = false, String? tooltip}) {
    final color = danger ? Colors.red : const Color(0xFF700CBF);
    Widget btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) Icon(icon, size: 16, color: color),
            if (icon != null && label != null) const SizedBox(width: 4),
            if (label != null) Text(label, style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
      ),
    );
    if (tooltip != null) {
      btn = Tooltip(message: tooltip, child: btn);
    }
    return btn;
  }

  Widget _buildCanvas() {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => setState(() {
            _selectedId = null;
            _selectedType = null;
          }),
          child: ClipRect(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SingleChildScrollView(
                child: Transform.scale(
                  scale: _zoom,
                  alignment: Alignment.topLeft,
                  child: Container(
                    width: 900,
                    height: 600,
                    decoration: BoxDecoration(
                      color: Color(room.bgColor),
                      image: room.bgImage != null
                          ? DecorationImage(
                              image: NetworkImage(room.bgImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        ...room.decorations.map((d) => _buildDecoWidget(d)),
                        ...room.tables.expand((t) => [
                          _buildChairsWidget(t),
                          _buildTableWidget(t),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: _buildZoomControls(),
        ),
      ],
    );
  }

  Widget _buildZoomControls() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _zoomBtn(Icons.zoom_in, () => setState(() => _zoom = math.min(3.0, _zoom + 0.2))),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '${(_zoom * 100).round()}%',
              style: GoogleFonts.nunito(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          _zoomBtn(Icons.zoom_out, () => setState(() => _zoom = math.max(0.3, _zoom - 0.2))),
          const SizedBox(width: 4),
          _zoomBtn(null, () => setState(() => _zoom = 1.0), label: '1:1'),
        ],
      ),
    );
  }

  Widget _zoomBtn(IconData? icon, VoidCallback onTap, {String? label}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(6),
        child: icon != null
            ? Icon(icon, size: 18, color: Colors.grey.shade700)
            : Text(label!, style: GoogleFonts.nunito(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.grey.shade700)),
      ),
    );
  }

  Widget _buildDecoWidget(FloorDecoration deco) {
    final isSelected = _selectedId == deco.id && _selectedType == 'deco';
    final w = deco.width;
    final h = deco.height;
    final decoType = decorationTypes.firstWhere(
      (d) => d['key'] == deco.type,
      orElse: () => {'key': deco.type, 'label': deco.type, 'emoji': '📦'},
    );
    final borderRadius = deco.type == 'circle' ? w / 2 : 6.0;

    return Positioned(
      left: deco.x,
      top: deco.y,
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedId = deco.id;
          _selectedType = 'deco';
        }),
        onDoubleTap: () => setState(() {
          _showEditDeco = deco;
          _selectedId = deco.id;
          _selectedType = 'deco';
        }),
        onPanUpdate: (details) {
          _onDragUpdateDeco(deco, details);
          setState(() {});
        },
        onPanEnd: (_) {
          widget.onUpdateDecorationApi?.call(deco);
        },
        child: Transform.rotate(
          angle: (deco.rotation) * math.pi / 180,
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(
                    color: Color(deco.color).withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(borderRadius),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF700CBF) : Colors.black.withValues(alpha: 0.1),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        decoType['emoji'] ?? '📦',
                        style: TextStyle(fontSize: math.min(w, h) * 0.4),
                      ),
                      if (w > 50)
                        Text(
                          deco.label,
                          style: GoogleFonts.nunito(
                            fontSize: 9,
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            shadows: [const Shadow(color: Colors.black38, blurRadius: 2)],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                if (isSelected) ...[
                  Positioned(
                    top: -18,
                    left: -18,
                    child: _actionHandle(Icons.delete_outline, () => _handleDecoAction('delete', deco), isDelete: true),
                  ),
                  Positioned(
                    top: -18,
                    right: -18,
                    child: _actionHandle(Icons.rotate_right, () => _handleDecoAction('rotate', deco)),
                  ),
                  Positioned(
                    bottom: -18,
                    right: -18,
                    child: _resizeHandle(element: deco),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChairsWidget(FloorTable table) {
    final w = table.width;
    final h = table.height;
    final rotationAngle = table.rotation * math.pi / 180;
    final extraRotation = table.shape == 'losange' ? math.pi / 4 : 0.0;

    return Positioned(
      left: table.x,
      top: table.y,
      child: IgnorePointer(
        child: Transform.rotate(
          angle: rotationAngle + extraRotation,
          child: SizedBox(
            width: w,
            height: h,
            child: CustomPaint(
              size: Size(w, h),
              painter: ChairsPainter(table: table, isEditor: true, roomBgColor: Color(room.bgColor)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTableWidget(FloorTable table) {
    final isSelected = _selectedId == table.id && _selectedType == 'table';
    final w = table.width;
    final h = table.height;
    final color = Color(widget.tableColors[table.tableState] ??
        (tableStates[table.tableState]?['color'] as int?) ?? 0xFF9E9E9E);
    final pinColor = Color(widget.pinColors[table.pinStatus] ??
        (pinStatuses[table.pinStatus]?['color'] as int?) ?? 0xFF9E9E9E);

    double borderRadiusVal;
    if (table.shape == 'circle') {
      borderRadiusVal = w / 2;
    } else if (table.shape == 'losange') {
      borderRadiusVal = 0;
    } else {
      borderRadiusVal = 8;
    }

    final rotationAngle = table.rotation * math.pi / 180;
    final extraRotation = table.shape == 'losange' ? math.pi / 4 : 0.0;

    return Positioned(
      left: table.x,
      top: table.y,
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedId = table.id;
          _selectedType = 'table';
        }),
        onDoubleTap: () => setState(() {
          _showEditTable = table;
          _selectedId = table.id;
          _selectedType = 'table';
        }),
        onPanUpdate: (details) {
          _onDragUpdateTable(table, details);
          setState(() {});
        },
        onPanEnd: (_) {
          widget.onUpdateTableApi?.call(table);
        },
        child: Transform.rotate(
          angle: rotationAngle + extraRotation,
          child: SizedBox(
            width: w,
            height: h,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: w,
                  height: h,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(borderRadiusVal),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF700CBF) : Colors.black.withValues(alpha: 0.15),
                      width: isSelected ? 3 : 2,
                    ),
                  ),
                  child: Transform.rotate(
                    angle: table.shape == 'losange' ? -math.pi / 4 : 0,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          table.name,
                          style: GoogleFonts.nunito(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.white,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.people, size: 12, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              '${table.capacity} places',
                              style: GoogleFonts.nunito(fontSize: 11, color: Colors.white),
                            ),
                          ],
                        ),
                        Text(
                          '${table.rotation.toInt()}° | ${w.toInt()}×${h.toInt()}',
                          style: GoogleFonts.nunito(fontSize: 10, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: -7,
                  right: -7,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: pinColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 1))],
                    ),
                  ),
                ),
                if (table.pmr)
                  Positioned(
                    bottom: -6,
                    left: -6,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 3, offset: const Offset(0, 1))],
                      ),
                      child: const Icon(Icons.accessible, size: 10, color: Colors.white),
                    ),
                  ),
                if (isSelected) ...[
                  Positioned(
                    top: -18,
                    left: -18,
                    child: _actionHandle(Icons.delete_outline, () => _handleTableAction('delete', table), isDelete: true),
                  ),
                  Positioned(
                    top: -18,
                    left: w / 2 - 12,
                    child: _actionHandle(Icons.rotate_right, () => _handleTableAction('rotate', table)),
                  ),
                  Positioned(
                    top: -18,
                    right: -18,
                    child: _actionHandle(Icons.square, () => _handleTableAction('toggle_block', table)),
                  ),
                  Positioned(
                    bottom: -18,
                    left: -18,
                    child: _actionHandle(Icons.qr_code, () => _handleTableAction('qr', table)),
                  ),
                  Positioned(
                    bottom: -18,
                    right: -18,
                    child: _resizeHandle(element: table),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionHandle(IconData icon, VoidCallback onTap, {bool isDelete = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: isDelete ? Colors.red : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: isDelete ? Colors.red.shade700 : Colors.grey.shade400, width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4)],
        ),
        child: Icon(icon, size: 14, color: isDelete ? Colors.white : Colors.grey.shade700),
      ),
    );
  }

  Widget _resizeHandle({required dynamic element}) {
    const minSize = 40.0;
    
    return GestureDetector(
      onPanUpdate: (details) {
        final dx = details.delta.dx / _zoom;
        final dy = details.delta.dy / _zoom;
        
        double newWidth = element.width + dx;
        double newHeight = element.height + dy;
        
        newWidth = math.max(minSize, newWidth);
        newHeight = math.max(minSize, newHeight);
        
        element.width = newWidth;
        element.height = newHeight;
        
        widget.onUpdateRoom(FloorRoom(
          id: room.id,
          name: room.name,
          bgColor: room.bgColor,
          bgImage: room.bgImage,
          tables: room.tables,
          decorations: room.decorations,
        ));
        
        setState(() {});
      },
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade400, width: 1.5),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4)],
        ),
        child: Icon(Icons.open_in_full, size: 14, color: Colors.grey.shade700),
      ),
    );
  }
}
