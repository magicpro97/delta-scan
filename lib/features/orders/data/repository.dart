import 'package:delta_scan/features/orders/data/models.dart';
import 'package:delta_scan/features/orders/data/orders_api.dart';
import 'package:delta_scan/core/config.dart';

class OrdersRepository {
  final OrdersApi api;
  OrdersRepository(this.api);

  Future<Paging<DispatchingOrder>> listOrders({
    required int pageIndex,
    required int pageSize,
    String? keyword,
    DateTime? fromDate,
    DateTime? toDate,
    bool? status,
  }) async {
    final body = {
      'tokenKey': kTokenKey,
      'pageIndex': pageIndex,
      'pageSize': pageSize,
      'keyword': keyword,
      'fromDate': fromDate?.toUtc().toIso8601String(),
      'toDate': toDate?.toUtc().toIso8601String(),
      'item': { if (status != null) 'status': status },
    };
    final res = await api.getPagingRaw(body);

    if (res.containsKey('data') && res['data'] is Map<String, dynamic>) {
      final data = res['data'] as Map<String, dynamic>;
      final itemsRaw = (data['results'] as List?) ?? const [];
      final total = (data['totalRows'] as num?)?.toInt() ?? itemsRaw.length;
      final items = itemsRaw.map((e) => DispatchingOrder.fromJson(e as Map<String, dynamic>)).toList();
      return Paging(items, total);
    }

    final itemsRaw = (res['items'] as List?) ?? const [];
    final total = (res['total'] as num?)?.toInt() ?? itemsRaw.length;
    final items = itemsRaw.map((e) => DispatchingOrder.fromJson(e as Map<String, dynamic>)).toList();
    return Paging(items, total);
  }

  Future<DispatchingOrder> getOrder(int id) async {
    final body = {'tokenKey': kTokenKey, 'intValue': id, 'item': {'dispatchingOrderID': id}};
    final res = await api.getByIdRaw(body);
    if (res.containsKey('data')) {
      final d = res['data'];
      if (d is Map<String, dynamic>) {
        if (d.containsKey('item') && d['item'] is Map<String, dynamic>) {
          return DispatchingOrder.fromJson(d['item'] as Map<String, dynamic>);
        }
        if (d.containsKey('result') && d['result'] is Map<String, dynamic>) {
          return DispatchingOrder.fromJson(d['result'] as Map<String, dynamic>);
        }
        return DispatchingOrder.fromJson(d);
      }
    }
    final obj = res.containsKey('item') ? res['item'] as Map<String, dynamic> : res;
    return DispatchingOrder.fromJson(obj);
  }

  Future<void> addBarcode(int dispatchingProductID, String barcode) async {
    final body = {'tokenKey': kTokenKey, 'item': {'dispatchingProductID': dispatchingProductID, 'barcode': barcode}};
    await api.createBarcodeRaw(body);
  }
}