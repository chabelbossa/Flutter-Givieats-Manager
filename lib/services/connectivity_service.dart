import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import '../config/env.dart';

enum NetworkStatus { online, offline, checking }

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  final _statusController = StreamController<NetworkStatus>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  NetworkStatus _currentStatus = NetworkStatus.checking;
  Timer? _periodicCheck;

  NetworkStatus get currentStatus => _currentStatus;
  bool get isOnline => _currentStatus == NetworkStatus.online;
  Stream<NetworkStatus> get statusStream => _statusController.stream;

  Future<void> init() async {
    final results = await _connectivity.checkConnectivity();
    await _updateStatus(results);

    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _updateStatus(results);
    });

    _periodicCheck = Timer.periodic(const Duration(seconds: 30), (_) {
      _verifyConnection();
    });
  }

  Future<void> _updateStatus(List<ConnectivityResult> results) async {
    if (results.contains(ConnectivityResult.none)) {
      _setStatus(NetworkStatus.offline);
      return;
    }
    await _verifyConnection();
  }

  Future<void> _verifyConnection() async {
    if (kIsWeb) {
      _setStatus(NetworkStatus.online);
      return;
    }
    try {
      final domain = Env.isProd ? 'admin.giveats.fr' : 'demo.admin.giveats.fr';
      final result = await InternetAddress.lookup(domain)
          .timeout(const Duration(seconds: 5));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        _setStatus(NetworkStatus.online);
      } else {
        _setStatus(NetworkStatus.offline);
      }
    } on SocketException catch (_) {
      _setStatus(NetworkStatus.offline);
    } on TimeoutException catch (_) {
      _setStatus(NetworkStatus.offline);
    } catch (_) {
      _setStatus(NetworkStatus.offline);
    }
  }

  void _setStatus(NetworkStatus status) {
    if (_currentStatus != status) {
      final wasOffline = _currentStatus == NetworkStatus.offline;
      _currentStatus = status;
      _statusController.add(status);
      debugPrint('[Connectivity] Status changed: $status');
      if (wasOffline && status == NetworkStatus.online) {
        debugPrint('[Connectivity] Back online - triggering retry queue');
      }
    }
  }

  Future<bool> checkNow() async {
    await _verifyConnection();
    return isOnline;
  }

  void dispose() {
    _subscription?.cancel();
    _periodicCheck?.cancel();
    _statusController.close();
  }
}
