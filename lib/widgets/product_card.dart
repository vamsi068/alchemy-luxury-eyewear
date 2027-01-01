import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import 'alchemy_image.dart';

class GoldPillButton extends StatelessWidget {
  const GoldPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.trailingIcon,
    this.leadingIcon,
    this.fullWidth = false,
    this.verticalPadding = 12,
    this.horizontalPadding = 22,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final bool fullWidth;
  final double verticalPadding;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          decoration: BoxDecoration(
            gradient: AlchemyColors.goldButtonGradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AlchemyColors.gold.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 16, color: AlchemyColors.midnight),
                const SizedBox(width: 7),
              ],
              Text(
                label,
                style: AlchemyTheme.sans(
                  size: 13,
                  weight: FontWeight.w700,
                  color: AlchemyColors.midnight,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 7),
                Icon(trailingIcon, size: 16, color: AlchemyColors.midnight),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class DarkPillButton extends StatelessWidget {
  const DarkPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leadingIcon,
    this.trailingIcon,
    this.outlinedOnDark = false,
    this.fullWidth = false,
    this.verticalPadding = 12,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final bool outlinedOnDark;
  final bool fullWidth;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: fullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(
            horizontal: 20,
            vertical: verticalPadding,
          ),
          decoration: BoxDecoration(
            color: outlinedOnDark
                ? AlchemyColors.darkCard.withValues(alpha: 0.65)
                : AlchemyColors.midnight,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: outlinedOnDark
                  ? AlchemyColors.gold.withValues(alpha: 0.45)
                  : AlchemyColors.midnight,
            ),
          ),
          child: Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 15, color: AlchemyColors.textOnDark),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AlchemyTheme.sans(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AlchemyColors.textOnDark,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 7),
                Icon(trailingIcon, size: 15, color: AlchemyColors.goldLight),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Collection Grid Product Card (matches Collections screenshot).
class CollectionProductCard extends StatelessWidget {
  const CollectionProductCard({
    super.key,
    required this.product,
    required this.state,
    this.showFullAddButton = true,
  });

  final ProductModel product;
  final AlchemyAppState state;
  final bool showFullAddButton;

  @override
  Widget build(BuildContext context) {
    final wishlisted = state.isWishlisted(product.id);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => state.openProduct(product),
        child: Container(
          decoration: BoxDecoration(
            color: AlchemyColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AlchemyColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image box
              Stack(
                children: [
                  Container(
                    height: 148,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AlchemyColors.studioCardBg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: AlchemyImage(
                      url: product.imageUrl,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  if (product.badge != null && product.badge!.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: product.badge == 'TRENDING'
                              ? AlchemyColors.midnight
                              : AlchemyColors.goldLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          product.badge!,
                          style: AlchemyTheme.sans(
                            size: 9.5,
                            weight: FontWeight.w700,
                            color: product.badge == 'TRENDING'
                                ? AlchemyColors.textOnDark
                                : AlchemyColors.midnight,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: GestureDetector(
                      onTap: () => state.toggleWishlist(product.id),
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          wishlisted ? Icons.favorite : Icons.favorite_border,
                          size: 15,
                          color: wishlisted
                              ? AlchemyColors.dangerRed
                              : AlchemyColors.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                  if (showFullAddButton)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.visibility_outlined,
                          size: 14,
                          color: AlchemyColors.inkSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                product.brandName,
                style: AlchemyTheme.sans(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: AlchemyColors.inkMuted,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AlchemyTheme.sans(
                  size: 13,
                  weight: FontWeight.w600,
                  color: AlchemyColors.ink,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < product.rating.round()
                          ? Icons.star
                          : Icons.star_border,
                      size: 12,
                      color: AlchemyColors.gold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${product.rating.toStringAsFixed(1)} (${product.reviewCount})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AlchemyTheme.sans(
                        size: 11,
                        color: AlchemyColors.inkMuted,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      AlchemyTheme.formatInr(product.price),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AlchemyTheme.sans(
                        size: 14,
                        weight: FontWeight.w700,
                        color: AlchemyColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  if (product.mrp > product.price)
                    Flexible(
                      child: Text(
                        AlchemyTheme.formatInr(product.mrp),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AlchemyTheme.sans(
                          size: 11,
                          color: AlchemyColors.inkMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  if (!showFullAddButton) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        state.addToCart(product);
                        _showAddedSnack(context, product);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AlchemyColors.midnight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          size: 14,
                          color: AlchemyColors.textOnDark,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              if (showFullAddButton) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AlchemyColors.midnight,
                      foregroundColor: AlchemyColors.textOnDark,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      size: 14,
                      color: AlchemyColors.goldLight,
                    ),
                    label: Text(
                      'Add to Cart',
                      style: AlchemyTheme.sans(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AlchemyColors.textOnDark,
                      ),
                    ),
                    onPressed: () {
                      state.addToCart(product);
                      _showAddedSnack(context, product);
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared 4-Column Trust Strip shown above footer on Collections & Contact pages.
class SharedTrustStrip extends StatelessWidget {
  const SharedTrustStrip({
    super.key,
    this.items = const [
      (
        Icons.verified_user_outlined,
        '100% Genuine Brands',
        '100% authentic eyewear from world-leading luxury houses.'
      ),
      (
        Icons.diamond_outlined,
        'Premium Quality',
        'Handpicked collections with superior craftsmanship and comfort.'
      ),
      (
        Icons.visibility_outlined,
        'Expert Eye Care',
        'Comprehensive computerized eye examination by certified optometrists.'
      ),
      (
        Icons.support_agent_outlined,
        'Easy Returns & Support',
        'Dedicated service for repairs, fittings and hassle-free returns.'
      ),
    ],
  });

  final List<(IconData, String, String)> items;

  @override
  Widget build(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 820;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AlchemyColors.warmCream,
        border: Border(
          top: BorderSide(color: AlchemyColors.borderLight),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: isCompact
              ? Wrap(
                  spacing: 20,
                  runSpacing: 16,
                  children: items
                      .map((item) => SizedBox(width: 240, child: _tile(item)))
                      .toList(),
                )
              : Row(
                  children: items
                      .map((item) => Expanded(child: _tile(item)))
                      .toList(),
                ),
        ),
      ),
    );
  }

  Widget _tile((IconData, String, String) item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AlchemyColors.goldSoftTint,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AlchemyColors.gold.withValues(alpha: 0.3),
              ),
            ),
            child: Icon(item.$1, size: 18, color: AlchemyColors.goldDark),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.$2,
                  style: AlchemyTheme.sans(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: AlchemyColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.$3,
                  style: AlchemyTheme.sans(
                    size: 11,
                    color: AlchemyColors.inkSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _showAddedSnack(BuildContext context, ProductModel product) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: AlchemyColors.midnight,
      behavior: SnackBarBehavior.floating,
      content: Text(
        'Added ${product.brandName} ${product.name} to your cart',
        style: AlchemyTheme.sans(size: 13, color: AlchemyColors.textOnDark),
      ),
      duration: const Duration(seconds: 2),
    ),
  );
}
