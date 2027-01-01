import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/fallback_data.dart';
import '../models/models.dart';
import '../services/supabase_service.dart';

class AlchemyAppState extends ChangeNotifier {
  AlchemyAppState({SupabaseService? service})
      : _service = service ?? SupabaseService(),
        sessionId = 'guest_${100000 + Random().nextInt(899999)}' {
    _cartItems = FallbackData.defaultSeedCart(sessionId);
    _appliedCoupon = FallbackData.coupons.first;
    _selectedProduct = FallbackData.products.first;
  }

  final SupabaseService _service;
  final String sessionId;

  AppPage _currentPage = AppPage.home;
  AppPage get currentPage => _currentPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _supabaseConnected = false;
  bool get supabaseConnected => _supabaseConnected;

  List<EyewearCategory> _categories = FallbackData.categories;
  List<EyewearCategory> get categories => _categories;

  List<BrandModel> _brands = FallbackData.brands;
  List<BrandModel> get brands => _brands;

  List<ProductModel> _products = FallbackData.products;
  List<ProductModel> get products => _products;

  List<ReviewModel> _reviews = FallbackData.reviews;
  List<ReviewModel> get reviews => _reviews;

  late ProductModel _selectedProduct;
  ProductModel get selectedProduct => _selectedProduct;

  List<CartItemModel> _cartItems = [];
  List<CartItemModel> get cartItems => List.unmodifiable(_cartItems);

  final Set<int> _wishlistIds = {1, 2};
  Set<int> get wishlistIds => Set.unmodifiable(_wishlistIds);

  CouponModel? _appliedCoupon;
  CouponModel? get appliedCoupon => _appliedCoupon;

  String? _collectionCategoryFilter;
  String? get collectionCategoryFilter => _collectionCategoryFilter;

  String? _collectionBrandFilter;
  String? get collectionBrandFilter => _collectionBrandFilter;

  String _globalSearchQuery = '';
  String get globalSearchQuery => _globalSearchQuery;

  OrderConfirmation? _lastOrderConfirmation;
  OrderConfirmation? get lastOrderConfirmation => _lastOrderConfirmation;

  final ScrollController scrollController = ScrollController();

  int get totalCartCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get cartSubtotal =>
      _cartItems.fold<double>(0, (sum, item) => sum + item.lineTotal);

  double get cartDiscount =>
      _appliedCoupon?.calculateDiscount(cartSubtotal) ?? 0;

  List<ProductModel> get bestSellers {
    final list = _products.where((p) => p.isBestseller).toList();
    return list.isEmpty ? _products.take(4).toList() : list;
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.fetchCategories(),
        _service.fetchBrands(),
        _service.fetchProducts(),
        _service.fetchReviews(),
      ]);

      final fetchedCategories = results[0] as List<EyewearCategory>;
      final fetchedBrands = results[1] as List<BrandModel>;
      final fetchedProducts = results[2] as List<ProductModel>;
      final fetchedReviews = results[3] as List<ReviewModel>;

      if (fetchedCategories.isNotEmpty) _categories = fetchedCategories;
      if (fetchedBrands.isNotEmpty) _brands = fetchedBrands;
      if (fetchedProducts.isNotEmpty) {
        _products = fetchedProducts;
        _selectedProduct = fetchedProducts.first;
      }
      if (fetchedReviews.isNotEmpty) _reviews = fetchedReviews;
      _supabaseConnected = true;

      // Sync existing Supabase cart if present for this session.
      try {
        final remoteCart = await _service.fetchCart(sessionId);
        if (remoteCart.isNotEmpty) {
          _cartItems = remoteCart;
        }
      } catch (_) {}
    } catch (_) {
      // Keep fallback data seamlessly when offline or before schema.sql is run.
      _supabaseConnected = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _scrollToTop() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void navigateTo(AppPage page) {
    _lastOrderConfirmation = null;
    if (page == AppPage.sunglasses) {
      _collectionCategoryFilter = 'Sunglasses';
      _collectionBrandFilter = null;
    } else if (page == AppPage.eyeglasses) {
      _collectionCategoryFilter = 'Eyeglasses';
      _collectionBrandFilter = null;
    } else if (page == AppPage.collections) {
      _collectionCategoryFilter = null;
      _collectionBrandFilter = null;
    }
    _currentPage = page;
    notifyListeners();
    _scrollToTop();
  }

  void openCollections({String? category, String? brand, String? search}) {
    _collectionCategoryFilter = category;
    _collectionBrandFilter = brand;
    if (search != null) _globalSearchQuery = search;
    if (category == 'Sunglasses' && brand == null) {
      _currentPage = AppPage.sunglasses;
    } else if (category == 'Eyeglasses' && brand == null) {
      _currentPage = AppPage.eyeglasses;
    } else {
      _currentPage = AppPage.collections;
    }
    notifyListeners();
    _scrollToTop();
  }

  void clearSearch() {
    _globalSearchQuery = '';
    notifyListeners();
  }

  void openProduct(ProductModel product) {
    _selectedProduct = product;
    _currentPage = AppPage.productDetail;
    notifyListeners();
    _scrollToTop();
  }

  bool isWishlisted(int productId) => _wishlistIds.contains(productId);

  Future<void> toggleWishlist(int productId) async {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
      notifyListeners();
      try {
        await _service.removeWishlistItem(sessionId, productId);
      } catch (_) {}
    } else {
      _wishlistIds.add(productId);
      notifyListeners();
      try {
        await _service.addWishlistItem(sessionId, productId);
      } catch (_) {}
    }
  }

  Future<void> addToCart(
    ProductModel product, {
    String? lensType,
    String? frameSize,
    String? frameColor,
  }) async {
    final chosenLens = lensType ??
        (product.lensOptions.isNotEmpty
            ? product.lensOptions.first.name
            : 'Standard Lens');
    final chosenSize = frameSize ??
        (product.frameSizes.isNotEmpty
            ? product.frameSizes.first
            : 'Medium');
    final chosenColor = frameColor ?? product.frameColor;
    final variant = '${product.category} • $chosenColor / $chosenLens';

    final existingIdx = _cartItems.indexWhere(
      (item) =>
          item.productId == product.id &&
          item.lensType == chosenLens &&
          item.frameSize == chosenSize &&
          item.frameColor == chosenColor,
    );

    if (existingIdx != -1) {
      final updated = _cartItems[existingIdx]
          .copyWith(quantity: _cartItems[existingIdx].quantity + 1);
      _cartItems[existingIdx] = updated;
      notifyListeners();
      if (updated.id != null) {
        try {
          await _service.updateCartItemQuantity(updated.id!, updated.quantity);
        } catch (_) {}
      }
      return;
    }

    final newItem = CartItemModel(
      sessionId: sessionId,
      productId: product.id,
      productName: product.name,
      brandName: product.brandName,
      category: product.category,
      variantLabel: variant,
      lensType: chosenLens,
      frameSize: chosenSize,
      frameColor: chosenColor,
      imageUrl: product.imageUrl,
      unitPrice: product.price,
      mrp: product.mrp,
      quantity: 1,
    );

    _cartItems = [..._cartItems, newItem];
    notifyListeners();

    try {
      final inserted = await _service.insertCartItem(newItem);
      if (inserted != null) {
        final idx = _cartItems.indexOf(newItem);
        if (idx != -1) {
          _cartItems[idx] = inserted;
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<void> updateCartQuantity(int index, int delta) async {
    if (index < 0 || index >= _cartItems.length) return;
    final item = _cartItems[index];
    final nextQty = item.quantity + delta;
    if (nextQty <= 0) {
      await removeCartItem(index);
      return;
    }
    _cartItems[index] = item.copyWith(quantity: nextQty);
    notifyListeners();
    if (item.id != null) {
      try {
        await _service.updateCartItemQuantity(item.id!, nextQty);
      } catch (_) {}
    }
  }

  Future<void> removeCartItem(int index) async {
    if (index < 0 || index >= _cartItems.length) return;
    final removed = _cartItems.removeAt(index);
    notifyListeners();
    if (removed.id != null) {
      try {
        await _service.deleteCartItem(removed.id!);
      } catch (_) {}
    }
  }

  Future<(bool ok, String message)> applyCouponCode(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return (false, 'Please enter a coupon code.');
    }
    CouponModel? coupon;
    try {
      coupon = await _service.validateCoupon(code);
    } catch (_) {
      for (final c in FallbackData.coupons) {
        if (c.code == code) {
          coupon = c;
          break;
        }
      }
    }
    if (coupon == null) {
      return (false, 'Invalid or expired coupon code. Try ALCHEMY10.');
    }
    if (cartSubtotal < coupon.minOrderAmount) {
      return (
        false,
        'Minimum order of ₹${coupon.minOrderAmount.round()} required for ${coupon.code}.',
      );
    }
    _appliedCoupon = coupon;
    notifyListeners();
    return (true, 'Coupon ${coupon.code} applied (${coupon.discountPercent}% OFF).');
  }

  void removeCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  Future<OrderConfirmation> submitOrder({
    required String customerName,
    required String phone,
    required String email,
    required String address,
    required String city,
    required String state,
    required String pincode,
    required String deliveryType,
    required double deliveryCharge,
    required String paymentMethod,
    String? upiId,
  }) async {
    final subtotal = cartSubtotal;
    final discount = cartDiscount;
    final total = (subtotal - discount + deliveryCharge).clamp(0, double.infinity).toDouble();

    final submission = OrderSubmission(
      sessionId: sessionId,
      customerName: customerName,
      phone: phone,
      email: email,
      address: address,
      city: city,
      state: state,
      pincode: pincode,
      deliveryType: deliveryType,
      deliveryCharge: deliveryCharge,
      paymentMethod: paymentMethod,
      upiId: upiId,
      couponCode: _appliedCoupon?.code,
      subtotal: subtotal,
      discountAmount: discount,
      totalAmount: total,
    );

    final confirmation = await _service.placeOrder(submission, _cartItems);
    _lastOrderConfirmation = confirmation;
    _cartItems = [];
    _appliedCoupon = null;
    notifyListeners();
    _scrollToTop();
    return confirmation;
  }

  Future<(String ref, bool synced)> submitEyeTestBooking(
    EyeTestBooking booking,
  ) {
    return _service.createEyeTestBooking(booking);
  }
}
