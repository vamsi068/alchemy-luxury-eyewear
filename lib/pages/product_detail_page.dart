import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class ProductDetailPage extends StatefulWidget {
  const ProductDetailPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int _selectedImageIdx = 0;
  int _selectedLensIdx = 0;
  int _selectedSizeIdx = 0;
  int _selectedColorIdx = 0;
  int _expandedAccordion = 0;
  int? _lastProductId;

  @override
  void didUpdateWidget(covariant ProductDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_lastProductId != widget.state.selectedProduct.id) {
      _selectedImageIdx = 0;
      _selectedLensIdx = 0;
      _selectedSizeIdx = 0;
      _selectedColorIdx = 0;
      _lastProductId = widget.state.selectedProduct.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.state.selectedProduct;
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 880;
    final gallery = product.galleryUrls.isNotEmpty
        ? product.galleryUrls
        : [product.imageUrl];
    final safeImgIdx = _selectedImageIdx.clamp(0, gallery.length - 1);

    return Column(
      children: [
        // Main showcase
        Container(
          width: double.infinity,
          color: AlchemyColors.creamBg,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb + SKU bar
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runSpacing: 8,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _crumb('Home', () => widget.state.navigateTo(AppPage.home)),
                          _crumbSep(),
                          _crumb(
                            product.category,
                            () => widget.state.openCollections(
                              category: product.category,
                            ),
                          ),
                          _crumbSep(),
                          Text(
                            '${product.brandName} ${product.name}',
                            style: AlchemyTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: AlchemyColors.goldDark,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'SKU: ${product.sku}',
                            style: AlchemyTheme.sans(
                              size: 11.5,
                              color: AlchemyColors.inkMuted,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AlchemyColors.successGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            product.inStock ? 'In Stock' : 'Made to Order',
                            style: AlchemyTheme.sans(
                              size: 11.5,
                              weight: FontWeight.w600,
                              color: AlchemyColors.successGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  isCompact
                      ? Column(
                          children: [
                            _buildGallery(product, gallery, safeImgIdx),
                            const SizedBox(height: 24),
                            _buildDetailPanel(context, product),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildGallery(product, gallery, safeImgIdx),
                            ),
                            const SizedBox(width: 34),
                            Expanded(
                              flex: 6,
                              child: _buildDetailPanel(context, product),
                            ),
                          ],
                        ),
                ],
              ),
            ),
          ),
        ),
        // Bottom band: Complete The Look + Accordion + Free Eye Test promo
        _buildLowerBand(context, product),
      ],
    );
  }

  Widget _crumb(String text, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Text(
          text,
          style: AlchemyTheme.sans(
            size: 11.5,
            color: AlchemyColors.inkSecondary,
          ),
        ),
      ),
    );
  }

  Widget _crumbSep() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Text(
        '>',
        style: AlchemyTheme.sans(size: 11, color: AlchemyColors.inkMuted),
      ),
    );
  }

  Widget _buildGallery(
    ProductModel product,
    List<String> gallery,
    int safeIdx,
  ) {
    final wishlisted = widget.state.isWishlisted(product.id);

    return Column(
      children: [
        Stack(
          children: [
            Container(
              height: 340,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AlchemyColors.studioCardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AlchemyColors.borderLight),
              ),
              child: AlchemyImage(
                url: gallery[safeIdx],
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            if (product.badge != null)
              Positioned(
                top: 14,
                left: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AlchemyColors.midnight,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    product.badge!,
                    style: AlchemyTheme.sans(
                      size: 10,
                      weight: FontWeight.w700,
                      color: AlchemyColors.goldLight,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 12,
              right: 12,
              child: Row(
                children: [
                  _circleAction(
                    wishlisted ? Icons.favorite : Icons.favorite_border,
                    wishlisted
                        ? AlchemyColors.dangerRed
                        : AlchemyColors.ink,
                    () => widget.state.toggleWishlist(product.id),
                  ),
                  const SizedBox(width: 8),
                  _circleAction(
                    Icons.share_outlined,
                    AlchemyColors.ink,
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Product link copied for ${product.brandName} ${product.name}',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(gallery.length.clamp(1, 4), (idx) {
            final active = idx == safeIdx;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _selectedImageIdx = idx),
                child: Container(
                  height: 70,
                  margin: EdgeInsets.only(right: idx == 3 ? 0 : 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: active
                          ? AlchemyColors.gold
                          : AlchemyColors.borderLight,
                      width: active ? 2 : 1,
                    ),
                  ),
                  child: AlchemyImage(
                    url: gallery[idx],
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _galleryTrust(
                Icons.verified_outlined,
                '100% Genuine ${product.brandName}',
                'Original Product',
              ),
            ),
            Expanded(
              child: _galleryTrust(
                Icons.local_shipping_outlined,
                'Free & Secure Shipping',
                'Pan India Delivery',
              ),
            ),
            Expanded(
              child: _galleryTrust(
                Icons.autorenew,
                '7 Days Easy Return',
                'No Questions Asked',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _circleAction(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          border: Border.all(color: AlchemyColors.borderLight),
        ),
        child: Icon(icon, size: 17, color: color),
      ),
    );
  }

  Widget _galleryTrust(IconData icon, String title, String sub) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AlchemyColors.goldDark),
        const SizedBox(width: 7),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AlchemyTheme.sans(size: 11, weight: FontWeight.w700),
              ),
              Text(
                sub,
                style: AlchemyTheme.sans(
                  size: 10,
                  color: AlchemyColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailPanel(BuildContext context, ProductModel product) {
    final lensOpts = product.lensOptions;
    final sizeOpts = product.frameSizes;
    final colorOpts = product.frameColors;

    final chosenLens = lensOpts.isNotEmpty
        ? lensOpts[_selectedLensIdx.clamp(0, lensOpts.length - 1)].name
        : 'Standard';
    final chosenSize = sizeOpts.isNotEmpty
        ? sizeOpts[_selectedSizeIdx.clamp(0, sizeOpts.length - 1)]
        : 'Medium';
    final chosenColor = colorOpts.isNotEmpty
        ? colorOpts[_selectedColorIdx.clamp(0, colorOpts.length - 1)].name
        : product.frameColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.brandName,
          style: AlchemyTheme.sans(
            size: 12,
            weight: FontWeight.w700,
            color: AlchemyColors.inkSecondary,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 10,
          children: [
            Text(
              product.name,
              style: AlchemyTheme.serif(
                size: 38,
                weight: FontWeight.w700,
                color: AlchemyColors.ink,
                height: 1.05,
              ),
            ),
            if (product.modelCode.isNotEmpty)
              Text(
                product.modelCode,
                style: AlchemyTheme.serif(
                  size: 20,
                  color: AlchemyColors.inkMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          product.subtitle,
          style: AlchemyTheme.sans(
            size: 13,
            color: AlchemyColors.inkSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ...List.generate(
              5,
              (_) => const Icon(Icons.star, size: 15, color: AlchemyColors.gold),
            ),
            const SizedBox(width: 6),
            Text(
              '${product.rating} (${product.reviewCount} Reviews)',
              style: AlchemyTheme.sans(
                size: 12.5,
                weight: FontWeight.w600,
                decoration: TextDecoration.underline,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '|   ${product.soldCountLabel}',
              style: AlchemyTheme.sans(
                size: 12.5,
                color: AlchemyColors.inkSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              AlchemyTheme.formatInr(product.price),
              style: AlchemyTheme.sans(
                size: 28,
                weight: FontWeight.w800,
                color: AlchemyColors.ink,
              ),
            ),
            const SizedBox(width: 10),
            if (product.mrp > product.price)
              Text(
                AlchemyTheme.formatInr(product.mrp),
                style: AlchemyTheme.sans(
                  size: 16,
                  color: AlchemyColors.inkMuted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            const SizedBox(width: 10),
            if (product.discountPercent > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AlchemyColors.goldSoftTint,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: AlchemyColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  '${product.discountPercent}% OFF',
                  style: AlchemyTheme.sans(
                    size: 11,
                    weight: FontWeight.w700,
                    color: AlchemyColors.goldDark,
                  ),
                ),
              ),
          ],
        ),
        Text(
          'Inclusive of all taxes',
          style: AlchemyTheme.sans(size: 11, color: AlchemyColors.inkMuted),
        ),
        const SizedBox(height: 12),
        Text(
          product.description,
          style: AlchemyTheme.sans(
            size: 13,
            color: AlchemyColors.inkSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 18),

        // Lens Type selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Lens Type',
              style: AlchemyTheme.sans(size: 12.5, weight: FontWeight.w700),
            ),
            Text(
              'View Lens Guide',
              style: AlchemyTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: AlchemyColors.goldDark,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: List.generate(lensOpts.length, (idx) {
            final opt = lensOpts[idx];
            final active = idx == _selectedLensIdx;
            return GestureDetector(
              onTap: () => setState(() => _selectedLensIdx = idx),
              child: Container(
                width: 158,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? AlchemyColors.goldSoftTint
                      : AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: active
                        ? AlchemyColors.gold
                        : AlchemyColors.borderLight,
                    width: active ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: hexToColor(opt.hex),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AlchemyTheme.sans(
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            opt.tag,
                            style: AlchemyTheme.sans(
                              size: 10.5,
                              color: AlchemyColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),

        // Frame Size selector
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Frame Size',
              style: AlchemyTheme.sans(size: 12.5, weight: FontWeight.w700),
            ),
            Text(
              'Size Guide',
              style: AlchemyTheme.sans(
                size: 11.5,
                weight: FontWeight.w600,
                color: AlchemyColors.goldDark,
                decoration: TextDecoration.underline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: List.generate(sizeOpts.length, (idx) {
            final active = idx == _selectedSizeIdx;
            return GestureDetector(
              onTap: () => setState(() => _selectedSizeIdx = idx),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? AlchemyColors.goldSoftTint
                      : AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: active
                        ? AlchemyColors.gold
                        : AlchemyColors.borderLight,
                  ),
                ),
                child: Text(
                  sizeOpts[idx],
                  style: AlchemyTheme.sans(
                    size: 12,
                    weight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),

        // Frame Colour swatches
        Text(
          'Frame Colour: $chosenColor',
          style: AlchemyTheme.sans(size: 12.5, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Row(
          children: List.generate(colorOpts.length, (idx) {
            final opt = colorOpts[idx];
            final active = idx == _selectedColorIdx;
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => setState(() => _selectedColorIdx = idx),
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active
                          ? AlchemyColors.gold
                          : AlchemyColors.borderLight,
                      width: active ? 2 : 1,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 12,
                    backgroundColor: hexToColor(opt.hex),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 20),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: DarkPillButton(
                label: 'Add to Cart',
                leadingIcon: Icons.shopping_cart_outlined,
                fullWidth: true,
                onTap: () {
                  widget.state.addToCart(
                    product,
                    lensType: chosenLens,
                    frameSize: chosenSize,
                    frameColor: chosenColor,
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AlchemyColors.midnight,
                      content: Text(
                        'Added ${product.name} ($chosenLens, $chosenSize) to cart',
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GoldPillButton(
                label: 'Buy Now',
                leadingIcon: Icons.flash_on,
                fullWidth: true,
                onTap: () async {
                  await widget.state.addToCart(
                    product,
                    lensType: chosenLens,
                    frameSize: chosenSize,
                    frameColor: chosenColor,
                  );
                  widget.state.navigateTo(AppPage.cart);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AlchemyColors.whatsappGreen,
              backgroundColor: AlchemyColors.whatsappGreen.withValues(alpha: 0.06),
              side: BorderSide(
                color: AlchemyColors.whatsappGreen.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
            ),
            icon: const Icon(Icons.chat_outlined, size: 17),
            label: Text(
              'Order on WhatsApp →',
              style: AlchemyTheme.sans(
                size: 13,
                weight: FontWeight.w700,
                color: AlchemyColors.whatsappGreen,
              ),
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'WhatsApp concierge ready for ${product.brandName} ${product.name} (+91 98765 43210)',
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        const Divider(color: AlchemyColors.borderLight),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _miniTrust(Icons.verified_user_outlined, '100% Genuine Product'),
            _miniTrust(Icons.lock_outline, 'Secure Payments'),
            _miniTrust(Icons.headset_mic_outlined, 'Expert Support'),
          ],
        ),
      ],
    );
  }

  Widget _miniTrust(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AlchemyColors.goldDark),
        const SizedBox(width: 5),
        Text(
          label,
          style: AlchemyTheme.sans(size: 11, color: AlchemyColors.inkSecondary),
        ),
      ],
    );
  }

  Widget _buildLowerBand(BuildContext context, ProductModel product) {
    final isCompact = MediaQuery.sizeOf(context).width < 940;
    final related = widget.state.products
        .where((p) => p.id != product.id)
        .take(4)
        .toList();

    return Container(
      width: double.infinity,
      color: AlchemyColors.warmCream,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _completeTheLook(related),
                    const SizedBox(height: 22),
                    _productAccordion(product),
                    const SizedBox(height: 18),
                    _eyeTestMiniCard(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: _completeTheLook(related)),
                    const SizedBox(width: 24),
                    Expanded(flex: 3, child: _productAccordion(product)),
                    const SizedBox(width: 18),
                    SizedBox(width: 195, child: _eyeTestMiniCard()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _completeTheLook(List<ProductModel> related) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: 12,
          runSpacing: 8,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOU MAY ALSO LIKE',
                  style: AlchemyTheme.sans(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AlchemyColors.goldDark,
                    letterSpacing: 1.4,
                  ),
                ),
                Text(
                  'Complete The Look',
                  style: AlchemyTheme.serif(size: 26, weight: FontWeight.w700),
                ),
              ],
            ),
            GestureDetector(
              onTap: () => widget.state.navigateTo(AppPage.collections),
              child: Text(
                'View All Products →',
                style: AlchemyTheme.sans(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AlchemyColors.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: related.map((item) {
            return SizedBox(
              width: 158,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => widget.state.openProduct(item),
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: AlchemyColors.cardWhite,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AlchemyColors.borderLight),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AlchemyImage(
                          url: item.imageUrl,
                          height: 86,
                          width: double.infinity,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.brandName,
                          style: AlchemyTheme.sans(
                            size: 9.5,
                            weight: FontWeight.w700,
                            color: AlchemyColors.inkMuted,
                          ),
                        ),
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AlchemyTheme.sans(
                            size: 11.5,
                            weight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AlchemyTheme.formatInr(item.price),
                              style: AlchemyTheme.sans(
                                size: 12.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => widget.state.addToCart(item),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AlchemyColors.midnight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.add,
                                  size: 13,
                                  color: AlchemyColors.textOnDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _productAccordion(ProductModel product) {
    final sections = [
      (
        'Product Description',
        product.description,
      ),
      (
        'Specifications',
        product.specifications.entries
            .map((e) => '${e.key}: ${e.value}')
            .join('\n'),
      ),
      (
        'Shipping & Returns',
        product.shippingInfo,
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AlchemyColors.borderLight),
      ),
      child: Column(
        children: List.generate(sections.length, (idx) {
          final open = _expandedAccordion == idx;
          return Column(
            children: [
              InkWell(
                onTap: () => setState(() {
                  _expandedAccordion = open ? -1 : idx;
                }),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        sections[idx].$1,
                        style: AlchemyTheme.sans(
                          size: 12.5,
                          weight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        open ? Icons.remove : Icons.add,
                        size: 16,
                        color: AlchemyColors.inkSecondary,
                      ),
                    ],
                  ),
                ),
              ),
              if (open)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      sections[idx].$2,
                      style: AlchemyTheme.sans(
                        size: 11.5,
                        color: AlchemyColors.inkSecondary,
                        height: 1.55,
                      ),
                    ),
                  ),
                ),
              if (idx < sections.length - 1)
                const Divider(height: 1, color: AlchemyColors.borderLight),
            ],
          );
        }),
      ),
    );
  }

  Widget _eyeTestMiniCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AlchemyColors.heroDarkGradient,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AlchemyColors.gold.withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'FREE EYE TEST',
            style: AlchemyTheme.sans(
              size: 10,
              weight: FontWeight.w700,
              color: AlchemyColors.goldLight,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Comprehensive Eye Examination Worth ₹999',
            style: AlchemyTheme.serif(
              size: 20,
              weight: FontWeight.w700,
              color: AlchemyColors.textOnDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 14),
          DarkPillButton(
            label: 'Book Appointment',
            trailingIcon: Icons.arrow_forward,
            outlinedOnDark: true,
            fullWidth: true,
            verticalPadding: 9,
            onTap: () => widget.state.navigateTo(AppPage.contact),
          ),
        ],
      ),
    );
  }
}
