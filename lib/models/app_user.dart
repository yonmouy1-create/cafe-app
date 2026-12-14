import 'json_utils.dart';

class AppUser {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? address;
  final String? avatarUrl;
  final bool isAdmin;
  final List<String> favorites;
  final int ordersCount;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.avatarUrl,
    required this.isAdmin,
    required this.favorites,
    required this.ordersCount,
  });

  String get firstName => name.trim().split(' ').first;

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: toInt(j['id']),
        name: j['name'] as String,
        email: j['email'] as String,
        phone: j['phone'] as String?,
        address: j['address'] as String?,
        avatarUrl: j['avatar_url'] as String?,
        isAdmin: j['is_admin'] == true,
        favorites: ((j['favorites'] ?? []) as List).map((e) => '$e').toList(),
        ordersCount: toInt(j['orders_count']),
      );
}