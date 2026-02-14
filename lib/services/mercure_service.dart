import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../config/constants.dart';
import '../models/order.dart';
import 'storage_service.dart';
import 'sse_client_stub.dart'
    if (dart.library.io) 'sse_client_io.dart'
    if (dart.library.html) 'sse_client_web.dart';

enum NotificationType { newOrder, cancelledOrder }

class MercureEvent {
  final Order order;
  final NotificationType type;
  final DateTime timestamp;

  MercureEvent({required this.order, required this.type, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();
}

class MercureService {
  static final MercureService _instance = MercureService._internal();
  factory MercureService() => _instance;
  MercureService._internal();

  final StorageService _storage = StorageService();
  StreamController<MercureEvent>? _eventController;
  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _isConnected = false;
  Timer? _pollingTimer;

  Stream<MercureEvent> get events {
    _eventController ??= StreamController<MercureEvent>.broadcast();
    return _eventController!.stream;
  }

  bool get isConnected => _isConnected;

  StreamSubscription? _sseSubscription;

  Future<void> connect({String? restaurantId}) async {
    final token = await _storage.getToken();
    if (token == null) return;

    final restId = restaurantId ?? await _storage.getRestaurantId();

    disconnect();

    try {
      final topics = <String>[
        '/commandes/{id}',
        '/orders/{id}',
        if (restId != null) '/restaurants/$restId/commandes/{id}',
        if (restId != null) '/restaurants/$restId',
      ];
      final topicParams = topics.map((t) => 'topic=${Uri.encodeComponent(t)}').join('&');
      final url = '${ApiConstants.mercureUrl}?$topicParams';

      final stream = createSseStream(url, token);

      _isConnected = true;
      _reconnectAttempts = 0;
      debugPrint('[Mercure] Connected to SSE hub (${kIsWeb ? "web" : "native"})');

      _sseSubscription = stream.listen(
        (rawData) {
          final event = parseEvent(rawData);
          if (event != null) {
            _eventController?.add(event);
          }
        },
        onError: (error) {
          debugPrint('[Mercure] SSE error: $error');
          _isConnected = false;
          _scheduleReconnect();
        },
        onDone: () {
          debugPrint('[Mercure] SSE stream closed');
          _isConnected = false;
          _scheduleReconnect();
        },
        cancelOnError: false,
      );
    } catch (e) {
      debugPrint('[Mercure] Connection failed: $e');
      _isConnected = false;
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    final delay = Duration(
      seconds: min(30, ApiConstants.sseReconnectDelay.inSeconds * pow(2, _reconnectAttempts).toInt()),
    );
    _reconnectAttempts++;
    debugPrint('[Mercure] Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempts)');
    _reconnectTimer = Timer(delay, connect);
  }

  MercureEvent? parseEvent(String rawData) {
    try {
      final data = jsonDecode(rawData);
      final eventType = data['type'] ?? data['eventType'] ?? '';
      final orderData = data['order'] ?? data['commande'] ?? data;

      NotificationType type;
      if (eventType == 'cancel' || eventType == 'cancelled' || eventType == 'annulation') {
        type = NotificationType.cancelledOrder;
      } else {
        type = NotificationType.newOrder;
      }

      return MercureEvent(
        order: Order.fromJson(orderData),
        type: type,
      );
    } catch (e) {
      debugPrint('[Mercure] Failed to parse event: $e');
      return null;
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _sseSubscription?.cancel();
    _sseSubscription = null;
    _pollingTimer?.cancel();
    _pollingTimer = null;
    _isConnected = false;
    debugPrint('[Mercure] Disconnected');
  }

  void dispose() {
    disconnect();
    _eventController?.close();
    _eventController = null;
  }
}
