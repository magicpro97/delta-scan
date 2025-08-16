import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:delta_scan/features/orders/data/models.dart';
import 'package:delta_scan/features/orders/data/orders_api.dart';
import 'package:delta_scan/features/orders/data/repository.dart';
import 'package:delta_scan/features/orders/presentation/scanner/scanner_sheet.dart';

final _repoProvider =
    Provider<OrdersRepository>((ref) => OrdersRepository(OrdersApi.create()));

class OrderDetailScreen extends ConsumerStatefulWidget {
  final int orderId;

  const OrderDetailScreen({super.key, required this.orderId});

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  DispatchingOrder? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _order = await ref.read(_repoProvider).getOrder(widget.orderId);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi tải chi tiết: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _scanAndCreate(int dispatchingProductID) async {
    final code = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ScannerSheet(),
    );
    if (code == null || code.isEmpty) return;
    try {
      await ref.read(_repoProvider).addBarcode(dispatchingProductID, code);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Đã gửi barcode')));
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi gửi barcode: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _order;
    return Scaffold(
      appBar: AppBar(
        title: Text('Phiếu #${widget.orderId}'),
        automaticallyImplyLeading: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (o == null)
              ? const Center(child: Text('Không tìm thấy phiếu'))
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.dispatchingOrderNumber ?? '—',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                            const SizedBox(height: 8),
                            Wrap(spacing: 12, runSpacing: 6, children: [
                              _Chip(
                                  icon: Icons.person,
                                  label: o.customerNumber ?? '-'),
                              _Chip(
                                  icon: Icons.local_shipping,
                                  label: o.vehicleNumber ?? '-'),
                              _Chip(
                                  icon: Icons.cases_rounded,
                                  label: 'Kiện: ${o.totalPackages ?? 0}'),
                              _Chip(
                                  icon: Icons.monitor_weight,
                                  label:
                                      'TL: ${(o.totalWeight ?? 0).toStringAsFixed(1)}'),
                              _Chip(
                                  icon: o.status == true
                                      ? Icons.check_circle
                                      : Icons.timelapse,
                                  label: o.status == true
                                      ? 'Hoàn tất'
                                      : 'Đang xử lý'),
                            ]),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Sản phẩm',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    for (final p in o.products)
                      _ProductTile(
                          p: p,
                          onScan: () => _scanAndCreate(p.dispatchingProductID)),
                  ],
                ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
        avatar: Icon(icon, size: 16),
        label: Text(label),
        padding: const EdgeInsets.symmetric(horizontal: 8));
  }
}

class _ProductTile extends StatelessWidget {
  final DispatchingProduct p;
  final VoidCallback onScan;

  const _ProductTile({required this.p, required this.onScan});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.inventory),
        title: Text('${p.productNumber ?? ''} — ${p.productName ?? ''}'),
        subtitle: Text(
            'Kiện: ${p.totalPackages ?? 0} • SL: ${p.totalUnits ?? 0} • TL: ${(p.totalWeight ?? 0).toStringAsFixed(1)}'),
        trailing: Wrap(
          spacing: 8,
          children: [
            if (p.barcode != null && p.barcode!.isNotEmpty)
              const Icon(Icons.verified, color: Colors.green),
            IconButton(
                onPressed: onScan, icon: const Icon(Icons.qr_code_scanner)),
          ],
        ),
      ),
    );
  }
}
