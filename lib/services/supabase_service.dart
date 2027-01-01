import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';
import '../models/models.dart';

class SupabaseService {
  SupabaseService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Uri _uri(String table, [Map<String, String>? query]) {
    return Uri.parse('${SupabaseConfig.restBaseUrl}/$table')
        .replace(queryParameters: query);
  }

  Future<List<EyewearCategory>> fetchCategories() async {
    final res = await _client
        .get(
          _uri('categories', {'select': '*', 'order': 'display_order.asc'}),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(EyewearCategory.fromJson)
          .toList();
    }
    throw Exception('Categories fetch failed: ${res.statusCode}');
  }

  Future<List<BrandModel>> fetchBrands() async {
    final res = await _client
        .get(
          _uri('brands', {'select': '*', 'order': 'display_order.asc'}),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(BrandModel.fromJson)
          .toList();
    }
    throw Exception('Brands fetch failed: ${res.statusCode}');
  }

  Future<List<ProductModel>> fetchProducts() async {
    final res = await _client
        .get(
          _uri('products', {'select': '*', 'order': 'id.asc'}),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList();
    }
    throw Exception('Products fetch failed: ${res.statusCode}');
  }

  Future<List<ReviewModel>> fetchReviews() async {
    final res = await _client
        .get(
          _uri('reviews', {
            'select': '*',
            'is_featured': 'eq.true',
            'order': 'id.asc',
          }),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ReviewModel.fromJson)
          .toList();
    }
    throw Exception('Reviews fetch failed: ${res.statusCode}');
  }

  Future<CouponModel?> validateCoupon(String code) async {
    final res = await _client
        .get(
          _uri('coupons', {
            'select': '*',
            'code': 'eq.${code.trim().toUpperCase()}',
            'is_active': 'eq.true',
            'limit': '1',
          }),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      if (list.isEmpty) return null;
      return CouponModel.fromJson(list.first as Map<String, dynamic>);
    }
    throw Exception('Coupon validation failed: ${res.statusCode}');
  }

  Future<List<CartItemModel>> fetchCart(String sessionId) async {
    final res = await _client
        .get(
          _uri('cart_items', {
            'select': '*',
            'session_id': 'eq.$sessionId',
            'order': 'created_at.asc',
          }),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(CartItemModel.fromJson)
          .toList();
    }
    throw Exception('Cart fetch failed: ${res.statusCode}');
  }

  Future<CartItemModel?> insertCartItem(CartItemModel item) async {
    final res = await _client
        .post(
          _uri('cart_items'),
          headers: SupabaseConfig.headers(preferRepresentation: true),
          body: jsonEncode(item.toInsertJson()),
        )
        .timeout(const Duration(seconds: 6));
    if (res.statusCode >= 200 && res.statusCode < 300) {
      final list = jsonDecode(res.body) as List;
      if (list.isNotEmpty) {
        return CartItemModel.fromJson(list.first as Map<String, dynamic>);
      }
    }
    return null;
  }

  Future<void> updateCartItemQuantity(int id, int quantity) async {
    await _client
        .patch(
          _uri('cart_items', {'id': 'eq.$id'}),
          headers: SupabaseConfig.headers(),
          body: jsonEncode({
            'quantity': quantity,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          }),
        )
        .timeout(const Duration(seconds: 6));
  }

  Future<void> deleteCartItem(int id) async {
    await _client
        .delete(
          _uri('cart_items', {'id': 'eq.$id'}),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 6));
  }

  Future<void> clearCart(String sessionId) async {
    await _client
        .delete(
          _uri('cart_items', {'session_id': 'eq.$sessionId'}),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 6));
  }

  Future<void> addWishlistItem(String sessionId, int productId) async {
    await _client
        .post(
          _uri('wishlist_items'),
          headers: SupabaseConfig.headers(),
          body: jsonEncode({
            'session_id': sessionId,
            'product_id': productId,
          }),
        )
        .timeout(const Duration(seconds: 6));
  }

  Future<void> removeWishlistItem(String sessionId, int productId) async {
    await _client
        .delete(
          _uri('wishlist_items', {
            'session_id': 'eq.$sessionId',
            'product_id': 'eq.$productId',
          }),
          headers: SupabaseConfig.headers(),
        )
        .timeout(const Duration(seconds: 6));
  }

  Future<OrderConfirmation> placeOrder(
    OrderSubmission submission,
    List<CartItemModel> items,
  ) async {
    final randomSuffix = 100000 + Random().nextInt(899999);
    final orderNumber = 'ALC-$randomSuffix';

    try {
      final orderRes = await _client
          .post(
            _uri('orders'),
            headers: SupabaseConfig.headers(preferRepresentation: true),
            body: jsonEncode({
              'order_number': orderNumber,
              'session_id': submission.sessionId,
              'customer_name': submission.customerName,
              'phone': submission.phone,
              'email': submission.email,
              'address': submission.address,
              'city': submission.city,
              'state': submission.state,
              'pincode': submission.pincode,
              'delivery_type': submission.deliveryType,
              'delivery_charge': submission.deliveryCharge,
              'payment_method': submission.paymentMethod,
              'upi_id': submission.upiId,
              'coupon_code': submission.couponCode,
              'subtotal': submission.subtotal,
              'discount_amount': submission.discountAmount,
              'total_amount': submission.totalAmount,
              'status': 'confirmed',
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (orderRes.statusCode >= 200 && orderRes.statusCode < 300) {
        final createdList = jsonDecode(orderRes.body) as List;
        if (createdList.isNotEmpty) {
          final orderId = (createdList.first['id'] as num).toInt();
          final orderItemsPayload = items
              .map(
                (e) => {
                  'order_id': orderId,
                  if (e.productId != null && e.productId! > 0)
                    'product_id': e.productId,
                  'product_name': e.productName,
                  'brand_name': e.brandName,
                  'variant_label': e.variantLabel,
                  'unit_price': e.unitPrice,
                  'quantity': e.quantity,
                  'line_total': e.lineTotal,
                },
              )
              .toList();

          await _client
              .post(
                _uri('order_items'),
                headers: SupabaseConfig.headers(),
                body: jsonEncode(orderItemsPayload),
              )
              .timeout(const Duration(seconds: 8));

          await clearCart(submission.sessionId);

          return OrderConfirmation(
            orderNumber: orderNumber,
            customerName: submission.customerName,
            totalAmount: submission.totalAmount,
            deliveryType: submission.deliveryType,
            paymentMethod: submission.paymentMethod,
            syncedToSupabase: true,
          );
        }
      }
    } catch (_) {
      // Falls through to local confirmation so checkout still completes smoothly
      // if tables haven't been created in Supabase yet.
    }

    return OrderConfirmation(
      orderNumber: orderNumber,
      customerName: submission.customerName,
      totalAmount: submission.totalAmount,
      deliveryType: submission.deliveryType,
      paymentMethod: submission.paymentMethod,
      syncedToSupabase: false,
    );
  }

  Future<(String bookingRef, bool synced)> createEyeTestBooking(
    EyeTestBooking booking,
  ) async {
    final ref = 'EYE-${10000 + Random().nextInt(89999)}';
    final dateStr =
        '${booking.preferredDate.year.toString().padLeft(4, '0')}-'
        '${booking.preferredDate.month.toString().padLeft(2, '0')}-'
        '${booking.preferredDate.day.toString().padLeft(2, '0')}';

    try {
      final res = await _client
          .post(
            _uri('eye_test_bookings'),
            headers: SupabaseConfig.headers(preferRepresentation: true),
            body: jsonEncode({
              'booking_ref': ref,
              'full_name': booking.fullName,
              'phone': booking.phone,
              'preferred_date': dateStr,
              'preferred_time': booking.preferredTime,
              'store_location': booking.storeLocation,
              'service_type': booking.serviceType,
              'message': booking.message,
              'agreed_contact': booking.agreedContact,
              'status': 'confirmed',
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (res.statusCode >= 200 && res.statusCode < 300) {
        return (ref, true);
      }
    } catch (_) {
      // Graceful fallback if SQL schema isn't applied yet.
    }
    return (ref, false);
  }
}
