import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:delta_scan/features/orders/presentation/order_detail_screen.dart';
import 'package:delta_scan/features/orders/presentation/orders_list_screen.dart';

GoRouter createRouter() => GoRouter(
      routes: [
        GoRoute(
          path: '/',
          name: 'orders_list',
          builder: (ctx, st) =>
              const OrdersListScreen(key: PageStorageKey('orders_list_page')),
        ),
        GoRoute(
          path: '/orders/:id',
          name: 'order_detail',
          builder: (ctx, st) {
            final id = int.tryParse(st.pathParameters['id'] ?? '') ?? 0;
            return OrderDetailScreen(orderId: id);
          },
        ),
      ],
    );
