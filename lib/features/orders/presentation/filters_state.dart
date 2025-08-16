import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum StatusFilter { all, processing, completed }

@immutable
class OrdersFilterState {
  final String keyword;
  final DateTime? from;
  final DateTime? to;
  final StatusFilter status;
  final double scrollOffset;

  const OrdersFilterState({
    this.keyword = '',
    this.from,
    this.to,
    this.status = StatusFilter.all,
    this.scrollOffset = 0.0,
  });

  OrdersFilterState copyWith({
    String? keyword,
    DateTime? from,
    DateTime? to,
    StatusFilter? status,
    double? scrollOffset,
  }) =>
      OrdersFilterState(
        keyword: keyword ?? this.keyword,
        from: from ?? this.from,
        to: to ?? this.to,
        status: status ?? this.status,
        scrollOffset: scrollOffset ?? this.scrollOffset,
      );
}

class OrdersFilterNotifier extends StateNotifier<OrdersFilterState> {
  OrdersFilterNotifier() : super(const OrdersFilterState());

  void setKeyword(String v) => state = state.copyWith(keyword: v);
  void setFrom(DateTime? v) => state = state.copyWith(from: v);
  void setTo(DateTime? v) => state = state.copyWith(to: v);
  void setStatus(StatusFilter v) => state = state.copyWith(status: v);
  void setScrollOffset(double v) => state = state.copyWith(scrollOffset: v);
  void clear() => state = const OrdersFilterState();
}

final ordersFilterProvider = StateNotifierProvider<OrdersFilterNotifier, OrdersFilterState>(
  (ref) => OrdersFilterNotifier(),
);