import '../models/app_user.dart';
import '../models/cart.dart';
import '../models/menu_item.dart';
import '../models/order.dart';
import 'api_client.dart';

/// One method per Laravel endpoint (see cafe-api README).
class CafeApi {
  final ApiClient client;
  CafeApi(this.client);

  // ---- Auth / profile ----
  Future<(AppUser, String)> login(String email, String password) async {
    final j = await client.request('POST', '/login',
        body: {'email': email, 'password': password});
    return (
      AppUser.fromJson(j['user'] as Map<String, dynamic>),
      j['token'] as String
    );
  }

  Future<(AppUser, String)> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final j = await client.request('POST', '/register', body: {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    });
    return (
      AppUser.fromJson(j['user'] as Map<String, dynamic>),
      j['token'] as String
    );
  }

  Future<void> logout() => client.request('POST', '/logout');

  Future<AppUser> me() async =>
      AppUser.fromJson(await client.request('GET', '/me') as Map<String, dynamic>);

  Future<AppUser> updateMe({
    required String name,
    required String email,
    String? phone,
    String? address,
  }) async {
    final j = await client.request('PUT', '/me', body: {
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
    });
    return AppUser.fromJson(j as Map<String, dynamic>);
  }

  Future<AppUser> uploadAvatar(List<int> bytes, String filename) async =>
      AppUser.fromJson(await client.upload('/me/avatar', 'avatar', bytes, filename)
          as Map<String, dynamic>);

  Future<AppUser> deleteAvatar() async => AppUser.fromJson(
      await client.request('DELETE', '/me/avatar') as Map<String, dynamic>);

  // ---- Menu ----
  Future<List<MenuCategory>> categories() async {
    final j = await client.request('GET', '/categories') as List;
    return j.map((e) => MenuCategory.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<MenuItem>> menuItems({String? category, String? search}) async {
    final j = await client.request('GET', '/menu-items', query: {
      if (category != null && category != 'All') 'category': category,
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
    });
    return ((j['data'] ?? []) as List)
        .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MenuItem> menuItem(int id) async {
    final j = await client.request('GET', '/menu-items/$id');
    return MenuItem.fromJson(j['data'] as Map<String, dynamic>);
  }

  Future<bool> toggleFavorite(int id) async {
    final j = await client.request('POST', '/menu-items/$id/favorite');
    return j['is_favorite'] == true;
  }

  Future<List<MenuItem>> favorites() async {
    final j = await client.request('GET', '/favorites');
    return ((j['data'] ?? []) as List)
        .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ---- Cart ----
  Future<Cart> cart() async =>
      Cart.fromJson(await client.request('GET', '/cart') as Map<String, dynamic>);

  Future<Cart> addToCart(int menuItemId,
      {String? size, String? milk, int quantity = 1}) async {
    final j = await client.request('POST', '/cart', body: {
      'menu_item_id': menuItemId,
      if (size != null) 'size': size,
      if (milk != null) 'milk': milk,
      'quantity': quantity,
    });
    return Cart.fromJson(j as Map<String, dynamic>);
  }

  Future<Cart> setCartQuantity(int lineId, int quantity) async {
    final j = await client
        .request('PUT', '/cart/$lineId', body: {'quantity': quantity});
    return Cart.fromJson(j as Map<String, dynamic>);
  }

  Future<Cart> removeCartLine(int lineId) async =>
      Cart.fromJson(await client.request('DELETE', '/cart/$lineId')
          as Map<String, dynamic>);

  // ---- Orders ----
  Future<Order> placeOrder({
    required String fulfillmentType,
    required String customerName,
    required String phone,
    String? address,
    String? notes,
  }) async {
    final j = await client.request('POST', '/orders', body: {
      'fulfillment_type': fulfillmentType,
      'customer_name': customerName,
      'phone': phone,
      if (fulfillmentType == 'delivery') 'address': address,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return Order.fromJson(j['data'] as Map<String, dynamic>);
  }

  Future<List<Order>> orders() async {
    final j = await client.request('GET', '/orders');
    return ((j['data'] ?? []) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Order> cancelOrder(int id) async {
    final j = await client.request('POST', '/orders/$id/cancel');
    return Order.fromJson(j['data'] as Map<String, dynamic>);
  }
}
