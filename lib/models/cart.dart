import 'json_utils.dart';

class CartLine {
  final int id;
  final int menuItemId;
  final String name;
  final String? imageUrl;
  final String? size;
  final String? milk;
  final int quantity;
  final double unitPrice;
  final double lineTotal;

  const CartLine({
    required this.id,
    required this.menuItemId,
    required this.name,
    required this.imageUrl,
    required this.size,
    required this.milk,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  /// e.g. "Medium · Oat Milk"
  String get subtitle =>
      [size, milk].where((e) => e != null && e.isNotEmpty).join(' · ');

  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
        id: toInt(j['id']),
        menuItemId: toInt(j['menu_item_id']),
        name: j['name'] as String,
        imageUrl: j['image_url'] as String?,
        size: j['size'] as String?,
        milk: j['milk'] as String?,
        quantity: toInt(j['quantity']),
        unitPrice: toDouble(j['unit_price']),
        lineTotal: toDouble(j['line_total']),
      );
}

class Cart {
  final List<CartLine> items;
  final int itemsCount;
  final double subtotal;
  final double deliveryFee;
  final double total;

  const Cart({
    this.items = const [],
    this.itemsCount = 0,
    this.subtotal = 0,
    this.deliveryFee = 0,
    this.total = 0,
  });

  bool get isEmpty => items.isEmpty;

  factory Cart.fromJson(Map<String, dynamic> j) => Cart(
        items: ((j['items'] ?? []) as List)
            .map((e) => CartLine.fromJson(e as Map<String, dynamic>))
            .toList(),
        itemsCount: toInt(j['items_count']),
        subtotal: toDouble(j['subtotal']),
        deliveryFee: toDouble(j['delivery_fee']),
        total: toDouble(j['total']),
      );
}
