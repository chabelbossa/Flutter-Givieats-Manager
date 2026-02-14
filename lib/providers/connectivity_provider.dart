import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connectivity_service.dart';

class ConnectivityState {
  final NetworkStatus status;
  final DateTime? lastOnlineAt;
  final int retryQueueCount;

  const ConnectivityState({
    this.status = NetworkStatus.checking,
    this.lastOnlineAt,
    this.retryQueueCount = 0,
  });

  bool get isOnline => status == NetworkStatus.online;
  bool get isOffline => status == NetworkStatus.offline;

  ConnectivityState copyWith({
    NetworkStatus? status,
    DateTime? lastOnlineAt,
    int? retryQueueCount,
  }) {
    return ConnectivityState(
      status: status ?? this.status,
      lastOnlineAt: lastOnlineAt ?? this.lastOnlineAt,
      retryQueueCount: retryQueueCount ?? this.retryQueueCount,
    );
  }
}

class ConnectivityNotifier extends StateNotifier<ConnectivityState> {
  final ConnectivityService _service = ConnectivityService();
  StreamSubscription<NetworkStatus>? _subscription;
  final List<_RetryAction> _retryQueue = [];

  ConnectivityNotifier() : super(const ConnectivityState()) {
    _init();
  }

  Future<void> _init() async {
    await _service.init();
    state = state.copyWith(
      status: _service.currentStatus,
      lastOnlineAt: _service.isOnline ? DateTime.now() : null,
    );

    _subscription = _service.statusStream.listen((status) {
      state = state.copyWith(
        status: status,
        lastOnlineAt: status == NetworkStatus.online ? DateTime.now() : state.lastOnlineAt,
      );

      if (status == NetworkStatus.online && _retryQueue.isNotEmpty) {
        _processRetryQueue();
      }
    });
  }

  void enqueueRetry({
    required String actionId,
    required String label,
    required Future<bool> Function() action,
  }) {
    _retryQueue.removeWhere((a) => a.actionId == actionId);
    _retryQueue.add(_RetryAction(actionId: actionId, label: label, action: action));
    state = state.copyWith(retryQueueCount: _retryQueue.length);

    if (_service.isOnline) {
      _processRetryQueue();
    }
  }

  Future<void> _processRetryQueue() async {
    final queue = List<_RetryAction>.from(_retryQueue);
    for (final item in queue) {
      item.attempts++;
      try {
        final success = await item.action();
        if (success) {
          _retryQueue.removeWhere((a) => a.actionId == item.actionId);
        } else if (item.isExpired) {
          _retryQueue.removeWhere((a) => a.actionId == item.actionId);
        }
      } catch (_) {
        if (item.isExpired) {
          _retryQueue.removeWhere((a) => a.actionId == item.actionId);
        }
      }
    }
    state = state.copyWith(retryQueueCount: _retryQueue.length);
  }

  Future<void> retryNow() async {
    if (_retryQueue.isNotEmpty) {
      await _processRetryQueue();
    }
  }

  void clearQueue() {
    _retryQueue.clear();
    state = state.copyWith(retryQueueCount: 0);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

class _RetryAction {
  final String actionId;
  final String label;
  final Future<bool> Function() action;
  int attempts = 0;
  static const int maxAttempts = 3;

  _RetryAction({required this.actionId, required this.label, required this.action});

  bool get isExpired => attempts >= maxAttempts;
}

final connectivityProvider = StateNotifierProvider<ConnectivityNotifier, ConnectivityState>((ref) {
  return ConnectivityNotifier();
});
