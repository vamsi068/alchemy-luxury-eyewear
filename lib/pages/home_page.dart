import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _heroIndex = 0;

  static const _heroSlides = [
    (
      eyebrow: 'NEW SEASON COLLECTION 2025',
      titleLine1: 'See Luxury',
      titleLine2: 'Clearly',
      subtitle:
          'Discover timeless frames and premium sunglasses crafted for those who appreciate fine detail, comfort and style.',
      imageUrl:
          'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=1200&q=80',
      spotlightIndex: 0,
    ),
    (
      eyebrow: 'ITALIAN ATELIER EYEWEAR',
      titleLine1: 'Crafted For',
      titleLine2: 'Distinction',
      subtitle:
          'Hand-polished acetates and featherlight titanium frames from Tom Ford, Gucci, Prada and Persol.',
      imageUrl:
          'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=1200&q=80',
      spotlightIndex: 2,
    ),
    (
      eyebrow: 'PRECISION OPTOMETRY',
      titleLine1: 'Vision Meets',
      titleLine2: 'Elegance',
      subtitle:
          'Experience complimentary computerized eye examinations at our flagship MG Road boutique in Bengaluru.',
      imageUrl:
          'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=1200&q=80',
      spotlightIndex: 3,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeroSection(context),
        _buildCategoriesSection(context),
        _buildBestSellersSection(context),
        _buildWhyAlchemySection(context),
      ],
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 860;
    final slide = _heroSlides[_heroIndex];
    final products = widget.state.products;
    final spotlightProduct =
        products.isNotEmpty
            ? products[slide.spotlightIndex % products.length]
            : null;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AlchemyColors.heroDarkGradient),
      child: Stack(
        children: [
          // Subtle editorial background image on the right
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: isCompact ? 1.0 : 0.56,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0xBB000000),
                      Color(0xDD000000),
                    ],
                    stops: [0.0, 0.35, 1.0],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: Opacity(
                    opacity: isCompact ? 0.28 : 0.72,
                    child: AlchemyImage(
                      url: slide.imageUrl,
                      fit: BoxFit.cover,
                      darkFallback: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Subtle gold radial ambient glow
          Positioned(
            right: 80,
            top: -40,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AlchemyColors.gold.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: isCompact ? 38 : 54,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 24,
                                    height: 1,
                                    color: AlchemyColors.goldLight,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    slide.eyebrow,
                                    style: AlchemyTheme.sans(
                                      size: 11,
                                      weight: FontWeight.w600,
                                      color: AlchemyColors.goldLight,
                                      letterSpacing: 1.8,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Text(
                                slide.titleLine1,
                                style: AlchemyTheme.serif(
                                  size: isCompact ? 42 : 58,
                                  weight: FontWeight.w600,
                                  color: AlchemyColors.textOnDark,
                                  height: 1.0,
                                ),
                              ),
                              Text(
                                slide.titleLine2,
                                style: AlchemyTheme.serif(
                                  size: isCompact ? 42 : 58,
                                  weight: FontWeight.w600,
                                  fontStyle: FontStyle.italic,
                                  color: AlchemyColors.goldLight,
                                  height: 1.02,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 420),
                                child: Text(
                                  slide.subtitle,
                                  style: AlchemyTheme.sans(
                                    size: 13.5,
                                    color: AlchemyColors.textOnDarkMuted,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                              Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                children: [
                                  GoldPillButton(
                                    label: 'Shop Collection',
                                    trailingIcon: Icons.arrow_forward,
                                    onTap: () => widget.state
                                        .navigateTo(AppPage.collections),
                                  ),
                                  DarkPillButton(
                                    label: 'Visit Store',
                                    leadingIcon: Icons.location_on_outlined,
                                    outlinedOnDark: true,
                                    onTap: () => widget.state
                                        .navigateTo(AppPage.contact),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 22),
                              Wrap(
                                spacing: 16,
                                runSpacing: 8,
                                children: [
                                  _heroTrustBadge(
                                    Icons.verified_user_outlined,
                                    '100% Genuine Brands',
                                  ),
                                  _heroTrustBadge(
                                    Icons.diamond_outlined,
                                    'Premium Quality',
                                  ),
                                  _heroTrustBadge(
                                    Icons.visibility_outlined,
                                    'Expert Eye Care',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (!isCompact && spotlightProduct != null)
                          Expanded(
                            flex: 5,
                            child: Align(
                              alignment: Alignment.bottomRight,
                              child: _FloatingProductSpotlight(
                                product: spotlightProduct,
                                onTap: () =>
                                    widget.state.openProduct(spotlightProduct),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    // Slide counter & indicators
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 1.5,
                              color: AlchemyColors.goldLight,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '0${_heroIndex + 1} — 0${_heroSlides.length}',
                              style: AlchemyTheme.sans(
                                size: 11.5,
                                weight: FontWeight.w600,
                                color: AlchemyColors.textOnDarkMuted,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: List.generate(_heroSlides.length, (idx) {
                            final active = idx == _heroIndex;
                            return GestureDetector(
                              onTap: () => setState(() => _heroIndex = idx),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: active ? 22 : 7,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: active
                                      ? AlchemyColors.goldLight
                                      : AlchemyColors.textOnDarkMuted
                                          .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                        Row(
                          children: [
                            _slideArrow(Icons.chevron_left, () {
                              setState(() {
                                _heroIndex =
                                    (_heroIndex - 1 + _heroSlides.length) %
                                        _heroSlides.length;
                              });
                            }),
                            const SizedBox(width: 6),
                            _slideArrow(Icons.chevron_right, () {
                              setState(() {
                                _heroIndex =
                                    (_heroIndex + 1) % _heroSlides.length;
                              });
                            }),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _heroTrustBadge(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AlchemyColors.goldLight),
        const SizedBox(width: 5),
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 11.5,
            color: AlchemyColors.textOnDarkMuted,
          ),
        ),
      ],
    );
  }

  Widget _slideArrow(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          border: Border.all(color: AlchemyColors.darkBorder),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 16, color: AlchemyColors.textOnDarkMuted),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 860;
    final categories = widget.state.categories;

    return Container(
      width: double.infinity,
      color: AlchemyColors.creamBg,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () => widget.state.navigateTo(AppPage.collections),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All Categories',
                          style: AlchemyTheme.sans(
                            size: 12,
                            weight: FontWeight.w600,
                            color: AlchemyColors.ink,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward,
                          size: 14,
                          color: AlchemyColors.goldDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _sectionIntro(
                          eyebrow: 'CURATED FOR YOU',
                          title: 'Find Your\nPerfect Pair',
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 14,
                          runSpacing: 14,
                          children: categories
                              .map(
                                (c) => SizedBox(
                                  width: (width - 62) / 2,
                                  child: _CategoryCard(
                                    category: c,
                                    onTap: () => widget.state.openCollections(
                                      category: c.name,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 225,
                          child: _sectionIntro(
                            eyebrow: 'CURATED FOR YOU',
                            title: 'Find Your\nPerfect Pair',
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Row(
                            children: categories.map((c) {
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 14),
                                  child: _CategoryCard(
                                    category: c,
                                    onTap: () => widget.state.openCollections(
                                      category: c.name,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBestSellersSection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 920;
    final bestSellers = widget.state.bestSellers.take(4).toList();

    return Container(
      width: double.infinity,
      color: AlchemyColors.warmCream,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bestSellersIntro(),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: bestSellers
                          .map(
                            (p) => SizedBox(
                              width: width < 600 ? width - 48 : (width - 62) / 2,
                              child: CollectionProductCard(
                                product: p,
                                state: widget.state,
                                showFullAddButton: false,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 225, child: _bestSellersIntro()),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Row(
                        children: bestSellers.map((p) {
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: CollectionProductCard(
                                product: p,
                                state: widget.state,
                                showFullAddButton: false,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _bestSellersIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionIntro(
          eyebrow: 'MOST LOVED',
          title: 'Best Sellers',
          subtitle: 'Handpicked frames loved by our customers.',
        ),
        const SizedBox(height: 14),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => widget.state.navigateTo(AppPage.collections),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    'View All Products',
                    overflow: TextOverflow.ellipsis,
                    style: AlchemyTheme.sans(
                      size: 12.5,
                      weight: FontWeight.w700,
                      color: AlchemyColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                const Icon(
                  Icons.arrow_forward,
                  size: 14,
                  color: AlchemyColors.goldDark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _sectionIntro({
    required String eyebrow,
    required String title,
    String? subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: AlchemyTheme.sans(
            size: 10.5,
            weight: FontWeight.w700,
            color: AlchemyColors.goldDark,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: AlchemyTheme.serif(
            size: 32,
            weight: FontWeight.w700,
            color: AlchemyColors.ink,
            height: 1.08,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: AlchemyTheme.sans(
              size: 12.5,
              color: AlchemyColors.inkSecondary,
              height: 1.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWhyAlchemySection(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 860;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AlchemyColors.darkSurface,
        border: Border(
          top: BorderSide(color: AlchemyColors.darkBorder),
          bottom: BorderSide(color: AlchemyColors.darkBorder),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _whyAlchemyVisual(),
                    const SizedBox(height: 24),
                    _whyAlchemyCopy(),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(flex: 5, child: _whyAlchemyVisual()),
                    const SizedBox(width: 38),
                    Expanded(flex: 6, child: _whyAlchemyCopy()),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _whyAlchemyVisual() {
    return SizedBox(
      height: 225,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: const AlchemyImage(
              url:
                  'https://images.unsplash.com/photo-1556740738-b6a63e27c4df?auto=format&fit=crop&w=900&q=80',
              width: double.infinity,
              height: 225,
              darkFallback: true,
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [
                    AlchemyColors.midnight.withValues(alpha: 0.72),
                    Colors.transparent,
                    AlchemyColors.midnight.withValues(alpha: 0.55),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                ),
              ),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AlchemyColors.midnight.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AlchemyColors.gold.withValues(alpha: 0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Since 2018',
                    style: AlchemyTheme.serif(
                      size: 15,
                      weight: FontWeight.w700,
                      color: AlchemyColors.goldLight,
                    ),
                  ),
                  Text(
                    'Trusted by 10,000+\nHappy Customers',
                    style: AlchemyTheme.sans(
                      size: 11,
                      color: AlchemyColors.textOnDark,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AlchemyColors.midnight.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.access_time,
                    size: 12,
                    color: AlchemyColors.goldLight,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Open All Days | 10 AM – 9 PM',
                    style: AlchemyTheme.sans(
                      size: 10.5,
                      color: AlchemyColors.textOnDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _whyAlchemyCopy() {
    const features = [
      (
        Icons.verified_user_outlined,
        'Genuine Brands',
        '100% authentic eyewear from the world\'s most loved luxury brands.'
      ),
      (
        Icons.diamond_outlined,
        'Premium Quality',
        'Handpicked collections with superior craftsmanship and comfort.'
      ),
      (
        Icons.visibility_outlined,
        'Free Eye Test',
        'Comprehensive computerized eye examination by certified optometrists.'
      ),
      (
        Icons.support_agent_outlined,
        'After-Sales Support',
        'Dedicated service for repairs, adjustments and expert assistance.'
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THE ALCHEMY DIFFERENCE',
          style: AlchemyTheme.sans(
            size: 10.5,
            weight: FontWeight.w700,
            color: AlchemyColors.goldLight,
            letterSpacing: 1.6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Why Alchemy?',
          style: AlchemyTheme.serif(
            size: 32,
            weight: FontWeight.w600,
            color: AlchemyColors.textOnDark,
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 20,
          runSpacing: 14,
          children: features.map((f) {
            return SizedBox(
              width: 260,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AlchemyColors.darkCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AlchemyColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(f.$1, size: 16, color: AlchemyColors.goldLight),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.$2,
                          style: AlchemyTheme.sans(
                            size: 12.5,
                            weight: FontWeight.w600,
                            color: AlchemyColors.textOnDark,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          f.$3,
                          style: AlchemyTheme.sans(
                            size: 11,
                            color: AlchemyColors.textOnDarkMuted,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        DarkPillButton(
          label: 'Know More About Us',
          trailingIcon: Icons.arrow_forward,
          outlinedOnDark: true,
          onTap: () => widget.state.navigateTo(AppPage.about),
        ),
      ],
    );
  }
}

class _FloatingProductSpotlight extends StatelessWidget {
  const _FloatingProductSpotlight({
    required this.product,
    required this.onTap,
  });

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AlchemyColors.midnight.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AlchemyColors.gold.withValues(alpha: 0.45),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 20,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 62,
                height: 44,
                decoration: BoxDecoration(
                  color: AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: AlchemyImage(
                  url: product.imageUrl,
                  borderRadius: BorderRadius.circular(7),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${product.brandName} ${product.name}',
                    style: AlchemyTheme.sans(
                      size: 12,
                      weight: FontWeight.w600,
                      color: AlchemyColors.textOnDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'From ${AlchemyTheme.formatInr(product.price)}',
                    style: AlchemyTheme.sans(
                      size: 11.5,
                      weight: FontWeight.w700,
                      color: AlchemyColors.goldLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.arrow_forward,
                size: 15,
                color: AlchemyColors.goldLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.category, required this.onTap});

  final EyewearCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: AlchemyColors.cardWhite,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AlchemyColors.borderLight),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 104,
                width: double.infinity,
                child: AlchemyImage(url: category.imageUrl),
              ),
              Padding(
                padding: const EdgeInsets.all(11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: AlchemyTheme.sans(
                        size: 13,
                        weight: FontWeight.w700,
                        color: AlchemyColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${category.subtitle} →',
                      style: AlchemyTheme.sans(
                        size: 11,
                        color: AlchemyColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
