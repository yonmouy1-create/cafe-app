import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/nav_controller.dart';
import '../services/cafe_api.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// "Order Information" (checkout).
class OrderInfoScreen extends StatefulWidget {
  const OrderInfoScreen({super.key});

  @override
  State<OrderInfoScreen> createState() => _OrderInfoScreenState();
}

class _OrderInfoScreenState extends State<OrderInfoScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  final _notes = TextEditingController();
  bool _delivery = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user;
    _name = TextEditingController(text: u?.name ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _address = TextEditingController(text: u?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final order = await context.read<CafeApi>().placeOrder(
            fulfillmentType: _delivery ? 'delivery' : 'pickup',
            customerName: _name.text.trim(),
            phone: _phone.text.trim(),
            address: _address.text.trim(),
            notes: _notes.text.trim(),
          );
      if (!mounted) return;
      context.read<CartProvider>().clearLocal();
      context.read<AuthProvider>().refreshUser().catchError((_) {});
      await showModalBottomSheet<void>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        backgroundColor: AppColors.background,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl))),
        builder: (_) => _Success(phone: order.phone, orderId: order.id),
      );
      if (!mounted) return;
      context.read<NavController>().go(0);
      Navigator.of(context).popUntil((r) => r.isFirst);
      return;
    } catch (e) {
      if (mounted) showMessage(context, errorText(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>().cart;
    final fee = _delivery ? cart.deliveryFee : 0.0;
    final total = cart.subtotal + fee;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).pop()),
        title: const Text('Order Information'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(child: Text(money(total), style: AppText.titleMd)),
          ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpace.pageMargin, 8, AppSpace.pageMargin, 32),
          children: [
            // Delivery / Store Pickup toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppRadius.xl)),
              child: Row(children: [
                _seg('Delivery', Icons.delivery_dining, _delivery, () => setState(() => _delivery = true)),
                _seg('Store Pickup', Icons.storefront, !_delivery, () => setState(() => _delivery = false)),
              ]),
            ),
            const SizedBox(height: 24),
            Text(_delivery ? 'Contact & delivery' : 'Contact', style: AppText.titleLg),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                  hintText: 'Full name', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  hintText: 'Phone number', prefixIcon: Icon(Icons.call_outlined)),
              validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your phone number' : null,
            ),
            if (_delivery) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                    hintText: 'Delivery address', prefixIcon: Icon(Icons.location_on_outlined)),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Enter a delivery address' : null,
              ),
            ],
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              decoration: const InputDecoration(
                  hintText: 'Notes for barista or courier',
                  prefixIcon: Icon(Icons.edit_note)),
            ),
            const SizedBox(height: 24),
            SummaryCard(children: [
              SummaryRow('${cart.itemsCount} items · Subtotal', money(cart.subtotal)),
              SummaryRow(_delivery ? 'Delivery fee' : 'Pickup', money(fee)),
              const Divider(color: AppColors.outlineVariant),
              SummaryRow('Total (Cash on ${_delivery ? 'Delivery' : 'Pickup'})', money(total),
                  bold: true),
            ]),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Place Order · ${money(total)}',
              icon: Icons.check_circle_outline,
              loading: _busy,
              onPressed: cart.isEmpty ? null : _place,
            ),
          ],
        ),
      ),
    );
  }

  Widget _seg(String label, IconData icon, bool selected, VoidCallback onTap) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.xl),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 18, color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(label,
                style: AppText.labelLg.copyWith(
                    color: selected ? AppColors.onPrimary : AppColors.onSurfaceVariant)),
          ]),
        ),
      ),
    );
  }
}

class _Success extends StatelessWidget {
  final String phone;
  final int orderId;
  const _Success({required this.phone, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final first = context.read<AuthProvider>().user?.firstName ?? 'you';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.local_cafe, color: AppColors.onPrimary, size: 34),
          ),
          const SizedBox(height: 16),
          Text('Order received', style: AppText.headlineLg),
          const SizedBox(height: 4),
          Text('Order #$orderId',
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 8),
          Text("We'll text $first at $phone when it's ready.",
              textAlign: TextAlign.center,
              style: AppText.bodyLg.copyWith(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 24),
          PrimaryButton(label: 'Back to Menu', onPressed: () => Navigator.of(context).pop()),
        ]),
      ),
    );
  }
}
