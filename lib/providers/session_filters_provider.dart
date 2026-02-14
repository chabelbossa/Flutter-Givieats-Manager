import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionFilters {
  final String menuModeFilter;
  final String menuActiveFilter;
  final String menuSearchTerm;

  final String orderDateFilter;
  final String orderTimeFilter;
  final String orderSubStatusFilter;
  final String orderSearchQuery;
  final DateTime? orderCustomDate;

  const SessionFilters({
    this.menuModeFilter = 'all',
    this.menuActiveFilter = 'all',
    this.menuSearchTerm = '',
    this.orderDateFilter = 'all',
    this.orderTimeFilter = 'all',
    this.orderSubStatusFilter = 'all',
    this.orderSearchQuery = '',
    this.orderCustomDate,
  });

  SessionFilters copyWith({
    String? menuModeFilter,
    String? menuActiveFilter,
    String? menuSearchTerm,
    String? orderDateFilter,
    String? orderTimeFilter,
    String? orderSubStatusFilter,
    String? orderSearchQuery,
    DateTime? orderCustomDate,
    bool clearCustomDate = false,
  }) {
    return SessionFilters(
      menuModeFilter: menuModeFilter ?? this.menuModeFilter,
      menuActiveFilter: menuActiveFilter ?? this.menuActiveFilter,
      menuSearchTerm: menuSearchTerm ?? this.menuSearchTerm,
      orderDateFilter: orderDateFilter ?? this.orderDateFilter,
      orderTimeFilter: orderTimeFilter ?? this.orderTimeFilter,
      orderSubStatusFilter: orderSubStatusFilter ?? this.orderSubStatusFilter,
      orderSearchQuery: orderSearchQuery ?? this.orderSearchQuery,
      orderCustomDate: clearCustomDate ? null : (orderCustomDate ?? this.orderCustomDate),
    );
  }
}

class SessionFiltersNotifier extends StateNotifier<SessionFilters> {
  SessionFiltersNotifier() : super(const SessionFilters());

  void setMenuModeFilter(String v) => state = state.copyWith(menuModeFilter: v);
  void setMenuActiveFilter(String v) => state = state.copyWith(menuActiveFilter: v);
  void setMenuSearchTerm(String v) => state = state.copyWith(menuSearchTerm: v);

  void setOrderDateFilter(String v) => state = state.copyWith(orderDateFilter: v);
  void setOrderTimeFilter(String v) => state = state.copyWith(orderTimeFilter: v);
  void setOrderSubStatusFilter(String v) => state = state.copyWith(orderSubStatusFilter: v);
  void setOrderSearchQuery(String v) => state = state.copyWith(orderSearchQuery: v);
  void setOrderCustomDate(DateTime? d) {
    if (d == null) {
      state = state.copyWith(clearCustomDate: true);
    } else {
      state = state.copyWith(orderCustomDate: d);
    }
  }
}

final sessionFiltersProvider =
    StateNotifierProvider<SessionFiltersNotifier, SessionFilters>(
  (ref) => SessionFiltersNotifier(),
);
