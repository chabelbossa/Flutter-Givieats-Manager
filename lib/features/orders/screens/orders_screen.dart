import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../config/translations.dart';
import '../../../config/theme.dart';
import '../../../core/responsive.dart';
import '../../../models/order.dart';
import '../../../providers/orders_provider.dart';
import '../../../providers/restaurant_provider.dart';
import '../../../services/mercure_service.dart';
import '../widgets/order_card.dart';
import '../widgets/order_type_tabs.dart';
import '../widgets/status_tabs.dart';
import '../widgets/order_modal.dart';
import '../widgets/completed_order_modal.dart';
import '../widgets/notification_popup.dart';
import '../widgets/floating_pause_button.dart';
import '../widgets/export_popup.dart';
import '../../../providers/session_filters_provider.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  final String? initialType;
  final String? initialDate;
  final String? initialTime;

  const OrdersScreen({
    super.key,
    this.initialType,
    this.initialDate,
    this.initialTime,
  });

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  final _scrollController = ScrollController();

  late String _dateFilter;
  late String _timeFilter;
  late String _searchQuery;
  late String _subStatusFilter;
  final Map<String, bool> _pauseStates = {'livraison': false, 'a_emporter': false, 'reservation': false};
  bool _showExport = false;
  List<Map<String, dynamic>> _notifications = [];
  int _notifIdCounter = 0;
  DateTime? _customDate;
  StreamSubscription<MercureEvent>? _mercureSub;

  @override
  void initState() {
    super.initState();
    final sf = ref.read(sessionFiltersProvider);
    _dateFilter = sf.orderDateFilter;
    _timeFilter = sf.orderTimeFilter;
    _searchQuery = sf.orderSearchQuery;
    _subStatusFilter = sf.orderSubStatusFilter;
    _customDate = sf.orderCustomDate;
    _scrollController.addListener(_onScroll);
    if (widget.initialType != null) {
      Future.microtask(() => ref.read(ordersProvider.notifier).setSelectedType(widget.initialType!));
    }
    if (widget.initialDate != null) {
      _dateFilter = 'custom';
      _customDate = DateTime.tryParse(widget.initialDate!);
      ref.read(sessionFiltersProvider.notifier).setOrderDateFilter('custom');
      ref.read(sessionFiltersProvider.notifier).setOrderCustomDate(_customDate);
    }
    if (widget.initialTime != null) {
      final time = widget.initialTime!.replaceAll(':', '');
      if (time.length == 4) {
        _timeFilter = 'slot_$time';
        ref.read(sessionFiltersProvider.notifier).setOrderTimeFilter(_timeFilter);
      }
    }
    Future.microtask(() {
      ref.read(ordersProvider.notifier).loadOrders();
      ref.read(ordersProvider.notifier).connectMercure();
      ref.read(restaurantProvider.notifier).loadRestaurant();
      _mercureSub = ref.read(ordersProvider.notifier).mercureEvents.listen((event) {
        if (!mounted) return;
        final order = event.order;
        final orderType = order.type.toLowerCase();
        bool isPausedForType = false;
        if (orderType == 'livraison' || orderType == 'delivery') {
          isPausedForType = _pauseStates['livraison'] ?? false;
        } else if (orderType == 'à emporter' || orderType == 'a_emporter' || orderType == 'takeaway') {
          isPausedForType = _pauseStates['a_emporter'] ?? false;
        } else if (orderType == 'réservation' || orderType == 'reservation' || orderType == 'sur_place') {
          isPausedForType = _pauseStates['reservation'] ?? false;
        }
        if (isPausedForType) return;
        final notifType = event.type == NotificationType.cancelledOrder ? 'cancel' : 'new';
        _pushNotification(order, notifType: notifType);
      });
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(ordersProvider.notifier).loadMoreOrders();
    }
  }

  @override
  void dispose() {
    _mercureSub?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  static const _graceMinutes = 120;

  bool _isServiceLate(Order o) {
    final ds = o.dateService ?? o.reservationPour;
    if (ds == null) return false;
    return ds.isBefore(DateTime.now());
  }

  bool _isServiceFullyExpired(Order o) {
    final ds = o.dateService ?? o.reservationPour;
    if (ds == null) return false;
    return ds.add(const Duration(minutes: _graceMinutes)).isBefore(DateTime.now());
  }

  bool _matchUpcoming(Order o) {
    final etat = o.etat.toLowerCase();
    final ef = (o.etatFacture ?? '').toLowerCase();
    
    if (ef.contains('annul')) {
      if (_isServiceFullyExpired(o)) return false;
      return true;
    }
    
    if (!etat.contains('nouvelle')) return false;
    if (_isServiceFullyExpired(o)) return false;
    return true;
  }

  bool _matchPending(Order o) {
    final etat = o.etat.toLowerCase();
    final ef = (o.etatFacture ?? '').toLowerCase();
    if (ef.contains('annul') && !etat.contains('traité')) {
      if (_isServiceFullyExpired(o) || etat.contains('nouvelle')) return false;
      return true;
    }
    if (_isServiceFullyExpired(o) && etat.contains('nouvelle')) return false;
    return etat.contains('en attente de préparation') ||
        etat.contains('traiter');
  }

  bool _matchService(Order o) {
    final etat = o.etat.toLowerCase();
    final ss = o.serviceStatus;
    if (_isServiceFullyExpired(o) && etat.contains('nouvelle')) return false;
    return etat.contains('cours de service') ||
        etat.contains('en cuisine') ||
        etat.contains('en préparation') ||
        etat.contains('prêt') ||
        (ss != null && ss.isNotEmpty && !etat.contains('traité') && !etat.contains('nouvelle'));
  }

  bool _matchCompleted(Order o) {
    final etat = o.etat.toLowerCase();
    final etatReel = (o.etatReel ?? '').toLowerCase();
    final ds = o.deliveryStatus;
    final ef = (o.etatFacture ?? '').toLowerCase();
    if (etat.contains('nouvelle') && _isServiceFullyExpired(o)) return true;
    if (ef.contains('annul')) return true;
    return etat.contains('traité') ||
        etatReel.contains('servi au') ||
        etatReel.contains('clôturé') ||
        etatReel.contains('livré') ||
        etatReel.contains('annul') ||
        etatReel.contains('refus') ||
        (ds != null && ds.isNotEmpty);
  }

  bool Function(Order) _getColumnMatcher(String column) {
    switch (column) {
      case 'upcoming':
        return _matchUpcoming;
      case 'pending':
        return _matchPending;
      case 'service':
        return _matchService;
      case 'completed':
        return _matchCompleted;
      default:
        return _matchUpcoming;
    }
  }

  bool _matchType(Order o, String typeFilter) => o.matchesTypeFilter(typeFilter);

  int _getActionPriority(Order o) {
    final etat = o.etat.toLowerCase();
    final ef = (o.etatFacture ?? '').toLowerCase();
    final isCancelled = ef.contains('annul') && !etat.contains('traité');
    final isExpired = _isServiceFullyExpired(o) && etat.contains('nouvelle');
    if (isExpired || isCancelled) return 10;
    if (o.emergency) return 0;
    if (_isServiceLate(o) && etat.contains('nouvelle')) return 1;
    if (etat.contains('nouvelle')) return 2;
    if (etat.contains('en attente de préparation')) return 3;
    if (etat.contains('traiter')) return 4;
    return 5;
  }

  List<Order> _sortOrders(List<Order> orders) {
    final sorted = List<Order>.from(orders);
    sorted.sort((a, b) {
      final aPriority = _getActionPriority(a);
      final bPriority = _getActionPriority(b);
      if (aPriority != bPriority) return aPriority.compareTo(bPriority);

      final aService = a.reservationPour ?? a.date;
      final bService = b.reservationPour ?? b.date;
      final serviceCompare = aService.compareTo(bService);
      if (serviceCompare != 0) return serviceCompare;

      return a.date.compareTo(b.date);
    });
    return sorted;
  }

  String _getModalAction(Order order) {
    final etat = order.etat.toLowerCase();
    final type = order.type.toLowerCase();
    final isDelivery = type.contains('livraison');
    final isTakeaway = type.contains('emporter');
    final isReservation =
        type.contains('réservation') || type.contains('reservation');
    final etatReel = (order.etatReel ?? '').toLowerCase();
    final ef = (order.etatFacture ?? '').toLowerCase();
    final ss = order.serviceStatus;

    if (etat.contains('en attente de préparation')) {
      return 'waiting_prep';
    }

    if (etatReel.contains('servi au') ||
        etatReel.contains('clôturé') ||
        etatReel.contains('récupéré') ||
        etatReel.contains('livré') ||
        etat.contains('traité')) {
      return 'completed';
    }

    if (etatReel.contains('annul') || etatReel.contains('refus')) {
      return 'archive';
    }

    if (ef.contains('annul') && !etat.contains('traité')) {
      return 'cancel';
    }

    if (etat.contains('nouvelle') && _isServiceFullyExpired(order)) {
      return 'archive';
    }

    if (etat.contains('nouvelle')) {
      return isReservation ? 'accept_reservation' : 'accept';
    }

    if (etat.contains('service') || etat.contains('prêt') ||
        etat.contains('en cuisine') || etat.contains('en préparation') ||
        (ss != null && ss.isNotEmpty)) {
      if (isTakeaway && ss != null && ss.isNotEmpty) {
        if (ss == 'en_preparation') return 'takeaway_prep';
        if (ss == 'pret_a_recuperer') return 'takeaway_ready';
        return 'ready';
      }
      if (isDelivery && ss != null && ss.isNotEmpty) {
        if (ss == 'en_cuisine') return 'delivery_ready';
        if (ss == 'attente_livreur') return 'delivery_handoff';
        if (ss == 'en_livraison') return 'delivery_tracking';
        return 'ready';
      }
      if (isReservation && ss != null && ss.isNotEmpty) {
        if (ss == 'service_demarre') return 'reservation_active_service';
        return 'reservation_service';
      }
      return 'ready';
    }

    if (etat.contains('traiter') || etat.contains('préparation')) {
      return 'preparation';
    }

    return 'accept';
  }

  List<Order> _applySubStatusFilter(
      List<Order> orders, String activeTab, String subStatus) {
    if (subStatus == 'all') return orders;

    return orders.where((o) {
      if (activeTab == 'service') {
        final ss = o.serviceStatus ?? '';
        if (subStatus == 'en_cuisine') {
          return ss == 'en_cuisine' || ss == 'en_preparation';
        }
        if (subStatus == 'en_service') return ss == 'en_service';
        if (subStatus == 'service_demarre') return ss == 'service_demarre';
        if (subStatus == 'attente_livreur') return ss == 'attente_livreur';
        if (subStatus == 'en_livraison') return ss == 'en_livraison';
        if (subStatus == 'pret_a_recuperer') return ss == 'pret_a_recuperer';
        return true;
      }
      if (activeTab == 'completed') {
        final ef = (o.etatFacture ?? '').toLowerCase();
        final er = (o.etatReel ?? '').toLowerCase();
        final etat = o.etat.toLowerCase();
        final isExpiredNouvelle = etat.contains('nouvelle') && _isServiceFullyExpired(o);
        if (subStatus == 'annulee') {
          return ef.contains('annul') || er.contains('annul');
        }
        if (subStatus == 'livree') {
          return er.contains('livr') ||
              er.contains('servi') ||
              er.contains('clôturé');
        }
        if (subStatus == 'refusee') return er.contains('refus') || isExpiredNouvelle;
        return true;
      }
      if (activeTab == 'pending') {
        if (subStatus == 'urgente') return o.emergency == true;
        if (subStatus == 'standard') return !o.emergency;
        return true;
      }
      final ef = (o.etatFacture ?? '').toLowerCase();
      if (subStatus == 'en_attente_acceptation') {
        return o.etat.toLowerCase().contains('nouvelle');
      }
      if (subStatus == 'en_attente_preparation') {
        return o.etat.toLowerCase().contains('en attente de préparation');
      }
      if (subStatus == 'annule') return ef.contains('annul');
      return true;
    }).toList();
  }

  List<Order> _applyDateFilter(List<Order> orders, String dateFilter) {
    if (dateFilter == 'all') return orders;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);

    if (dateFilter == 'custom' && _customDate != null) {
      return orders.where((o) {
        return o.date.year == _customDate!.year &&
            o.date.month == _customDate!.month &&
            o.date.day == _customDate!.day;
      }).toList();
    }

    return orders.where((o) {
      final orderDate = DateTime(o.date.year, o.date.month, o.date.day);
      final diffDays = orderDate.difference(todayStart).inDays;
      if (dateFilter == 'aujourd_hui') return diffDays == 0;
      if (dateFilter == 'demain') return diffDays == 1;
      if (dateFilter == 'apres_demain') return diffDays == 2;
      if (dateFilter == 'cette_semaine') return diffDays >= 0 && diffDays <= 6;
      if (dateFilter == 'ce_mois') return diffDays >= 0 && diffDays <= 30;
      if (dateFilter == '3_mois') return diffDays >= 0 && diffDays <= 90;
      return true;
    }).toList();
  }

  List<Order> _applyTimeFilter(List<Order> orders, String timeFilter) {
    if (timeFilter == 'all') return orders;

    if (timeFilter == 'maintenant') {
      final now = DateTime.now();
      final nowMins = now.hour * 60 + now.minute;
      return orders.where((o) {
        final mins = o.date.hour * 60 + o.date.minute;
        return (mins - nowMins).abs() <= 30;
      }).toList();
    }

    if (timeFilter.startsWith('slot_')) {
      final time = timeFilter.replaceFirst('slot_', '');
      final h = int.tryParse(time.substring(0, 2)) ?? 0;
      final m = int.tryParse(time.substring(2, 4)) ?? 0;
      final slotStart = h * 60 + m;
      final slotEnd = slotStart + 30;
      return orders.where((o) {
        final mins = o.date.hour * 60 + o.date.minute;
        return mins >= slotStart && mins < slotEnd;
      }).toList();
    }

    return orders.where((o) {
      final mins = o.date.hour * 60 + o.date.minute;
      if (timeFilter == 'petit_dejeuner') return mins >= 540 && mins < 660;
      if (timeFilter == 'dejeuner') return mins >= 660 && mins < 960;
      if (timeFilter == 'happy_hour') return mins >= 960 && mins < 1080;
      if (timeFilter == 'diner') return mins >= 1080 && mins <= 1290;
      return true;
    }).toList();
  }

  List<Order> _applySearchFilter(List<Order> orders, String query) {
    if (query.trim().isEmpty) return orders;
    final q = query.toLowerCase().trim();
    return orders.where((o) {
      return o.client.toLowerCase().contains(q) ||
          o.id.toLowerCase().contains(q) ||
          o.numeroCommande.toLowerCase().contains(q) ||
          o.telephone.contains(q);
    }).toList();
  }

  void _pushNotification(Order order, {String notifType = 'new'}) {
    setState(() {
      _notifIdCounter++;
      _notifications = [
        ..._notifications,
        {
          'id': 'notif-$_notifIdCounter',
          'order': order,
          'notifType': notifType,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
        },
      ];
    });
  }

  void _dismissNotification(String notifId) {
    setState(() {
      _notifications =
          _notifications.where((n) => n['id'] != notifId).toList();
    });
  }

  void _handleOrderClick(BuildContext context, Order order) {
    final action = _getModalAction(order);

    if (action == 'completed') {
      _showCompletedOrderModal(context, order);
    } else {
      _showOrderModal(context, order, action);
    }
  }

  void _showOrderModal(BuildContext context, Order order, String action) {
    final allOrders = ref.read(ordersProvider).orders;
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 900,
            maxHeight: MediaQuery.of(context).size.height * 0.94,
          ),
          child: OrderModal(
            order: order,
            modalAction: action,
            allOrders: allOrders,
            onSwitchOrder: (memberOrder) {
              Navigator.pop(ctx);
              final freshOrder = allOrders.firstWhere(
                (o) => o.id == memberOrder.id,
                orElse: () => memberOrder,
              );
              final newAction = _getModalAction(freshOrder);
              Future.microtask(
                  () => _showOrderModal(context, freshOrder, newAction));
            },
            onOpenPlanForAssign: (orderToAssign) {
              Navigator.pop(ctx);
              _openFloorPlanForAssign(context, orderToAssign);
            },
            onClose: () => Navigator.pop(ctx),
          ),
        ),
      ),
    );
  }

  void _showCompletedOrderModal(BuildContext context, Order order) {
    final allOrders = ref.read(ordersProvider).orders;
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 520,
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          child: CompletedOrderModal(
            order: order,
            allOrders: allOrders,
            onSwitchOrder: (memberOrder) {
              Navigator.pop(ctx);
              Future.microtask(
                  () => _showCompletedOrderModal(context, memberOrder));
            },
            onClose: () => Navigator.pop(ctx),
          ),
        ),
      ),
    );
  }

  DateTime? _resolveDateFilter(String filter) {
    final today = DateTime.now();
    if (filter == 'aujourd_hui') return DateTime(today.year, today.month, today.day);
    if (filter == 'demain') return DateTime(today.year, today.month, today.day + 1);
    if (filter == 'apres_demain') return DateTime(today.year, today.month, today.day + 2);
    return null;
  }

  String? _resolveTimeFilter(String filter) {
    if (filter == 'petit_dejeuner') return AppTranslations.get('breakfast');
    if (filter == 'dejeuner') return AppTranslations.get('lunch');
    if (filter == 'happy_hour') return 'Happy Hour';
    if (filter == 'diner') return AppTranslations.get('dinner');
    return null;
  }

  void _openFloorPlanForAssign(BuildContext context, Order order) {
    final params = <String, String>{
      'assignMode': 'true',
      'assignOrderId': order.id,
      'assignClient': order.client,
    };
    if (order.nombrePersonnes != null) {
      params['assignConvives'] = order.nombrePersonnes.toString();
    }
    final resolvedDate = _resolveDateFilter(_dateFilter);
    if (resolvedDate != null) {
      params['date'] = resolvedDate.toIso8601String();
    } else if (order.dateSaisie != null) {
      params['date'] = order.dateSaisie!.toIso8601String();
    }
    final resolvedService = _resolveTimeFilter(_timeFilter);
    if (resolvedService != null) params['time'] = resolvedService;
    context.go(Uri(path: '/plan-de-table', queryParameters: params).toString());
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);
    final restState = ref.watch(restaurantProvider);
    final enabledTypesSet = restState.enabledOrderModes;
    final enabledTypes = enabledTypesSet.map((mode) {
      if (mode == 'a_emporter') return 'emporter';
      return mode;
    }).toList();
    final isTablet = Responsive.isTablet(context);
    final allOrders = ordersState.orders;
    final selectedType = ordersState.selectedType;
    final selectedStatus = ordersState.selectedStatus;

    if (enabledTypes.isNotEmpty && !enabledTypes.contains(selectedType)) {
      Future.microtask(() => ref.read(ordersProvider.notifier).setSelectedType(enabledTypes.first));
    }

    final typeCounts = <String, int>{
      'livraison': allOrders.where((o) => _matchType(o, 'livraison')).length,
      'emporter': allOrders.where((o) => _matchType(o, 'emporter')).length,
      'reservation': allOrders.where((o) => _matchType(o, 'reservation')).length,
    };

    final activeTypeCounts = <String, int>{};
    for (final type in ['livraison', 'emporter', 'reservation']) {
      final typeOrders = allOrders.where((o) => _matchType(o, type));
      final pendingMatcher = _getColumnMatcher(selectedStatus);
      activeTypeCounts[type] = typeOrders.where(pendingMatcher).length;
    }

    final statusCounts = <String, int>{};
    for (final col in ['upcoming', 'pending', 'service', 'completed']) {
      final matcher = _getColumnMatcher(col);
      var matched = allOrders.where(matcher);
      matched = matched.where((o) => _matchType(o, selectedType));
      statusCounts[col] = matched.length;
    }

    final columnMatcher = _getColumnMatcher(selectedStatus);
    var filteredOrders = allOrders.where(columnMatcher).toList();
    filteredOrders = filteredOrders.where((o) => _matchType(o, selectedType)).toList();

    filteredOrders =
        _applySubStatusFilter(filteredOrders, selectedStatus, _subStatusFilter);
    filteredOrders = _applyDateFilter(filteredOrders, _dateFilter);
    filteredOrders = _applyTimeFilter(filteredOrders, _timeFilter);
    filteredOrders = _applySearchFilter(filteredOrders, _searchQuery);

    final sortedOrders = _sortOrders(filteredOrders);

    final subStatusOptions = StatusTabs.getSubStatusOptions(selectedStatus, selectedType);
    final currentSubLabel = subStatusOptions.firstWhere(
      (o) => o.$1 == _subStatusFilter,
      orElse: () => subStatusOptions.first,
    ).$2;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 12),
                OrderTypeTabs(
                  selected: selectedType,
                  onChanged: (type) {
                    ref.read(ordersProvider.notifier).setSelectedType(type);
                    setState(() {
                      _subStatusFilter = 'all';
                    });
                  },
                  counts: typeCounts,
                  activeCounts: activeTypeCounts,
                  enabledTypes: enabledTypes.isNotEmpty ? enabledTypes : null,
                  selectedDate: _dateFilter,
                  onDateChanged: (date) {
                      setState(() => _dateFilter = date);
                      ref.read(sessionFiltersProvider.notifier).setOrderDateFilter(date);
                  },
                  selectedTime: _timeFilter,
                  onTimeChanged: (time) {
                      setState(() => _timeFilter = time);
                      ref.read(sessionFiltersProvider.notifier).setOrderTimeFilter(time);
                  },
                  searchQuery: _searchQuery,
                  onSearchChanged: (query) {
                      setState(() => _searchQuery = query);
                      ref.read(sessionFiltersProvider.notifier).setOrderSearchQuery(query);
                  },
                  onExport: () => setState(() => _showExport = true),
                  customDate: _customDate,
                  onCustomDateChanged: (d) {
                      setState(() => _customDate = d);
                      ref.read(sessionFiltersProvider.notifier).setOrderCustomDate(d);
                  },
                  onViewFloorPlan: selectedType == 'reservation' ? () {
                    final params = <String, String>{};
                    final resolvedDate = _resolveDateFilter(_dateFilter);
                    if (resolvedDate != null) params['date'] = resolvedDate.toIso8601String();
                    final resolvedService = _resolveTimeFilter(_timeFilter);
                    if (resolvedService != null) params['time'] = resolvedService;
                    context.go(Uri(path: '/plan-de-table', queryParameters: params.isNotEmpty ? params : null).toString());
                  } : null,
                  apiStatus: ordersState.error != null ? 'error' : 'connected',
                  subStatusLabel: currentSubLabel,
                  subStatusOptions: subStatusOptions,
                  onSubStatusChanged: (sub) {
                      setState(() => _subStatusFilter = sub);
                      ref.read(sessionFiltersProvider.notifier).setOrderSubStatusFilter(sub);
                  },
                ),
                const SizedBox(height: 8),
                StatusTabs(
                  selected: selectedStatus,
                  orderType: selectedType,
                  onChanged: (status) {
                    ref
                        .read(ordersProvider.notifier)
                        .setSelectedStatus(status);
                    setState(() {
                      _subStatusFilter = 'all';
                    });
                  },
                  statusCounts: statusCounts,
                ),
                const SizedBox(height: 8),
                if (ordersState.error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline,
                              color: AppColors.error, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ordersState.error!,
                              style: const TextStyle(
                                  color: AppColors.error, fontSize: 13),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 20),
                            onPressed: () => ref
                                .read(ordersProvider.notifier)
                                .loadOrders(),
                            color: AppColors.error,
                          ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: ordersState.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary))
                      : sortedOrders.isEmpty
                          ? _buildEmptyState(selectedStatus)
                          : RefreshIndicator(
                              onRefresh: () => ref
                                  .read(ordersProvider.notifier)
                                  .loadOrders(),
                              color: AppColors.primary,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  if (isTablet) {
                                    final crossAxisCount = constraints.maxWidth > 900 ? 3 : 2;
                                    final totalItems = sortedOrders.length + (ordersState.hasMorePages ? 1 : 0);
                                    return ListView.builder(
                                      controller: _scrollController,
                                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                                      itemCount: (totalItems / crossAxisCount).ceil(),
                                      itemBuilder: (context, rowIndex) {
                                        final startIndex = rowIndex * crossAxisCount;
                                        return Padding(
                                          padding: const EdgeInsets.only(bottom: 4),
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: List.generate(crossAxisCount, (col) {
                                              final i = startIndex + col;
                                              if (i >= totalItems) {
                                                return const Expanded(child: SizedBox.shrink());
                                              }
                                              if (i >= sortedOrders.length) {
                                                return const Expanded(
                                                  child: Center(child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2)),
                                                );
                                              }
                                              final order = sortedOrders[i];
                                              return Expanded(
                                                child: Padding(
                                                  padding: EdgeInsets.only(left: col > 0 ? 6 : 0, right: col < crossAxisCount - 1 ? 6 : 0),
                                                  child: OrderCard(
                                                    order: order,
                                                    onTap: () => _handleOrderClick(context, order),
                                                  ),
                                                ),
                                              );
                                            }),
                                          ),
                                        );
                                      },
                                    );
                                  }
                                  return ListView.builder(
                                    controller: _scrollController,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    itemCount: sortedOrders.length + (ordersState.hasMorePages ? 1 : 0),
                                    itemBuilder: (context, i) {
                                      if (i >= sortedOrders.length) {
                                        return const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 16),
                                          child: Center(
                                            child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2),
                                          ),
                                        );
                                      }
                                      final order = sortedOrders[i];
                                      return OrderCard(
                                        order: order,
                                        onTap: () => _handleOrderClick(context, order),
                                        compact: true,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                ),
              ],
            ),
            NotificationPopup(
              notifications: _notifications,
              onDismiss: _dismissNotification,
              onOrderClick: (order) {
                _handleOrderClick(context, order);
              },
            ),
            FloatingPauseButton(
              mode: ({'livraison': 'livraison', 'emporter': 'a_emporter', 'reservation': 'reservation'}[selectedType]) ?? 'livraison',
              isPaused: _pauseStates[({'livraison': 'livraison', 'emporter': 'a_emporter', 'reservation': 'reservation'}[selectedType]) ?? 'livraison'] ?? false,
              onPauseChanged: (paused) {
                final key = ({'livraison': 'livraison', 'emporter': 'a_emporter', 'reservation': 'reservation'}[selectedType]) ?? 'livraison';
                setState(() => _pauseStates[key] = paused);
              },
              enabledModes: ref.watch(restaurantProvider).enabledOrderModes,
            ),
            if (_showExport)
              ExportPopup(
                onClose: () => setState(() => _showExport = false),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String statusColumn) {
    String emptyEmoji;
    switch (statusColumn) {
      case 'upcoming':
        emptyEmoji = '📋';
        break;
      case 'pending':
        emptyEmoji = '⏳';
        break;
      case 'service':
        emptyEmoji = '👨‍🍳';
        break;
      case 'completed':
        emptyEmoji = '✅';
        break;
      default:
        emptyEmoji = '📋';
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emptyEmoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text(
            AppTranslations.get('no_orders'),
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppTranslations.get('no_order_category'),
            style: GoogleFonts.nunito(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
