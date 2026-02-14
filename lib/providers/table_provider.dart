import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/table_service.dart';

class TableState {
  final List<Map<String, dynamic>> salles;
  final List<Map<String, dynamic>> chartePlanTables;
  final Map<String, List<Map<String, dynamic>>> tablesBySalle;
  final Map<String, List<Map<String, dynamic>>> decorationsBySalle;
  final bool isLoading;
  final String? error;

  const TableState({
    this.salles = const [],
    this.chartePlanTables = const [],
    this.tablesBySalle = const {},
    this.decorationsBySalle = const {},
    this.isLoading = false,
    this.error,
  });

  TableState copyWith({
    List<Map<String, dynamic>>? salles,
    List<Map<String, dynamic>>? chartePlanTables,
    Map<String, List<Map<String, dynamic>>>? tablesBySalle,
    Map<String, List<Map<String, dynamic>>>? decorationsBySalle,
    bool? isLoading,
    String? error,
  }) {
    return TableState(
      salles: salles ?? this.salles,
      chartePlanTables: chartePlanTables ?? this.chartePlanTables,
      tablesBySalle: tablesBySalle ?? this.tablesBySalle,
      decorationsBySalle: decorationsBySalle ?? this.decorationsBySalle,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class TableNotifier extends StateNotifier<TableState> {
  final TableService _service = TableService();
  DateTime? _lastLoadTime;

  TableNotifier() : super(const TableState());

  Future<void> loadAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _lastLoadTime != null && state.salles.isNotEmpty &&
        DateTime.now().difference(_lastLoadTime!).inMinutes < 3) {
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _service.fetchSalles(),
        _service.fetchChartePlanTables(),
      ]);

      final salles = results[0];
      final chartes = results[1];

      final tablesMap = <String, List<Map<String, dynamic>>>{};
      final decosMap = <String, List<Map<String, dynamic>>>{};

      final salleIds = <String>[];
      for (final salle in salles) {
        final salleId = (salle['id'] ?? salle['@id'])?.toString();
        if (salleId != null) {
          salleIds.add(salleId.replaceAll(RegExp(r'.*/'), ''));
        }
      }

      final futures = <Future>[];
      for (final cleanId in salleIds) {
        futures.add(_service.fetchSalleTables(cleanId).then((t) => tablesMap[cleanId] = t));
        futures.add(_service.fetchSalleDecorations(cleanId).then((d) => decosMap[cleanId] = d));
      }
      await Future.wait(futures);

      _lastLoadTime = DateTime.now();
      state = TableState(
        salles: salles,
        chartePlanTables: chartes,
        tablesBySalle: tablesMap,
        decorationsBySalle: decosMap,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadSalles() async {
    final salles = await _service.fetchSalles();
    state = state.copyWith(salles: salles);
  }

  Future<Map<String, dynamic>?> createSalle(Map<String, dynamic> data) async {
    final result = await _service.createSalle(data);
    if (result != null) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
      return result;
    }
    return null;
  }

  Future<bool> updateSalle(String id, Map<String, dynamic> data) async {
    final success = await _service.updateSalle(id, data);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }

  Future<bool> deleteSalle(String id) async {
    final success = await _service.deleteSalle(id);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }

  Future<bool> createTable(Map<String, dynamic> data) async {
    final result = await _service.createTable(data);
    if (result != null) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
      return true;
    }
    return false;
  }

  Future<bool> updateTable(String id, Map<String, dynamic> data) async {
    final success = await _service.updateTable(id, data);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }

  Future<bool> deleteTable(String id) async {
    final success = await _service.deleteTable(id);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }

  Future<bool> createDecoration(Map<String, dynamic> data) async {
    final result = await _service.createDecoration(data);
    if (result != null) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
      return true;
    }
    return false;
  }

  Future<bool> updateDecoration(String id, Map<String, dynamic> data) async {
    final success = await _service.updateDecoration(id, data);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }

  Future<bool> deleteDecoration(String id) async {
    final success = await _service.deleteDecoration(id);
    if (success) {
      _lastLoadTime = null;
      await loadAll(forceRefresh: true);
    }
    return success;
  }
}

final tableProvider = StateNotifierProvider<TableNotifier, TableState>((ref) {
  return TableNotifier();
});
