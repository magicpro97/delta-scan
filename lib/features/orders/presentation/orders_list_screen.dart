import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:delta_scan/features/orders/data/models.dart';
import 'package:delta_scan/features/orders/data/orders_api.dart';
import 'package:delta_scan/features/orders/data/repository.dart';
import 'package:delta_scan/features/orders/presentation/filters_state.dart';
import 'package:delta_scan/features/orders/presentation/prefs.dart';

final _repoProvider =
    Provider<OrdersRepository>((ref) => OrdersRepository(OrdersApi.create()));
final _dateFmt = DateFormat('dd/MM/yyyy');

class OrdersListScreen extends ConsumerStatefulWidget {
  const OrdersListScreen({super.key});

  @override
  ConsumerState<OrdersListScreen> createState() => _OrdersListScreenState();
}

class _OrdersListScreenState extends ConsumerState<OrdersListScreen>
    with AutomaticKeepAliveClientMixin {
  final _scroll = ScrollController();
  final _keywordCtrl = TextEditingController();
  int _page = 1;
  bool _loading = false;
  bool _busyOverlay = false;
  bool _end = false;
  final List<DispatchingOrder> _items = [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _restorePrefsThenLoad();

    _scroll.addListener(() {
      ref
          .read(ordersFilterProvider.notifier)
          .setScrollOffset(_scroll.position.pixels);
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          !_loading &&
          !_end) {
        _page++;
        _load();
      }
    });
  }

  Future<void> _restorePrefsThenLoad() async {
    final stored = await FilterPrefs.load();
    if (stored != null && mounted) {
      ref.read(ordersFilterProvider.notifier).clear();
      ref.read(ordersFilterProvider.notifier).setKeyword(stored.keyword);
      ref.read(ordersFilterProvider.notifier).setFrom(stored.from);
      ref.read(ordersFilterProvider.notifier).setTo(stored.to);
      ref.read(ordersFilterProvider.notifier).setStatus(stored.status);
      ref
          .read(ordersFilterProvider.notifier)
          .setScrollOffset(stored.scrollOffset);
      _keywordCtrl.text = stored.keyword;
    } else {
      _keywordCtrl.text = ref.read(ordersFilterProvider).keyword;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _load();
      final offset = ref.read(ordersFilterProvider).scrollOffset;
      if (offset > 0) _scroll.jumpTo(offset);
    });
  }

  Future<void> _savePrefs() async =>
      FilterPrefs.save(ref.read(ordersFilterProvider));

  Future<void> _load({bool refresh = false, bool showOverlay = false}) async {
    setState(() {
      _loading = !showOverlay;
      _busyOverlay = showOverlay;
    });
    if (refresh) {
      _page = 1;
      _end = false;
      _items.clear();
    }
    try {
      final repo = ref.read(_repoProvider);
      final f = ref.read(ordersFilterProvider);
      bool? status;
      switch (f.status) {
        case StatusFilter.processing:
          status = false;
          break;
        case StatusFilter.completed:
          status = true;
          break;
        case StatusFilter.all:
          status = null;
      }
      final res = await repo.listOrders(
        pageIndex: _page,
        pageSize: 20,
        keyword: f.keyword.trim().isEmpty ? null : f.keyword.trim(),
        fromDate: f.from,
        toDate: f.to,
        status: status,
      );
      _items.addAll(res.items);
      if (_items.length >= res.total) _end = true;
      await _savePrefs();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Lỗi tải danh sách: $e')));
      }
    } finally {
      if (mounted)
        setState(() {
          _loading = false;
          _busyOverlay = false;
        });
    }
  }

  Future<void> _onRefresh() => _load(refresh: true, showOverlay: true);

  Future<void> _pickFrom() async {
    final now = DateTime.now();
    final f = ref.read(ordersFilterProvider);
    final picked = await showDatePicker(
        context: context,
        initialDate: f.from ?? now,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 1));
    if (picked != null) {
      ref
          .read(ordersFilterProvider.notifier)
          .setFrom(DateTime(picked.year, picked.month, picked.day));
      await _load(refresh: true, showOverlay: true);
    }
  }

  Future<void> _pickTo() async {
    final now = DateTime.now();
    final f = ref.read(ordersFilterProvider);
    final picked = await showDatePicker(
        context: context,
        initialDate: f.to ?? now,
        firstDate: DateTime(now.year - 2),
        lastDate: DateTime(now.year + 1));
    if (picked != null) {
      ref
          .read(ordersFilterProvider.notifier)
          .setTo(DateTime(picked.year, picked.month, picked.day));
      await _load(refresh: true, showOverlay: true);
    }
  }

  void _applyPresetDays(int days) async {
    final now = DateTime.now();
    final to = DateTime(now.year, now.month, now.day);
    final from = to.subtract(Duration(days: days - 1));
    ref.read(ordersFilterProvider.notifier).setFrom(from);
    ref.read(ordersFilterProvider.notifier).setTo(to);
    await _load(refresh: true, showOverlay: true);
  }

  void _applyYesterday() async {
    final now = DateTime.now();
    final y = DateTime(now.year, now.month, now.day)
        .subtract(const Duration(days: 1));
    ref.read(ordersFilterProvider.notifier).setFrom(y);
    ref.read(ordersFilterProvider.notifier).setTo(y);
    await _load(refresh: true, showOverlay: true);
  }

  void _applyThisMonth() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final today = DateTime(now.year, now.month, now.day);
    ref.read(ordersFilterProvider.notifier).setFrom(start);
    ref.read(ordersFilterProvider.notifier).setTo(today);
    await _load(refresh: true, showOverlay: true);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final filter = ref.watch(ordersFilterProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Delta Scan — Phiếu xuất kho')),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _onRefresh,
            child: ListView(
              key: const PageStorageKey('orders_list'),
              controller: _scroll,
              padding: const EdgeInsets.all(12),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _keywordCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Tìm số phiếu / mã KH...',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onSubmitted: (_) {
                          ref
                              .read(ordersFilterProvider.notifier)
                              .setKeyword(_keywordCtrl.text);
                          _load(refresh: true, showOverlay: true);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<StatusFilter>(
                      tooltip: 'Bộ lọc trạng thái',
                      icon: const Icon(Icons.filter_list),
                      initialValue: filter.status,
                      onSelected: (v) {
                        ref.read(ordersFilterProvider.notifier).setStatus(v);
                        _load(refresh: true, showOverlay: true);
                      },
                      itemBuilder: (ctx) => const [
                        PopupMenuItem(
                            value: StatusFilter.all, child: Text('Tất cả')),
                        PopupMenuItem(
                            value: StatusFilter.processing,
                            child: Text('Đang xử lý')),
                        PopupMenuItem(
                            value: StatusFilter.completed,
                            child: Text('Hoàn tất')),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.clear_all),
                      tooltip: 'Xoá bộ lọc',
                      onPressed: () async {
                        _keywordCtrl.clear();
                        ref.read(ordersFilterProvider.notifier).clear();
                        await FilterPrefs.clear();
                        await _load(refresh: true, showOverlay: true);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(
                            'Từ: ${filter.from != null ? _dateFmt.format(filter.from!) : '-'}'),
                        onPressed: _pickFrom,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.event),
                        label: Text(
                            'Đến: ${filter.to != null ? _dateFmt.format(filter.to!) : '-'}'),
                        onPressed: _pickTo,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _PresetBtn(
                          label: 'Hôm nay', onTap: () => _applyPresetDays(1)),
                      const SizedBox(width: 8),
                      _PresetBtn(label: 'Hôm qua', onTap: _applyYesterday),
                      const SizedBox(width: 8),
                      _PresetBtn(
                          label: '7 ngày', onTap: () => _applyPresetDays(7)),
                      const SizedBox(width: 8),
                      _PresetBtn(
                          label: '30 ngày', onTap: () => _applyPresetDays(30)),
                      const SizedBox(width: 8),
                      _PresetBtn(label: 'Tháng này', onTap: _applyThisMonth),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (final o in _items)
                  _OrderCard(
                      order: o,
                      onTap: () =>
                          context.pushNamed('order_detail', pathParameters: {
                            'id': o.dispatchingOrderID.toString(),
                          })),
                if (_loading)
                  const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator())),
                if (_end)
                  const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: Text('Đã hết dữ liệu'))),
              ],
            ),
          ),
          if (_busyOverlay)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                color: Colors.white.withOpacity(0.9),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: const Row(
                  children: [
                    SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text('Đang lọc...'),
                  ],
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ref.read(ordersFilterProvider.notifier).setKeyword(_keywordCtrl.text);
          _load(refresh: true, showOverlay: true);
        },
        child: const Icon(Icons.filter_alt),
      ),
    );
  }
}

class _PresetBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PresetBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(onPressed: onTap, child: Text(label));
  }
}

class _OrderCard extends StatelessWidget {
  final DispatchingOrder order;
  final VoidCallback onTap;

  const _OrderCard({required this.order, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final d = order.dispatchingOrderDate != null &&
            DateTime.tryParse(order.dispatchingOrderDate!) != null
        ? DateFormat('dd/MM/yyyy')
            .format(DateTime.parse(order.dispatchingOrderDate!).toLocal())
        : '-';
    final pct = order.progressPercentage != null
        ? '${order.progressPercentage!.toStringAsFixed(0)}%'
        : '-';
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontSize: 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.dispatchingOrderNumber ?? '—',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                    '${order.customerNumber ?? ""}  •  ${order.customerOrderNumber ?? ""}'),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _Chip(icon: Icons.calendar_today, label: d),
                    _Chip(
                        icon: Icons.cases_rounded,
                        label: 'Kiện: ${order.totalPackages ?? 0}'),
                    _Chip(
                        icon: Icons.monitor_weight,
                        label:
                            'TL: ${(order.totalWeight ?? 0).toStringAsFixed(1)}'),
                    _Chip(
                        icon: Icons.local_shipping,
                        label: order.vehicleNumber ?? '-'),
                    _Chip(icon: Icons.percent, label: pct),
                    _Chip(
                        icon: order.status == true
                            ? Icons.check_circle
                            : Icons.timelapse,
                        label:
                            order.status == true ? 'Hoàn tất' : 'Đang xử lý'),
                  ],
                ),
              ],
            ),
          ),
        ),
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
