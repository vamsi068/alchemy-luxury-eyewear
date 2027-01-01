import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class BrandsPage extends StatefulWidget {
  const BrandsPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<BrandsPage> createState() => _BrandsPageState();
}

class _BrandsPageState extends State<BrandsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedTab = 'All Brands';
  String _selectedCategory = 'All Categories';

  static const _tabs = [
    'All Brands',
    'Sunglasses',
    'Eyeglasses',
    'Premium',
    'Trending',
    'New Arrivals',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BrandModel> _filteredBrands() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.state.brands.where((b) {
      if (query.isNotEmpty &&
          !b.name.toLowerCase().contains(query) &&
          !b.tagline.toLowerCase().contains(query)) {
        return false;
      }
      if (_selectedTab != 'All Brands' &&
          !b.categoryTags.contains(_selectedTab)) {
        return false;
      }
      if (_selectedCategory != 'All Categories' &&
          !b.categoryTags.contains(_selectedCategory)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final filtered = _filteredBrands();
    int crossAxisCount = 4;
    if (width < 600) {
      crossAxisCount = 1;
    } else if (width < 920) {
      crossAxisCount = 2;
    } else if (width < 1140) {
      crossAxisCount = 3;
    }

    return Column(
      children: [
        _buildHero(context),
        Container(
          width: double.infinity,
          color: AlchemyColors.creamBg,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.end,
                    runSpacing: 16,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '— SHOP BY BRAND',
                            style: AlchemyTheme.sans(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: AlchemyColors.goldDark,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Luxury Brands, One Destination',
                            style: AlchemyTheme.serif(
                              size: 34,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'From timeless icons to modern essentials — discover authentic eyewear from the world\'s most loved brands.',
                            style: AlchemyTheme.sans(
                              size: 12.5,
                              color: AlchemyColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 220,
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                hintText: 'Search brands...',
                                isDense: true,
                                prefixIcon: Icon(Icons.search, size: 17),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: AlchemyColors.cardWhite,
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: AlchemyColors.borderLight),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: _selectedCategory,
                                style: AlchemyTheme.sans(
                                  size: 12.5,
                                  color: AlchemyColors.ink,
                                ),
                                items: const [
                                  'All Categories',
                                  'Sunglasses',
                                  'Eyeglasses',
                                  'Premium',
                                ]
                                    .map(
                                      (e) => DropdownMenuItem(
                                        value: e,
                                        child: Text(e),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) {
                                  if (v != null) {
                                    setState(() => _selectedCategory = v);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tabs.map((tab) {
                      final active = tab == _selectedTab;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTab = tab),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AlchemyColors.midnight
                                : AlchemyColors.cardWhite,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: active
                                  ? AlchemyColors.midnight
                                  : AlchemyColors.borderLight,
                            ),
                          ),
                          child: Text(
                            tab,
                            style: AlchemyTheme.sans(
                              size: 12,
                              weight: FontWeight.w600,
                              color: active
                                  ? AlchemyColors.textOnDark
                                  : AlchemyColors.inkSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filtered.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      mainAxisExtent: 228,
                    ),
                    itemBuilder: (_, idx) => _BrandShowcaseCard(
                      brand: filtered[idx],
                      onTap: () => widget.state.openCollections(
                        brand: filtered[idx].name,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _buildEnquiryBanner(context),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 820;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AlchemyColors.heroDarkGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.56,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.black],
                    stops: [0.0, 0.4],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: const Opacity(
                    opacity: 0.58,
                    child: AlchemyImage(
                      url:
                          'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=1200&q=80',
                      darkFallback: true,
                    ),
                  ),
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 42,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '— CURATED BRANDS',
                            style: AlchemyTheme.sans(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: AlchemyColors.goldLight,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Shop By ',
                                  style: AlchemyTheme.serif(
                                    size: isCompact ? 38 : 48,
                                    weight: FontWeight.w600,
                                    color: AlchemyColors.textOnDark,
                                  ),
                                ),
                                TextSpan(
                                  text: 'Brand',
                                  style: AlchemyTheme.serif(
                                    size: isCompact ? 38 : 48,
                                    weight: FontWeight.w600,
                                    fontStyle: FontStyle.italic,
                                    color: AlchemyColors.goldLight,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Text(
                              'Explore world-renowned labels and genuine collections, handpicked for style, comfort and clarity.',
                              style: AlchemyTheme.sans(
                                size: 13,
                                color: AlchemyColors.textOnDarkMuted,
                                height: 1.55,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              GoldPillButton(
                                label: 'Explore Collections',
                                trailingIcon: Icons.arrow_forward,
                                onTap: () => widget.state
                                    .navigateTo(AppPage.collections),
                              ),
                              DarkPillButton(
                                label: '100% Genuine Brands',
                                leadingIcon: Icons.verified_user_outlined,
                                outlinedOnDark: true,
                                onTap: () =>
                                    widget.state.navigateTo(AppPage.about),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (!isCompact)
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.bottomRight,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AlchemyColors.midnight
                                  .withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    AlchemyColors.gold.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '20+\nGlobal Brands',
                                  style: AlchemyTheme.serif(
                                    size: 22,
                                    weight: FontWeight.w700,
                                    color: AlchemyColors.goldLight,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'One destination for every style →',
                                  style: AlchemyTheme.sans(
                                    size: 11,
                                    color: AlchemyColors.textOnDarkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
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

  Widget _buildEnquiryBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AlchemyColors.darkSurface,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 18,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: "Can't find your ",
                          style: AlchemyTheme.serif(
                            size: 26,
                            weight: FontWeight.w600,
                            color: AlchemyColors.textOnDark,
                          ),
                        ),
                        TextSpan(
                          text: 'favourite brand?',
                          style: AlchemyTheme.serif(
                            size: 26,
                            weight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            color: AlchemyColors.goldLight,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'We source genuine eyewear from 20+ international labels on request.',
                    style: AlchemyTheme.sans(
                      size: 12,
                      color: AlchemyColors.textOnDarkMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GoldPillButton(
                    label: 'Enquire Now',
                    trailingIcon: Icons.arrow_forward,
                    verticalPadding: 9,
                    onTap: () => widget.state.navigateTo(AppPage.contact),
                  ),
                ],
              ),
              Wrap(
                spacing: 24,
                runSpacing: 12,
                children: [
                  _darkMiniBadge(
                    Icons.verified_outlined,
                    '100% Genuine',
                    'Sourced directly from brands',
                  ),
                  _darkMiniBadge(
                    Icons.local_shipping_outlined,
                    'Fast & Safe Delivery',
                    'Secure pan-India shipping',
                  ),
                  _darkMiniBadge(
                    Icons.autorenew,
                    'Easy Exchange',
                    'Hassle-free support',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _darkMiniBadge(IconData icon, String title, String sub) {
    return Column(
      children: [
        Icon(icon, size: 22, color: AlchemyColors.goldLight),
        const SizedBox(height: 4),
        Text(
          title,
          style: AlchemyTheme.sans(
            size: 12,
            weight: FontWeight.w600,
            color: AlchemyColors.textOnDark,
          ),
        ),
        Text(
          sub,
          style: AlchemyTheme.sans(
            size: 10.5,
            color: AlchemyColors.textOnDarkMuted,
          ),
        ),
      ],
    );
  }
}

class _BrandShowcaseCard extends StatelessWidget {
  const _BrandShowcaseCard({required this.brand, required this.onTap});

  final BrandModel brand;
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
                offset: const Offset(0, 4),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 112,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AlchemyImage(url: brand.imageUrl),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AlchemyColors.midnight.withValues(alpha: 0.72),
                            Colors.transparent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          brand.name,
                          style: AlchemyTheme.serif(
                            size: 24,
                            weight: FontWeight.w700,
                            color: AlchemyColors.textOnDark,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ),
                    if (brand.badge != null && brand.badge!.isNotEmpty)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AlchemyColors.goldLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            brand.badge!,
                            style: AlchemyTheme.sans(
                              size: 9.5,
                              weight: FontWeight.w700,
                              color: AlchemyColors.midnight,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        brand.tagline,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AlchemyTheme.sans(
                          size: 11.5,
                          color: AlchemyColors.inkSecondary,
                          height: 1.4,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${brand.stylesCount} →',
                            style: AlchemyTheme.sans(
                              size: 12,
                              weight: FontWeight.w700,
                              color: AlchemyColors.ink,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: AlchemyColors.midnight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward,
                              size: 13,
                              color: AlchemyColors.goldLight,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
