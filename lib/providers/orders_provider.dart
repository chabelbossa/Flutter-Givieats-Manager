import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/translations.dart';
import '../models/order.dart';
import '../services/connectivity_service.dart';
import '../services/orders_service.dart';
import '../services/mercure_service.dart';
import '../services/notification_service.dart';

class OrdersState {
  final List<Order> orders;
  final bool isLoading;
  final String? error;
  final String selectedType;
  final String selectedStatus;
  final Order? selectedOrder;
  final int currentPage;
  final bool hasMorePages;

  const OrdersState({
    this.orders = const [],
    this.isLoading = false,
    this.error,
    this.selectedType = 'livraison',
    this.selectedStatus = 'upcoming',
    this.selectedOrder,
    this.currentPage = 1,
    this.hasMorePages = true,
  });

  List<Order> get filteredOrders {
    return orders.where((order) {
      final typeMatch = order.matchesTypeFilter(selectedType);
      final statusMatch = order.matchesStatusFilter(selectedStatus);
      return typeMatch && statusMatch;
    }).toList();
  }

  OrdersState copyWith({
    List<Order>? orders,
    bool? isLoading,
    String? error,
    String? selectedType,
    String? selectedStatus,
    Order? selectedOrder,
    int? currentPage,
    bool? hasMorePages,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      selectedType: selectedType ?? this.selectedType,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedOrder: selectedOrder ?? this.selectedOrder,
      currentPage: currentPage ?? this.currentPage,
      hasMorePages: hasMorePages ?? this.hasMorePages,
    );
  }
}

typedef RetryCallback = void Function({
  required String actionId,
  required String label,
  required Future<bool> Function() action,
});

class OrdersNotifier extends StateNotifier<OrdersState> {
  final OrdersService _service = OrdersService();
  final MercureService _mercure = MercureService();
  final NotificationService _notifications = NotificationService();
  final ConnectivityService _connectivity = ConnectivityService();
  StreamSubscription<MercureEvent>? _mercureSubscription;
  DateTime? _lastLoadTime;
  RetryCallback? _retryCallback;

  final _eventStreamController = StreamController<MercureEvent>.broadcast();
  Stream<MercureEvent> get mercureEvents => _eventStreamController.stream;

  void setRetryCallback(RetryCallback callback) {
    _retryCallback = callback;
  }

  void _enqueueIfOffline(String actionId, String label, Future<bool> Function() action) {
    if (!_connectivity.isOnline && _retryCallback != null) {
      _retryCallback!(actionId: actionId, label: label, action: action);
    }
  }

  Timer? _pollingTimer;

  OrdersNotifier() : super(const OrdersState()) {
    _connectivity.init();
    _initMercure();
    _initNotifications();
    _startPollingFallback();
  }

  Future<void> _initNotifications() async {
    await _notifications.init();
    await _notifications.requestPermission();
  }

  void _initMercure() {
    _mercureSubscription = _mercure.events.listen((event) {
      _handleMercureEvent(event);
    });
  }

  void _startPollingFallback() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!_mercure.isConnected && _connectivity.isOnline) {
        debugPrint('[Orders] Mercure disconnected, polling for updates');
        loadOrders(forceRefresh: true);
      }
    });
  }

  void _handleMercureEvent(MercureEvent event) {
    final currentOrders = List<Order>.from(state.orders);
    final index = currentOrders.indexWhere((o) => o.id == event.order.id || o.apiId == event.order.apiId);

    if (event.type == NotificationType.newOrder) {
      if (index >= 0) {
        currentOrders[index] = event.order;
      } else {
        currentOrders.insert(0, event.order);
      }
    } else if (event.type == NotificationType.cancelledOrder) {
      if (index >= 0) {
        currentOrders[index] = event.order;
      } else {
        currentOrders.insert(0, event.order);
      }
    }

    state = state.copyWith(orders: currentOrders);
    _notifications.handleMercureEvent(event);
    _eventStreamController.add(event);
  }

  static const int _pageSize = 30;

  Future<void> loadOrders({Map<String, dynamic>? filters, bool loadMore = false, bool forceRefresh = false}) async {
    if (state.isLoading) return;
    if (!loadMore && !forceRefresh && _lastLoadTime != null && state.orders.isNotEmpty &&
        DateTime.now().difference(_lastLoadTime!).inSeconds < 30) {
      return;
    }
    final page = loadMore ? state.currentPage + 1 : 1;
    if (loadMore && !state.hasMorePages) return;
    state = state.copyWith(
      isLoading: true,
      error: null,
      currentPage: loadMore ? state.currentPage : 1,
      hasMorePages: loadMore ? state.hasMorePages : true,
    );
    try {
      final orders = await _service.fetchOrders(page: page, itemsPerPage: _pageSize, filters: filters);
      List<Order> allOrders;
      if (loadMore) {
        final existingIds = state.orders.map((o) => o.id).toSet();
        final existingApiIds = state.orders.where((o) => o.apiId != null).map((o) => o.apiId!).toSet();
        final newOnly = orders.where((o) =>
          !existingIds.contains(o.id) &&
          (o.apiId == null || !existingApiIds.contains(o.apiId))
        ).toList();
        allOrders = [...state.orders, ...newOnly];
      } else {
        allOrders = orders;
      }
      _lastLoadTime = DateTime.now();
      state = state.copyWith(
        orders: allOrders,
        isLoading: false,
        currentPage: page,
        hasMorePages: orders.length >= _pageSize,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMoreOrders() async {
    if (state.hasMorePages && !state.isLoading) {
      await loadOrders(loadMore: true);
    }
  }

  Future<void> refreshOrders() async {
    await loadOrders(forceRefresh: true);
  }

  Future<Order?> loadOrderDetail(String id) async {
    try {
      final order = await _service.fetchOrder(id);
      state = state.copyWith(selectedOrder: order);
      return order;
    } catch (_) {
      return null;
    }
  }

  void setSelectedType(String type) {
    state = state.copyWith(selectedType: type);
  }

  void setSelectedStatus(String status) {
    state = state.copyWith(selectedStatus: status);
  }

  void selectOrder(Order? order) {
    state = state.copyWith(selectedOrder: order);
  }

  Future<bool> acceptOrder(String id) async {
    try {
      await _service.acceptOrder(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('accept_$id', 'Accept #$id', () => acceptOrder(id));
      state = state.copyWith(error: '${AppTranslations.get('error_accept_failed')}: $e');
      return false;
    }
  }

  Future<bool> refuseOrder(String id, {String? reason}) async {
    try {
      await _service.refuseOrder(id, reason: reason);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('refuse_$id', 'Refuse #$id', () => refuseOrder(id, reason: reason));
      state = state.copyWith(error: '${AppTranslations.get('error_refuse_failed')}: $e');
      return false;
    }
  }

  Future<bool> startPreparation(String id) async {
    try {
      await _service.startPreparation(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('prep_$id', 'Prepare #$id', () => startPreparation(id));
      state = state.copyWith(error: '${AppTranslations.get('error_prep_failed')}: $e');
      return false;
    }
  }

  Future<bool> markReady(String id) async {
    try {
      await _service.markReady(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('ready_$id', 'Ready #$id', () => markReady(id));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> startDelivery(String id) async {
    try {
      await _service.startDelivery(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('delivery_$id', 'Deliver #$id', () => startDelivery(id));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> markDelivered(String id) async {
    try {
      await _service.markDelivered(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('delivered_$id', 'Delivered #$id', () => markDelivered(id));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> markConsumed(String id) async {
    try {
      await _service.markConsumed(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('consumed_$id', 'Consumed #$id', () => markConsumed(id));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> cancelOrder(String id) async {
    try {
      await _service.cancelOrder(id);
      await refreshOrders();
      return true;
    } catch (e) {
      state = state.copyWith(error: '${AppTranslations.get('error_cancel_failed')}: $e');
      return false;
    }
  }

  Future<bool> startService(String id) async {
    try {
      await _service.startService(id);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('service_$id', 'Service #$id', () => startService(id));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> endOrExtendService(String id, {required String action}) async {
    try {
      await _service.endOrExtendService(id, action: action);
      await refreshOrders();
      return true;
    } catch (e) {
      _enqueueIfOffline('extend_$id', 'Extend #$id', () => endOrExtendService(id, action: action));
      state = state.copyWith(error: '${AppTranslations.get('error_action_failed')}: $e');
      return false;
    }
  }

  Future<bool> assignTable(String orderId, String tableNumber, {int? convives}) async {
    try {
      final data = <String, dynamic>{'tableNumber': tableNumber};
      if (convives != null) data['nombrePersonnes'] = convives;
      await _service.updateOrder(orderId, data);
      final currentOrders = List<Order>.from(state.orders);
      final idx = currentOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        currentOrders[idx] = currentOrders[idx].copyWith(
          tableNumber: tableNumber,
          nombrePersonnes: convives,
        );
        state = state.copyWith(orders: currentOrders);
      }
      return true;
    } catch (e) {
      state = state.copyWith(error: '${AppTranslations.get('error_assign_failed')}: $e');
      return false;
    }
  }

  void updateOrderLocally(String orderId, Order Function(Order) updater) {
    final currentOrders = List<Order>.from(state.orders);
    final idx = currentOrders.indexWhere((o) => o.id == orderId);
    if (idx >= 0) {
      currentOrders[idx] = updater(currentOrders[idx]);
      state = state.copyWith(orders: currentOrders);
    }
  }

  void connectMercure() {
    _mercure.connect();
  }

  void disconnectMercure() {
    _mercure.disconnect();
  }

  @override
  void dispose() {
    _mercureSubscription?.cancel();
    _pollingTimer?.cancel();
    _eventStreamController.close();
    super.dispose();
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, OrdersState>((ref) {
  return OrdersNotifier();
});
