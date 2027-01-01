enum AppPage {
  home,
  collections,
  sunglasses,
  eyeglasses,
  productDetail,
  brands,
  about,
  contact,
  cart,
}

class EyewearCategory {
  const EyewearCategory({
    required this.id,
    required this.slug,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    this.displayOrder = 0,
  });

  final int id;
  final String slug;
  final String name;
  final String subtitle;
  final String imageUrl;
  final int displayOrder;

  factory EyewearCategory.fromJson(Map<String, dynamic> json) {
    return EyewearCategory(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class BrandModel {
  const BrandModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.tagline,
    required this.stylesCount,
    required this.imageUrl,
    this.badge,
    this.categoryTags = const [],
    this.isFeatured = true,
    this.displayOrder = 0,
  });

  final int id;
  final String slug;
  final String name;
  final String tagline;
  final String stylesCount;
  final String? badge;
  final List<String> categoryTags;
  final String imageUrl;
  final bool isFeatured;
  final int displayOrder;

  factory BrandModel.fromJson(Map<String, dynamic> json) {
    final rawTags = json['category_tags'];
    return BrandModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      tagline: json['tagline']?.toString() ?? '',
      stylesCount: json['styles_count']?.toString() ?? '',
      badge: json['badge']?.toString(),
      categoryTags: rawTags is List
          ? rawTags.map((e) => e.toString()).toList()
          : const [],
      imageUrl: json['image_url']?.toString() ?? '',
      isFeatured: json['is_featured'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class LensOption {
  const LensOption({required this.name, required this.tag, required this.hex});

  final String name;
  final String tag;
  final String hex;

  factory LensOption.fromJson(Map<String, dynamic> json) {
    return LensOption(
      name: json['name']?.toString() ?? 'Classic Lens',
      tag: json['tag']?.toString() ?? 'UV400',
      hex: json['hex']?.toString() ?? '#2E4234',
    );
  }
}

class FrameColorOption {
  const FrameColorOption({required this.name, required this.hex});

  final String name;
  final String hex;

  factory FrameColorOption.fromJson(Map<String, dynamic> json) {
    return FrameColorOption(
      name: json['name']?.toString() ?? 'Black',
      hex: json['hex']?.toString() ?? '#1A1D24',
    );
  }
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.sku,
    required this.slug,
    required this.brandName,
    required this.name,
    required this.modelCode,
    required this.subtitle,
    required this.description,
    required this.specifications,
    required this.shippingInfo,
    required this.category,
    required this.gender,
    required this.frameShape,
    required this.frameColor,
    required this.price,
    required this.mrp,
    required this.rating,
    required this.reviewCount,
    required this.soldCountLabel,
    required this.inStock,
    required this.isBestseller,
    required this.imageUrl,
    required this.galleryUrls,
    required this.lensOptions,
    required this.frameSizes,
    required this.frameColors,
    this.badge,
  });

  final int id;
  final String sku;
  final String slug;
  final String brandName;
  final String name;
  final String modelCode;
  final String subtitle;
  final String description;
  final Map<String, String> specifications;
  final String shippingInfo;
  final String category;
  final String gender;
  final String frameShape;
  final String frameColor;
  final double price;
  final double mrp;
  final double rating;
  final int reviewCount;
  final String soldCountLabel;
  final String? badge;
  final bool inStock;
  final bool isBestseller;
  final String imageUrl;
  final List<String> galleryUrls;
  final List<LensOption> lensOptions;
  final List<String> frameSizes;
  final List<FrameColorOption> frameColors;

  int get discountPercent {
    if (mrp <= 0 || mrp <= price) return 0;
    return (((mrp - price) / mrp) * 100).round();
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final specsRaw = json['specifications'];
    final specs = <String, String>{};
    if (specsRaw is Map) {
      specsRaw.forEach((key, value) {
        specs[key.toString()] = value.toString();
      });
    }

    final galleryRaw = json['gallery_urls'];
    final gallery = galleryRaw is List
        ? galleryRaw.map((e) => e.toString()).toList()
        : <String>[];
    final mainImg = json['image_url']?.toString() ?? '';
    if (gallery.isEmpty && mainImg.isNotEmpty) {
      gallery.add(mainImg);
    }

    final lensRaw = json['lens_options'];
    final lenses = lensRaw is List
        ? lensRaw
            .whereType<Map>()
            .map((e) => LensOption.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [
            LensOption(name: 'G-15 Green', tag: 'Classic', hex: '#2E4234'),
            LensOption(name: 'Blue Mirror', tag: 'Trending', hex: '#356B9A'),
            LensOption(name: 'Brown Classic', tag: 'UV400', hex: '#7A4B2B'),
          ];

    final sizesRaw = json['frame_sizes'];
    final sizes = sizesRaw is List && sizesRaw.isNotEmpty
        ? sizesRaw.map((e) => e.toString()).toList()
        : const ['Medium (58mm)', 'Large (62mm)', 'Small (55mm)'];

    final colorsRaw = json['frame_colors'];
    final colors = colorsRaw is List && colorsRaw.isNotEmpty
        ? colorsRaw
            .whereType<Map>()
            .map((e) => FrameColorOption.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [
            FrameColorOption(name: 'Black', hex: '#1A1D24'),
            FrameColorOption(name: 'Gold', hex: '#C8A96A'),
          ];

    return ProductModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      sku: json['sku']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      brandName: json['brand_name']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      modelCode: json['model_code']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      specifications: specs,
      shippingInfo: json['shipping_info']?.toString() ??
          'Free insured pan-India delivery in 2-4 business days. 7-day easy returns.',
      category: json['category']?.toString() ?? 'Sunglasses',
      gender: json['gender']?.toString() ?? 'Unisex',
      frameShape: json['frame_shape']?.toString() ?? 'Wayfarer',
      frameColor: json['frame_color']?.toString() ?? 'Black',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['review_count'] as num?)?.toInt() ?? 0,
      soldCountLabel: json['sold_count_label']?.toString() ?? '1k+ Sold',
      badge: json['badge']?.toString(),
      inStock: json['in_stock'] as bool? ?? true,
      isBestseller: json['is_bestseller'] as bool? ?? false,
      imageUrl: mainImg,
      galleryUrls: gallery,
      lensOptions: lenses,
      frameSizes: sizes,
      frameColors: colors,
    );
  }
}

class CartItemModel {
  const CartItemModel({
    this.id,
    required this.sessionId,
    this.productId,
    required this.productName,
    required this.brandName,
    required this.category,
    required this.variantLabel,
    required this.lensType,
    required this.frameSize,
    required this.frameColor,
    required this.imageUrl,
    required this.unitPrice,
    required this.mrp,
    required this.quantity,
  });

  final int? id;
  final String sessionId;
  final int? productId;
  final String productName;
  final String brandName;
  final String category;
  final String variantLabel;
  final String lensType;
  final String frameSize;
  final String frameColor;
  final String imageUrl;
  final double unitPrice;
  final double mrp;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  CartItemModel copyWith({int? id, int? quantity}) {
    return CartItemModel(
      id: id ?? this.id,
      sessionId: sessionId,
      productId: productId,
      productName: productName,
      brandName: brandName,
      category: category,
      variantLabel: variantLabel,
      lensType: lensType,
      frameSize: frameSize,
      frameColor: frameColor,
      imageUrl: imageUrl,
      unitPrice: unitPrice,
      mrp: mrp,
      quantity: quantity ?? this.quantity,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: (json['id'] as num?)?.toInt(),
      sessionId: json['session_id']?.toString() ?? '',
      productId: (json['product_id'] as num?)?.toInt(),
      productName: json['product_name']?.toString() ?? '',
      brandName: json['brand_name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      variantLabel: json['variant_label']?.toString() ?? '',
      lensType: json['lens_type']?.toString() ?? '',
      frameSize: json['frame_size']?.toString() ?? '',
      frameColor: json['frame_color']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? '',
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      mrp: (json['mrp'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toInsertJson() {
    return {
      'session_id': sessionId,
      if (productId != null && productId! > 0) 'product_id': productId,
      'product_name': productName,
      'brand_name': brandName,
      'category': category,
      'variant_label': variantLabel,
      'lens_type': lensType,
      'frame_size': frameSize,
      'frame_color': frameColor,
      'image_url': imageUrl,
      'unit_price': unitPrice,
      'mrp': mrp,
      'quantity': quantity,
    };
  }
}

class CouponModel {
  const CouponModel({
    required this.code,
    required this.description,
    required this.discountPercent,
    required this.minOrderAmount,
    this.maxDiscount,
  });

  final String code;
  final String description;
  final int discountPercent;
  final double minOrderAmount;
  final double? maxDiscount;

  double calculateDiscount(double subtotal) {
    if (subtotal < minOrderAmount) return 0;
    final raw = subtotal * (discountPercent / 100);
    if (maxDiscount != null && raw > maxDiscount!) {
      return maxDiscount!;
    }
    return raw.roundToDouble();
  }

  factory CouponModel.fromJson(Map<String, dynamic> json) {
    return CouponModel(
      code: json['code']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      discountPercent: (json['discount_percent'] as num?)?.toInt() ?? 10,
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0,
      maxDiscount: (json['max_discount'] as num?)?.toDouble(),
    );
  }
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.customerName,
    required this.city,
    required this.rating,
    required this.comment,
    required this.avatarUrl,
    this.source = 'Google',
  });

  final int id;
  final String customerName;
  final String city;
  final int rating;
  final String comment;
  final String avatarUrl;
  final String source;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      customerName: json['customer_name']?.toString() ?? '',
      city: json['city']?.toString() ?? 'Bengaluru',
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: json['comment']?.toString() ?? '',
      avatarUrl: json['avatar_url']?.toString() ?? '',
      source: json['source']?.toString() ?? 'Google',
    );
  }
}

class OrderSubmission {
  const OrderSubmission({
    required this.sessionId,
    required this.customerName,
    required this.phone,
    required this.email,
    required this.address,
    required this.city,
    required this.state,
    required this.pincode,
    required this.deliveryType,
    required this.deliveryCharge,
    required this.paymentMethod,
    this.upiId,
    this.couponCode,
    required this.subtotal,
    required this.discountAmount,
    required this.totalAmount,
  });

  final String sessionId;
  final String customerName;
  final String phone;
  final String email;
  final String address;
  final String city;
  final String state;
  final String pincode;
  final String deliveryType;
  final double deliveryCharge;
  final String paymentMethod;
  final String? upiId;
  final String? couponCode;
  final double subtotal;
  final double discountAmount;
  final double totalAmount;
}

class OrderConfirmation {
  const OrderConfirmation({
    required this.orderNumber,
    required this.customerName,
    required this.totalAmount,
    required this.deliveryType,
    required this.paymentMethod,
    required this.syncedToSupabase,
  });

  final String orderNumber;
  final String customerName;
  final double totalAmount;
  final String deliveryType;
  final String paymentMethod;
  final bool syncedToSupabase;
}

class EyeTestBooking {
  const EyeTestBooking({
    required this.fullName,
    required this.phone,
    required this.preferredDate,
    required this.preferredTime,
    required this.storeLocation,
    required this.serviceType,
    required this.message,
    required this.agreedContact,
  });

  final String fullName;
  final String phone;
  final DateTime preferredDate;
  final String preferredTime;
  final String storeLocation;
  final String serviceType;
  final String message;
  final bool agreedContact;
}
