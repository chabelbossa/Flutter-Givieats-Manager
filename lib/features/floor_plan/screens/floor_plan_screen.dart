import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/theme.dart';
import '../../../config/translations.dart';
import '../../../services/demo_mode_service.dart';
import '../../../data/tables.dart';
import '../../../models/order.dart';
import '../../../providers/orders_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../providers/table_provider.dart';
import '../widgets/floor_plan_viewer.dart';
import '../widgets/room_editor.dart';
import '../widgets/salles_overview.dart';
import '../widgets/room_form_popup.dart';
import '../widgets/color_config_popup.dart';

class FloorPlanScreen extends ConsumerStatefulWidget {
  final void Function(int tableNumber, int convives)? onTableAction;
  final bool initialAssignMode;
  final DateTime? initialDate;
  final String? initialService;
  final String? assignOrderId;
  final String? assignClient;
  final int? assignConvives;

  const FloorPlanScreen({
    super.key,
    this.onTableAction,
    this.initialAssignMode = false,
    this.initialDate,
    this.initialService,
    this.assignOrderId,
    this.assignClient,
    this.assignConvives,
  });

  @override
  ConsumerState<FloorPlanScreen> createState() => _FloorPlanScreenState();
}

class _FloorPlanScreenState extends ConsumerState<FloorPlanScreen> with TickerProviderStateMixin {
  List<FloorRoom> _rooms = [];
  bool _apiLoaded = false;
  int _selectedRoomIndex = 0;
  int _mainTabIndex = 0;
  String? _editorRoomId;

  DateTime _selectedDate = DateTime.now();
  String _selectedTime = '';
  bool _assignMode = false;

  Map<String, int> _tableColors = Map.from(defaultTableColors);
  Map<String, int> _pinColors = Map.from(defaultPinColors);

  bool _showRoomForm = false;
  FloorRoom? _editingRoom;
  bool _showColorConfig = false;
  Timer? _timerRefresh;

  @override
  void initState() {
    super.initState();
    _assignMode = widget.initialAssignMode;
    if (widget.initialDate != null) _selectedDate = widget.initialDate!;
    _selectedTime = _getCurrentTimeSlot();
    Future.microtask(() => ref.read(tableProvider.notifier).loadAll());
    _timerRefresh = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) _refreshLibreBientotStatus();
    });
  }

  @override
  void dispose() {
    _timerRefresh?.cancel();
    super.dispose();
  }

  void _refreshLibreBientotStatus() {
    bool changed = false;
    for (final room in _rooms) {
      for (final t in room.tables) {
        if (t.serviceStartedAt != null && (t.pinStatus == 'occupee' || t.pinStatus == 'libre_bientot')) {
          final sDurationMin = t.serviceDurationMin ?? 45;
          final sExtraMin = t.serviceExtraMin ?? 0;
          final elapsed = DateTime.now().difference(t.serviceStartedAt!).inSeconds;
          final totalDur = (sDurationMin + sExtraMin) * 60;
          final remaining = totalDur - elapsed;
          if (remaining <= 10 * 60 && t.pinStatus != 'libre_bientot') {
            t.tableState = 'disponible';
            t.pinStatus = 'libre_bientot';
            changed = true;
          }
        }
      }
    }
    if (changed) setState(() {});
  }

  String _getCurrentTimeSlot() {
    final now = DateTime.now();
    final min = now.minute < 30 ? '00' : '30';
    return '${now.hour.toString().padLeft(2, '0')}:$min';
  }

  String _formatDateStr(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  List<FloorRoom> _buildDemoRooms() {
    return [
      FloorRoom(
        id: '1',
        name: 'Salle Principale',
        bgColor: 0xFFF5E6D3,
        tables: [
          FloorTable(id: '1', name: 'Table 1', number: 1, capacity: 4, shape: 'circle', x: 100, y: 100, size: 80),
          FloorTable(id: '2', name: 'Table 2', number: 2, capacity: 2, shape: 'circle', x: 250, y: 100, size: 70),
          FloorTable(id: '3', name: 'Table 3', number: 3, capacity: 6, shape: 'rect', x: 400, y: 100, size: 80, width: 150, height: 90),
          FloorTable(id: '4', name: 'Table 4', number: 4, capacity: 4, shape: 'circle', x: 100, y: 260, size: 80),
          FloorTable(id: '5', name: 'Table 5', number: 5, capacity: 8, shape: 'rect', x: 280, y: 260, size: 80, width: 180, height: 100),
          FloorTable(id: '6', name: 'Table 6', number: 6, capacity: 2, shape: 'circle', x: 520, y: 260, size: 70),
          FloorTable(id: '7', name: 'Table 7', number: 7, capacity: 4, shape: 'circle', x: 180, y: 420, size: 80),
          FloorTable(id: '8', name: 'Table 8', number: 8, capacity: 4, shape: 'circle', x: 380, y: 420, size: 80),
        ],
        decorations: [
          FloorDecoration(id: 'dd-1', type: 'plante', x: 50, y: 50, label: 'Plante', width: 40, height: 40, color: 0xFF4CAF50),
          FloorDecoration(id: 'dd-2', type: 'bar', x: 550, y: 50, label: 'Comptoir', width: 80, height: 40, color: 0xFF8B4513),
        ],
      ),
      FloorRoom(
        id: '2',
        name: 'Terrasse',
        bgColor: 0xFFE8F5E9,
        tables: [
          FloorTable(id: '9', name: 'Terrasse 1', number: 9, capacity: 4, shape: 'circle', x: 120, y: 120, size: 80),
          FloorTable(id: '10', name: 'Terrasse 2', number: 10, capacity: 4, shape: 'circle', x: 300, y: 120, size: 80),
          FloorTable(id: '11', name: 'Terrasse 3', number: 11, capacity: 6, shape: 'rect', x: 180, y: 280, size: 80, width: 160, height: 90),
          FloorTable(id: '12', name: 'Terrasse 4', number: 12, capacity: 10, shape: 'rect', x: 400, y: 270, size: 80, width: 180, height: 100),
        ],
        decorations: [
          FloorDecoration(id: 'dd-t1', type: 'plante', x: 100, y: 60, label: 'Parasol', width: 50, height: 50, color: 0xFFFF9800),
        ],
      ),
    ];
  }

  List<FloorRoom> _convertApiToRooms(TableState tableState) {
    if (tableState.salles.isEmpty) return [];
    return tableState.salles.map((salle) {
      final salleId = (salle['id'] ?? salle['@id'])?.toString() ?? '';
      final cleanId = salleId.replaceAll(RegExp(r'.*/'), '');
      final apiTables = tableState.tablesBySalle[cleanId] ?? [];
      final apiDecos = tableState.decorationsBySalle[cleanId] ?? [];
      return FloorRoom(
        id: cleanId,
        name: (salle['nom'] ?? salle['name'] ?? 'Salle').toString(),
        bgColor: _parseColor(salle['couleurFond'] ?? salle['bgColor'], 0xFFF5E6D3),
        tables: apiTables.asMap().entries.map((entry) {
          final t = entry.value;
          final tId = (t['id'] ?? t['@id'])?.toString() ?? 'api-t-${entry.key}';
          final tCleanId = tId.replaceAll(RegExp(r'.*/'), '');
          return FloorTable(
            id: tCleanId,
            name: (t['nom'] ?? t['name'] ?? 'Table ${entry.key + 1}').toString(),
            number: _toInt(t['numero'] ?? t['number'] ?? entry.key + 1),
            capacity: _toInt(t['capacite'] ?? t['places'] ?? t['capacity'] ?? 4),
            shape: _normalizeShape((t['forme'] ?? t['shape'] ?? 'circle').toString()),
            x: _parseDouble(t['positionX'] ?? t['x'], 80 + entry.key * 120.0),
            y: _parseDouble(t['positionY'] ?? t['y'], 80),
            tableState: (t['etat'] ?? t['tableState'] ?? 'disponible').toString(),
            pinStatus: (t['statutPin'] ?? t['pinStatus'] ?? 'libre').toString(),
            size: _parseDouble(t['taille'] ?? t['size'], 80),
            width: _parseDouble(t['largeur'] ?? t['width'], null),
            height: _parseDouble(t['hauteur'] ?? t['height'], null),
            pmr: t['pmr'] == true || t['pmr'] == 1,
            rotation: _parseDouble(t['rotation'], 0),
          );
        }).toList(),
        decorations: apiDecos.asMap().entries.map((entry) {
          final d = entry.value;
          final dId = (d['id'] ?? d['@id'])?.toString() ?? 'api-d-${entry.key}';
          final dCleanId = dId.replaceAll(RegExp(r'.*/'), '');
          return FloorDecoration(
            id: dCleanId,
            type: (d['type'] ?? 'plante').toString(),
            x: _parseDouble(d['positionX'] ?? d['x'], 50),
            y: _parseDouble(d['positionY'] ?? d['y'], 50),
            label: (d['label'] ?? d['nom'] ?? d['type'] ?? 'Décor').toString(),
            width: _parseDouble(d['largeur'] ?? d['width'], 40),
            height: _parseDouble(d['hauteur'] ?? d['height'], 40),
            color: _parseColor(d['couleur'] ?? d['color'], 0xFF8B4513),
            rotation: _parseDouble(d['rotation'], 0),
          );
        }).toList(),
      );
    }).toList();
  }

  String _normalizeShape(String shape) {
    switch (shape.toLowerCase()) {
      case 'rond':
      case 'cercle':
        return 'circle';
      case 'carre':
      case 'carré':
      case 'square':
        return 'circle';
      case 'rectangle':
      case 'rect':
        return 'rect';
      default:
        return shape;
    }
  }

  int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  int _parseColor(dynamic value, int fallback) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is String) {
      final cleaned = value.replaceAll('#', '').replaceAll('0x', '').replaceAll('0X', '');
      final parsed = int.tryParse(cleaned, radix: 16);
      if (parsed != null) return cleaned.length <= 6 ? (0xFF000000 | parsed) : parsed;
    }
    return fallback;
  }

  double _parseDouble(dynamic value, double? fallback) {
    if (value == null) return fallback ?? 80;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback ?? 80;
    return fallback ?? 80;
  }

  bool _isOrderActiveForSlot(Order order, String dateStr, String timeStr) {
    if (order.dateService == null) return false;
    final ds = order.dateService!;
    final orderTime = '${ds.hour.toString().padLeft(2, '0')}:${ds.minute.toString().padLeft(2, '0')}';
    if (_formatDateStr(ds) != dateStr) return false;
    if (order.serviceStartedAt != null && order.serviceStatus != 'cloture' && order.etat != 'Traité') return true;
    if (order.serviceStatus == 'cloture' || order.etat == 'Traité') return false;
    if (order.etatReel == 'Annulé' || order.etatReel == 'Refusé') return false;
    final orderParts = orderTime.split(':');
    final timeParts = timeStr.split(':');
    final orderMin = int.parse(orderParts[0]) * 60 + int.parse(orderParts[1]);
    final slotMin = int.parse(timeParts[0]) * 60 + int.parse(timeParts[1]);
    return slotMin >= orderMin - 30 && slotMin <= orderMin + 90;
  }

  void _enrichTablesWithOrders(List<Order> orders) {
    final dateStr = _formatDateStr(_selectedDate);
    final timeStr = _selectedTime.isNotEmpty ? _selectedTime : _getCurrentTimeSlot();

    for (final room in _rooms) {
      for (final table in room.tables) {
        if (table.tableState == 'bloquee') continue;
        if (table.manualReservation != null) continue;

        final tableNum = table.number.toString();
        final matchingOrders = orders.where((o) {
          final t = o.type.toLowerCase();
          final isRes = t.contains('réservation') || t.contains('reservation') || t == 'sur_place';
          return isRes && o.tableNumber != null && o.tableNumber.toString() == tableNum && _isOrderActiveForSlot(o, dateStr, timeStr);
        }).toList();

        table.nextClient = null;
        table.nextReservationTime = null;
        table.nextOrderId = null;

        if (matchingOrders.isEmpty) {
          table.tableState = 'disponible';
          table.pinStatus = 'libre';
          table.assignedOrderId = null;
          table.assignedClient = null;
          table.assignedRole = null;
          table.convives = null;
          table.serviceStartedAt = null;
          table.serviceDurationMin = null;
          table.serviceExtraMin = null;
          table.groupOrders = null;
          continue;
        }

        final primaryOrder = matchingOrders.firstWhere((o) => o.groupRole == 'hote', orElse: () => matchingOrders.first);
        String tState = 'indisponible';
        String pStatus = 'reservee';
        DateTime? sStartedAt;
        int? sDurationMin;
        int? sExtraMin;

        if (primaryOrder.serviceStartedAt != null && primaryOrder.serviceStatus != 'cloture') {
          tState = 'indisponible';
          pStatus = 'occupee';
          sStartedAt = DateTime.fromMillisecondsSinceEpoch(primaryOrder.serviceStartedAt!);
          sDurationMin = primaryOrder.serviceDurationMin ?? 45;
          sExtraMin = primaryOrder.serviceExtraMin ?? 0;
          final elapsed = (DateTime.now().millisecondsSinceEpoch - primaryOrder.serviceStartedAt!) / 1000;
          final totalDur = (sDurationMin + sExtraMin) * 60;
          final remaining = totalDur - elapsed;
          if (remaining <= 10 * 60) {
            tState = 'disponible';
            pStatus = 'libre_bientot';
          }
        } else if (primaryOrder.etat == 'Traité' || primaryOrder.serviceStatus == 'cloture') {
          tState = 'disponible';
          pStatus = 'libre';
        }

        table.tableState = tState;
        table.pinStatus = pStatus;
        table.assignedOrderId = primaryOrder.id;
        table.assignedClient = primaryOrder.client;
        table.assignedRole = primaryOrder.groupRole;
        table.convives = primaryOrder.nombrePersonnes ?? 1;
        table.serviceStartedAt = sStartedAt;
        table.serviceDurationMin = sDurationMin;
        table.serviceExtraMin = sExtraMin;
        table.groupOrders = matchingOrders.length > 1 ? true : null;

        _computeNextReservation(table, orders, dateStr, timeStr);
      }
    }
  }

  void _computeNextReservation(FloorTable table, List<Order> orders, String dateStr, String currentTime) {
    if (table.pinStatus != 'occupee' && table.pinStatus != 'libre_bientot') return;

    final tableNum = table.number.toString();
    final currentTimeParts = currentTime.split(':');
    final currentMinOfDay = int.parse(currentTimeParts[0]) * 60 + int.parse(currentTimeParts[1]);

    final futureOrders = orders.where((o) {
      final t = o.type.toLowerCase();
      final isRes = t.contains('réservation') || t.contains('reservation') || t == 'sur_place';
      if (!isRes || o.tableNumber == null || o.tableNumber.toString() != tableNum) return false;
      if (o.id == table.assignedOrderId) return false;
      if (o.etatReel == 'Annulé' || o.etatReel == 'Refusé') return false;
      if (o.serviceStatus == 'cloture' || o.etat == 'Traité') return false;
      if (o.dateService == null) return false;
      final ds = o.dateService!;
      if (_formatDateStr(ds) != dateStr) return false;
      final orderMinOfDay = ds.hour * 60 + ds.minute;
      return orderMinOfDay > currentMinOfDay;
    }).toList();

    if (futureOrders.isEmpty) return;

    futureOrders.sort((a, b) {
      final aMin = a.dateService!.hour * 60 + a.dateService!.minute;
      final bMin = b.dateService!.hour * 60 + b.dateService!.minute;
      return aMin.compareTo(bMin);
    });

    final next = futureOrders.first;
    final ds = next.dateService ?? DateTime.now();
    table.nextClient = next.client;
    table.nextReservationTime = '${ds.hour.toString().padLeft(2, '0')}:${ds.minute.toString().padLeft(2, '0')}';
    table.nextOrderId = next.id;
  }

  void _handleTableAction(FloorTable table, String action) async {
    switch (action) {
      case 'bloquer':
      case 'block':
        setState(() {
          table.tableState = 'bloquee';
          table.pinStatus = 'bloquee';
          table.blockInfo = {'blockedAt': DateTime.now().toIso8601String()};
        });
        _updateTableOnApi(table);
        break;
      case 'debloquer':
      case 'unblock':
        setState(() {
          table.tableState = 'disponible';
          table.pinStatus = 'libre';
          table.blockInfo = null;
        });
        _updateTableOnApi(table);
        break;
      case 'demarrer_service':
      case 'start_service':
        setState(() {
          table.tableState = 'indisponible';
          table.pinStatus = 'occupee';
          table.serviceStartedAt = DateTime.now();
          table.serviceDurationMin = 45;
          table.serviceExtraMin = 0;
        });
        _updateTableOnApi(table);
        break;
      case 'fermer_service':
      case 'close_service':
        setState(() {
          table.tableState = 'disponible';
          table.pinStatus = 'libre';
          table.serviceStartedAt = null;
          table.serviceDurationMin = null;
          table.serviceExtraMin = null;
          table.assignedClient = null;
          table.assignedOrderId = null;
          table.convives = null;
          table.groupOrders = null;
          table.manualReservation = null;
        });
        _updateTableOnApi(table);
        break;
      case 'extra_15':
      case 'add_15_min':
        final currentExtra = table.serviceExtraMin ?? 0;
        if (currentExtra < 30) {
          setState(() {
            table.serviceExtraMin = currentExtra + 15;
          });
          _updateTableOnApi(table);
        }
        break;
      case 'annuler_reservation':
        setState(() {
          table.tableState = 'disponible';
          table.pinStatus = 'libre';
          table.assignedClient = null;
          table.assignedOrderId = null;
          table.convives = null;
          table.manualReservation = null;
        });
        _updateTableOnApi(table);
        break;
      case 'assigner':
      case 'assign':
        if (widget.assignOrderId != null) {
          final convives = widget.assignConvives ?? table.capacity;
          await ref.read(ordersProvider.notifier).assignTable(widget.assignOrderId!, table.number.toString(), convives: convives);
          setState(() {
            table.tableState = 'indisponible';
            table.pinStatus = 'reservee';
            table.assignedClient = widget.assignClient;
            table.assignedOrderId = widget.assignOrderId;
            table.convives = convives;
            _assignMode = false;
          });
          if (mounted) {
            context.go('/commandes');
          }
        } else if (widget.onTableAction != null) {
          widget.onTableAction!(table.number, table.capacity);
        }
        break;
      case 'assign_after_close':
        setState(() {
          table.tableState = 'disponible';
          table.pinStatus = 'libre';
          table.serviceStartedAt = null;
          table.serviceDurationMin = null;
          table.serviceExtraMin = null;
          table.assignedClient = null;
          table.assignedOrderId = null;
          table.convives = null;
          table.groupOrders = null;
          table.manualReservation = null;
        });
        _updateTableOnApi(table);
        break;
      case 'change_table':
        _handleChangeTable(table);
        break;
      case 'open_order_modal':
      case 'voir_commande':
        break;
      case 'reserver':
        break;
    }
  }

  void _handleChangeTable(FloorTable oldTable) {
    final savedClient = oldTable.assignedClient;
    final savedOrderId = oldTable.assignedOrderId;
    final savedConvives = oldTable.convives;
    final savedRole = oldTable.assignedRole;
    final savedManual = oldTable.manualReservation;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: MediaQuery.of(context).size.height * 0.6,
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${AppTranslations.get('change_table')} — ${savedClient ?? 'Table ${oldTable.number}'}',
                style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Table ${oldTable.number} → ?',
                style: GoogleFonts.nunito(fontSize: 13, color: Colors.grey[600]),
              ),
              const Divider(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: _rooms.expand((room) {
                      return room.tables.where((t) =>
                        t.id != oldTable.id &&
                        t.tableState == 'disponible' &&
                        (t.pinStatus == 'libre' || t.pinStatus == 'libre_bientot') &&
                        t.capacity >= (savedConvives ?? 1)
                      ).map((availTable) {
                        return ListTile(
                          dense: true,
                          leading: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFF22C55E).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text('${availTable.number}', style: GoogleFonts.nunito(fontWeight: FontWeight.w700, color: const Color(0xFF22C55E))),
                          ),
                          title: Text(availTable.name, style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                          subtitle: Text('${room.name} · ${availTable.capacity} pl.', style: GoogleFonts.nunito(fontSize: 12)),
                          onTap: () {
                            Navigator.pop(ctx);
                            setState(() {
                              oldTable.tableState = 'disponible';
                              oldTable.pinStatus = 'libre';
                              oldTable.assignedClient = null;
                              oldTable.assignedOrderId = null;
                              oldTable.assignedRole = null;
                              oldTable.convives = null;
                              oldTable.manualReservation = null;
                              oldTable.nextClient = null;
                              oldTable.nextReservationTime = null;
                              oldTable.nextOrderId = null;

                              availTable.tableState = 'indisponible';
                              availTable.pinStatus = 'reservee';
                              availTable.assignedClient = savedClient;
                              availTable.assignedOrderId = savedOrderId;
                              availTable.assignedRole = savedRole;
                              availTable.convives = savedConvives;
                              availTable.manualReservation = savedManual;
                            });
                            _updateTableOnApi(oldTable);
                            _updateTableOnApi(availTable);
                            if (savedOrderId != null) {
                              ref.read(ordersProvider.notifier).assignTable(
                                savedOrderId,
                                availTable.number.toString(),
                                convives: savedConvives,
                              );
                            }
                          },
                        );
                      });
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                  ),
                  child: Text(AppTranslations.get('cancel'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleManualReserve(FloorTable table, Map<String, dynamic> data) {
    setState(() {
      table.tableState = 'indisponible';
      table.pinStatus = 'reservee';
      table.assignedClient = data['client'] ?? '';
      table.convives = data['persons'] ?? 2;
      table.manualReservation = data;
    });
    _updateTableOnApi(table);
  }

  void _updateTableOnApi(FloorTable table) async {
    final apiData = {
      'positionX': table.x,
      'positionY': table.y,
      'rotation': table.rotation,
      'statutPin': table.pinStatus,
      'etat': table.tableState,
      'pmr': table.pmr,
    };
    await ref.read(tableProvider.notifier).updateTable(table.id, apiData);
  }

  void _handleUpdateRoom(FloorRoom updatedRoom) {
    setState(() {
      final idx = _rooms.indexWhere((r) => r.id == updatedRoom.id);
      if (idx >= 0) {
        _rooms[idx] = updatedRoom;
      }
    });
  }

  Future<void> _handleCreateTable(FloorRoom room, FloorTable table) async {
    final apiData = {
      'nom': table.name,
      'numero': table.number,
      'capacite': table.capacity,
      'forme': table.shape,
      'positionX': table.x,
      'positionY': table.y,
      'taille': table.size,
      'largeur': table.width,
      'hauteur': table.height,
      'pmr': table.pmr,
      'rotation': table.rotation,
      'salle': '/api/salles-restaurant/${room.id}',
    };
    await ref.read(tableProvider.notifier).createTable(apiData);
    setState(() => _apiLoaded = false);
  }

  Future<void> _handleDeleteTable(String tableId) async {
    await ref.read(tableProvider.notifier).deleteTable(tableId);
    setState(() => _apiLoaded = false);
  }

  Future<void> _handleCreateDecoration(FloorRoom room, FloorDecoration deco) async {
    final apiData = {
      'type': deco.type,
      'positionX': deco.x,
      'positionY': deco.y,
      'label': deco.label,
      'largeur': deco.width,
      'hauteur': deco.height,
      'couleur': '0x${deco.color.toRadixString(16).toUpperCase()}',
      'rotation': deco.rotation,
      'salle': '/api/salles-restaurant/${room.id}',
    };
    await ref.read(tableProvider.notifier).createDecoration(apiData);
    setState(() => _apiLoaded = false);
  }

  Future<void> _handleUpdateDecorationApi(FloorDecoration deco) async {
    final apiData = {
      'positionX': deco.x,
      'positionY': deco.y,
      'rotation': deco.rotation,
      'label': deco.label,
      'largeur': deco.width,
      'hauteur': deco.height,
      'couleur': '0x${deco.color.toRadixString(16).toUpperCase()}',
    };
    await ref.read(tableProvider.notifier).updateDecoration(deco.id, apiData);
  }

  Future<void> _handleDeleteDecoration(String decoId) async {
    await ref.read(tableProvider.notifier).deleteDecoration(decoId);
    setState(() => _apiLoaded = false);
  }

  void _handleAddRoom(String name, int bgColor, String? bgImage) async {
    setState(() {
      _showRoomForm = false;
      _editingRoom = null;
    });
    final apiData = {
      'nom': name,
      'couleurFond': '0x${bgColor.toRadixString(16).toUpperCase()}',
    };
    final result = await ref.read(tableProvider.notifier).createSalle(apiData);
    if (result != null) {
      setState(() => _apiLoaded = false);
    }
  }

  void _handleEditRoomSave(String name, int bgColor, String? bgImage) async {
    if (_editingRoom == null) return;
    final editId = _editingRoom!.id;
    setState(() {
      _editingRoom!.name = name;
      _editingRoom!.bgColor = bgColor;
      _editingRoom!.bgImage = bgImage;
      _showRoomForm = false;
      _editingRoom = null;
    });
    final apiData = {
      'nom': name,
      'couleurFond': '0x${bgColor.toRadixString(16).toUpperCase()}',
    };
    await ref.read(tableProvider.notifier).updateSalle(editId, apiData);
    setState(() => _apiLoaded = false);
  }

  void _handleDeleteRoom(String roomId) async {
    setState(() {
      _rooms.removeWhere((r) => r.id == roomId);
      if (_selectedRoomIndex >= _rooms.length && _rooms.isNotEmpty) {
        _selectedRoomIndex = _rooms.length - 1;
      }
    });
    await ref.read(tableProvider.notifier).deleteSalle(roomId);
    setState(() => _apiLoaded = false);
  }

  void _openEditorForRoom(String roomId) {
    setState(() {
      _editorRoomId = roomId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final tableState = ref.watch(tableProvider);
    final ordersState = ref.watch(ordersProvider);
    final restaurantState = ref.watch(restaurantProvider);

    if (!restaurantState.isReservationEnabled && !widget.initialAssignMode) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.table_restaurant_outlined, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 24),
                Text(
                  'Plan de table',
                  style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  'Le mode réservation / sur place n\'est pas activé pour votre restaurant.',
                  style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Activez-le dans les paramètres de commande pour accéder au plan de table.',
                  style: GoogleFonts.nunito(fontSize: 13, color: AppColors.textTertiary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!tableState.isLoading && !_apiLoaded) {
      if (DemoModeService().isDemoMode && _rooms.isEmpty) {
        _rooms = _buildDemoRooms();
        _apiLoaded = true;
      } else {
        final apiRooms = _convertApiToRooms(tableState);
        if (apiRooms.isNotEmpty) {
          _rooms = apiRooms;
          if (_selectedRoomIndex >= _rooms.length) _selectedRoomIndex = 0;
        }
        if (tableState.salles.isNotEmpty || tableState.error != null || _rooms.isNotEmpty) {
          _apiLoaded = true;
        }
      }
    }

    if (_rooms.isNotEmpty && _mainTabIndex == 0 && _editorRoomId == null) {
      _enrichTablesWithOrders(ordersState.orders);
    }

    if (tableState.isLoading && _rooms.isEmpty) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_rooms.isEmpty && _apiLoaded && !tableState.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.table_restaurant_outlined, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 24),
                Text(
                  AppTranslations.get('no_rooms_configured'),
                  style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 8),
                Text(
                  AppTranslations.get('create_first_room'),
                  style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => setState(() { _showRoomForm = true; _editingRoom = null; }),
                  icon: const Icon(Icons.add),
                  label: Text(AppTranslations.get('create_room'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_editorRoomId != null) {
      final room = _rooms.firstWhere(
        (r) => r.id == _editorRoomId,
        orElse: () => _rooms.first,
      );
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: RoomEditor(
            room: room,
            allRooms: _rooms,
            onUpdateRoom: _handleUpdateRoom,
            onBack: () => setState(() => _editorRoomId = null),
            onNavigateRoom: (roomId) => setState(() => _editorRoomId = roomId),
            tableColors: _tableColors,
            pinColors: _pinColors,
            onCreateTable: _handleCreateTable,
            onDeleteTable: _handleDeleteTable,
            onUpdateTableApi: _updateTableOnApi,
            onCreateDecoration: _handleCreateDecoration,
            onUpdateDecorationApi: _handleUpdateDecorationApi,
            onDeleteDecoration: _handleDeleteDecoration,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _buildMainTabs(),
                if (tableState.isLoading)
                  const LinearProgressIndicator(),
                Expanded(
                  child: _mainTabIndex == 0
                      ? _buildOperationalView()
                      : _buildSettingsView(),
                ),
              ],
            ),
            if (_showRoomForm)
              _buildRoomFormOverlay(),
            if (_showColorConfig)
              _buildColorConfigOverlay(),
          ],
        ),
      ),
    );
  }

  Widget _buildMainTabs() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          _buildMainTab(AppTranslations.get('floor_plan'), 0, Icons.grid_view_rounded),
          _buildMainTab(AppTranslations.get('floor_plan_settings'), 1, Icons.settings),
          const Spacer(),
          if (_mainTabIndex == 1)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.palette_outlined, size: 20),
                tooltip: AppTranslations.get('colors'),
                onPressed: () => setState(() => _showColorConfig = true),
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMainTab(String label, int index, IconData icon) {
    final isActive = _mainTabIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _mainTabIndex = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? AppColors.primary : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isActive ? AppColors.primary : AppColors.textTertiary),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: isActive ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOperationalView() {
    if (_rooms.isEmpty) {
      return _buildEmptyState();
    }
    Map<String, dynamic>? assignOrderData;
    if (_assignMode && widget.assignOrderId != null) {
      assignOrderData = {
        'id': widget.assignOrderId,
        'client': widget.assignClient ?? '',
        'nombrePersonnes': widget.assignConvives,
      };
    }
    return FloorPlanViewer(
      rooms: _rooms,
      selectedRoomIndex: _selectedRoomIndex,
      onRoomChanged: (idx) => setState(() => _selectedRoomIndex = idx),
      selectedDate: _selectedDate,
      selectedTime: _selectedTime,
      onDateChanged: (d) => setState(() => _selectedDate = d),
      onTimeChanged: (t) => setState(() => _selectedTime = t),
      tableColors: _tableColors,
      pinColors: _pinColors,
      assignMode: _assignMode,
      assignOrder: assignOrderData,
      onTableAction: _handleTableAction,
      onManualReserve: _handleManualReserve,
      onNavigateToReservations: () {
        context.go('/commandes?type=reservation&date=${_formatDateStr(_selectedDate)}&time=$_selectedTime');
      },
    );
  }

  Widget _buildSettingsView() {
    if (_rooms.isEmpty) {
      return _buildEmptyState();
    }
    return SallesOverview(
      rooms: _rooms,
      onEditRoom: (room) {
        setState(() {
          _editingRoom = room;
          _showRoomForm = true;
        });
      },
      onDeleteRoom: _handleDeleteRoom,
      onOpenEditor: _openEditorForRoom,
      onAddRoom: () {
        setState(() {
          _editingRoom = null;
          _showRoomForm = true;
        });
      },
      tableColors: _tableColors,
      pinColors: _pinColors,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.table_restaurant, size: 48, color: AppColors.textTertiary),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('no_rooms_configured'),
            style: GoogleFonts.nunito(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.get('create_first_room'),
            style: GoogleFonts.nunito(fontSize: 14, color: AppColors.textTertiary),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => setState(() {
              _editingRoom = null;
              _showRoomForm = true;
            }),
            icon: const Icon(Icons.add, size: 16),
            label: Text(AppTranslations.get('create_room'), style: GoogleFonts.nunito(fontWeight: FontWeight.w600)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(90)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomFormOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() {
          _showRoomForm = false;
          _editingRoom = null;
        }),
        child: Container(
          color: Colors.black.withValues(alpha: 0.4),
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () {},
            child: RoomFormPopup(
              onClose: () => setState(() {
                _showRoomForm = false;
                _editingRoom = null;
              }),
              onSave: _editingRoom != null ? _handleEditRoomSave : _handleAddRoom,
              existingRoom: _editingRoom,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildColorConfigOverlay() {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _showColorConfig = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.4),
          alignment: Alignment.center,
          child: GestureDetector(
            onTap: () {},
            child: ColorConfigPopup(
              onClose: () => setState(() => _showColorConfig = false),
              tableColors: _tableColors,
              pinColors: _pinColors,
              onApply: (tc, pc) {
                setState(() {
                  _tableColors = tc;
                  _pinColors = pc;
                  _showColorConfig = false;
                });
              },
            ),
          ),
        ),
      ),
    );
  }
}
