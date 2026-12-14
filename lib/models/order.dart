import 'json_utils.dart';

class OrderLine {
  final String name;
  final String? size;
  final String? milk;
  final int quantity;
  final double lineTotal;

  const OrderLine({
    required this.name,
    required this.size,
    required this.milk,
    required this.quantity,
    required this.lineTotal,
  });

  String get subtitle =>
      [size, milk].where((e) => e != null && e.isNotEmpty).join(' · ');

  factory OrderLine.fromJson(Map<String, dynamic> j) => OrderLine(
        name: j['name'] as String,
        size: j['size'] as String?,
        milk: j['milk'] as String?,
        quantity: toInt(j['quantity']),
        lineTotal: toDouble(j['line_total']),
      );
}

class Order {
  final int id;
  final String status; // pending|preparing|ready|completed|cancelled
  final String fulfillmentType; // delivery|pickup
  final String customerName;
  final String phone;
  final String? address;
  final String? notes;
  final double subtotal;
  final double deliveryFee;
  final double total;
  final int itemsCount;
  final List<OrderLine> items;
  final DateTime? createdAt;

  const Order({
    required this.id,
    required this.status,
    required this.fulfillmentType,
    required this.customerName,
    required this.phone,
    required this.address,
    required this.notes,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.itemsCount,
    required this.items,
    required this.createdAt,
  });

  bool get isPickup => fulfillmentType == 'pickup';
  bool get canCancel => status == 'pending';

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: toInt(j['id']),
        status: j['status'] as String,
        fulfillmentType: j['fulfillment_type'] as String,
        customerName: j['customer_name'] as String,
        phone: j['phone'] as String,
        address: j['address'] as String?,
        notes: j['notes'] as String?,
        subtotal: toDouble(j['subtotal']),
        deliveryFee: toDouble(j['delivery_fee']),
        total: toDouble(j['total_price']),
        itemsCount: toInt(j['items_count']),
        items: ((j['items'] ?? []) as List)
            .map((e) => OrderLine.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: j['created_at'] == null
            ? null
            : DateTime.tryParse(j['created_at'] as String)?.toLocal(),
      );
}
