import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/order.dart';
import '../services/cafe_api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class MyOrdersScreen extends StatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen> {
  List<Order>? _orders;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await context.read<CafeApi>().orders();
      if (mounted) setState(() => _orders = r);
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  Future<void> _cancel(Order o) async {
    try {
      await context.read<CafeApi>().cancelOrder(o.id);
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    }
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'ready':
        return AppColors.success;
      default:
        return AppColors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (_error != null) {
      body = ErrorRetry(message: _error!, onRetry: () {
        setState(() => _error = null);
        _load();
      });
    } else if (_orders == null) {
      body = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else if (_orders!.isEmpty) {
      body = Center(
          child: Text('No orders yet.',
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)));
    } else {
      body = RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _load,
        child: ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: _orders!.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) => _card(_orders![i]),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders'), centerTitle: true),
      body: body,
    );
  }

  Widget _card(Order o) {
    final c = _statusColor(o.status);
    final d = o.createdAt;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('Order #${o.id}', style: AppText.titleMd)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(AppRadius.xl)),
            child: Text(o.status[0].toUpperCase() + o.status.substring(1),
                style: AppText.labelMd.copyWith(color: c)),
          ),
        ]),
        if (d != null)
          Text(
              '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
              '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} · '
              '${o.isPickup ? 'Pickup' : 'Delivery'}',
              style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (final l in o.items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Expanded(
                  child: Text(
                      '${l.quantity}× ${l.name}${l.subtitle.isEmpty ? '' : ' (${l.subtitle})'}',
                      style: AppText.bodyMd)),
              Text(money(l.lineTotal), style: AppText.bodyMd),
            ]),
          ),
        const Divider(color: AppColors.outlineVariant),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Total', style: AppText.titleMd),
          Text(money(o.total), style: AppText.titleMd),
        ]),
        if (o.canCancel) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _cancel(o),
              child: Text('Cancel order',
                  style: AppText.labelLg.copyWith(color: AppColors.error)),
            ),
          ),
        ],
      ]),
    );
  }
}
