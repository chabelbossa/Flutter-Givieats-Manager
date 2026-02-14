import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/dashboard_service.dart';

class DashboardState {
  final DashboardStats? stats;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? randomFeedback;
  final Map<String, dynamic>? randomComment;

  const DashboardState({
    this.stats,
    this.isLoading = false,
    this.error,
    this.randomFeedback,
    this.randomComment,
  });

  DashboardState copyWith({
    DashboardStats? stats,
    bool? isLoading,
    String? error,
    Map<String, dynamic>? randomFeedback,
    Map<String, dynamic>? randomComment,
  }) {
    return DashboardState(
      stats: stats ?? this.stats,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      randomFeedback: randomFeedback ?? this.randomFeedback,
      randomComment: randomComment ?? this.randomComment,
    );
  }
}

class DashboardNotifier extends StateNotifier<DashboardState> {
  final DashboardService _service = DashboardService();
  DateTime? _lastLoadTime;
  String? _lastDateDebut;
  String? _lastDateFin;

  DashboardNotifier() : super(const DashboardState());

  Future<void> loadDashboard({String? dateDebut, String? dateFin, bool forceRefresh = false}) async {
    if (!forceRefresh && _lastLoadTime != null && state.stats != null &&
        dateDebut == _lastDateDebut && dateFin == _lastDateFin &&
        DateTime.now().difference(_lastLoadTime!).inSeconds < 60) {
      return;
    }
    state = state.copyWith(isLoading: true, error: null);
    _lastDateDebut = dateDebut;
    _lastDateFin = dateFin;
    try {
      final results = await Future.wait([
        _service.fetchStats(dateDebut: dateDebut, dateFin: dateFin).timeout(const Duration(seconds: 15), onTimeout: () => null),
        _service.fetchRandomFeedback().timeout(const Duration(seconds: 10), onTimeout: () => null),
        _service.fetchRandomComment().timeout(const Duration(seconds: 10), onTimeout: () => null),
      ]);

      final newStats = results[0] as DashboardStats?;
      _lastLoadTime = DateTime.now();
      state = DashboardState(
        stats: newStats ?? state.stats ?? DashboardStats(),
        isLoading: false,
        randomFeedback: results[1] as Map<String, dynamic>? ?? state.randomFeedback,
        randomComment: results[2] as Map<String, dynamic>? ?? state.randomComment,
      );
    } catch (e) {
      state = DashboardState(
        stats: state.stats ?? DashboardStats(),
        isLoading: false,
        error: e.toString(),
        randomFeedback: state.randomFeedback,
        randomComment: state.randomComment,
      );
    }
  }

  Future<void> refreshStats({String? dateDebut, String? dateFin}) async {
    final stats = await _service.fetchStats(dateDebut: dateDebut, dateFin: dateFin);
    if (stats != null) {
      state = state.copyWith(stats: stats);
    }
  }
}

final dashboardProvider = StateNotifierProvider<DashboardNotifier, DashboardState>((ref) {
  return DashboardNotifier();
});
