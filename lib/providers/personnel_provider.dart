import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/personnel_service.dart';

class PersonnelState {
  final List<Map<String, dynamic>> personnels;
  final List<Map<String, dynamic>> personnelsOnline;
  final List<Map<String, dynamic>> roles;
  final bool isLoading;
  final String? error;

  const PersonnelState({
    this.personnels = const [],
    this.personnelsOnline = const [],
    this.roles = const [],
    this.isLoading = false,
    this.error,
  });

  PersonnelState copyWith({
    List<Map<String, dynamic>>? personnels,
    List<Map<String, dynamic>>? personnelsOnline,
    List<Map<String, dynamic>>? roles,
    bool? isLoading,
    String? error,
  }) {
    return PersonnelState(
      personnels: personnels ?? this.personnels,
      personnelsOnline: personnelsOnline ?? this.personnelsOnline,
      roles: roles ?? this.roles,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PersonnelNotifier extends StateNotifier<PersonnelState> {
  final PersonnelService _service = PersonnelService();
  DateTime? _lastLoadTime;

  PersonnelNotifier() : super(const PersonnelState());

  Future<void> loadAll({bool forceRefresh = false}) async {
    if (!forceRefresh && _lastLoadTime != null && state.personnels.isNotEmpty &&
        DateTime.now().difference(_lastLoadTime!).inMinutes < 3) {
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final results = await Future.wait([
        _service.fetchPersonnels(),
        _service.fetchPersonnelsOnline(),
        _service.fetchRoles(),
      ]);
      _lastLoadTime = DateTime.now();
      state = PersonnelState(
        personnels: results[0],
        personnelsOnline: results[1],
        roles: results[2],
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> createPersonnel(Map<String, dynamic> data) async {
    final result = await _service.createPersonnel(data);
    if (result != null) {
      await loadAll();
      return true;
    }
    return false;
  }

  Future<bool> updatePersonnel(String id, Map<String, dynamic> data) async {
    final success = await _service.updatePersonnel(id, data);
    if (success) await loadAll();
    return success;
  }

  Future<bool> deletePersonnel(String id) async {
    final success = await _service.deletePersonnel(id);
    if (success) await loadAll();
    return success;
  }

  Future<bool> publishPersonnel(String id) async {
    final success = await _service.publishPersonnel(id);
    if (success) await loadAll();
    return success;
  }

  Future<String?> uploadPersonnelPhoto(String id, String filePath) async {
    final url = await _service.uploadPersonnelPhoto(id, filePath);
    if (url != null) await loadAll();
    return url;
  }

  Future<bool> createRole(Map<String, dynamic> data) async {
    final result = await _service.createRole(data);
    if (result != null) {
      await loadAll(forceRefresh: true);
      return true;
    }
    return false;
  }

  Future<bool> updateRole(String id, Map<String, dynamic> data) async {
    final success = await _service.updateRole(id, data);
    if (success) await loadAll(forceRefresh: true);
    return success;
  }
}

final personnelProvider = StateNotifierProvider<PersonnelNotifier, PersonnelState>((ref) {
  return PersonnelNotifier();
});
