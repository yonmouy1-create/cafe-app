import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/cart.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'order_info_screen.dart';

/// "Your Order" tab.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CartProvider>();
    final cart = cp.cart;

    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.pageMargin, 24, AppSpace.pageMargin, 16),
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Brew Café',
                      style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant)),
                  Text('Your Order', style: AppText.headlineLg),
                ]),
              ),
              if (!cart.isEmpty)
                Text('${cart.itemsCount} ${cart.itemsCount == 1 ? 'item' : 'items'}',
                    style: AppText.labelLg.copyWith(color: AppColors.onSurfaceVariant)),
            ]),
          ),
          Expanded(
            child: cart.isEmpty
                ? _Empty(loading: cp.loading)
                : RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: cp.load,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.pageMargin, 0, AppSpace.pageMargin, 24),
                      children: [
                        for (final line in cart.items) ...[
                          _CartRow(line: line),
                          const SizedBox(height: 12),
                        ],
                        const SizedBox(height: 12),
                        Text('Order Summary', style: AppText.titleLg),
                        const SizedBox(height: 12),
                        SummaryCard(children: [
                          SummaryRow('Subtotal', money(cart.subtotal)),
                          SummaryRow('Delivery fee', money(cart.deliveryFee)),
                          const Divider(color: AppColors.outlineVariant),
                          SummaryRow('Total', money(cart.total), bold: true),
                        ]),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'Proceed to Checkout',
                          icon: Icons.arrow_forward,
                          onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const OrderInfoScreen())),
                        ),
                      ],
                    ),
                  ),
          ),
        ]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool loading;
  const _Empty({required this.loading});

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
                color: AppColors.surfaceContainer, shape: BoxShape.circle),
            child: const Icon(Icons.shopping_bag_outlined,
                size: 40, color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text('Your cup is empty', style: AppText.headlineMd),
          const SizedBox(height: 8),
          Text(
              'Explore our freshly brewed coffee, teas, and warm pastries to start your order.',
              textAlign: TextAlign.center,
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 20),
          SizedBox(
            width: 200,
            child: PrimaryButton(
                label: 'Browse Menu', onPressed: () => context.read<NavController>().go(0)),
          ),
        ]),
      ),
    );
  }
}

class _CartRow extends StatelessWidget {
  final CartLine line;
  const _CartRow({required this.line});

  Future<void> _run(BuildContext context, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      if (context.mounted) showMessage(context, errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cp = context.read<CartProvider>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(children: [
        CafeImage(url: line.imageUrl, width: 64, height: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                  child: Text(line.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.titleMd)),
              InkWell(
                onTap: () => _run(context, () => cp.remove(line)),
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.delete_outline, size: 20, color: AppColors.onSurfaceVariant),
                ),
              ),
            ]),
            if (line.subtitle.isNotEmpty)
              Text(line.subtitle,
                  style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(money(line.lineTotal), style: AppText.titleMd),
              QuantityStepper(
                value: line.quantity,
                onMinus: () => _run(context, () => cp.setQuantity(line, line.quantity - 1)),
                onPlus: () => _run(context, () => cp.setQuantity(line, line.quantity + 1)),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
