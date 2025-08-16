import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:delta_scan/features/orders/presentation/filters_state.dart';

class FilterPrefs {
  static const _k = 'orders_filter_v1';

  static Future<void> save(OrdersFilterState s) async {
    final sp = await SharedPreferences.getInstance();
    final map = {
      'keyword': s.keyword,
      'from': s.from?.toIso8601String(),
      'to': s.to?.toIso8601String(),
      'status': s.status.index,
      'scroll': s.scrollOffset,
    };
    await sp.setString(_k, jsonEncode(map));
  }

  static Future<OrdersFilterState?> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_k);
    if (raw == null) return null;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      DateTime? parse(String? v) => v == null ? null : DateTime.tryParse(v);
      return OrdersFilterState(
        keyword: (m['keyword'] as String?) ?? '',
        from: parse(m['from'] as String?),
        to: parse(m['to'] as String?),
        status: StatusFilter.values[(m['status'] as num?)?.toInt() ?? 0],
        scrollOffset: (m['scroll'] as num?)?.toDouble() ?? 0.0,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_k);
  }
}