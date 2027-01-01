import 'package:material_ui/material_ui.dart';

import '../config/supabase_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';

/// Unified Header + Scrollable Content + Unified Footer used across ALL pages.
class AlchemyShell extends StatelessWidget {
  const AlchemyShell({
    super.key,
    required this.state,
    required this.child,
  });

  final AlchemyAppState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 940;

    return Scaffold(
      backgroundColor: AlchemyColors.creamBg,
      endDrawer: isMobile ? _MobileNavDrawer(state: state) : null,
      body: Column(
        children: [
          _TopUtilityBar(state: state, isCompact: screenWidth < 820),
          _MainNavBar(state: state, isMobile: isMobile),
          Expanded(
            child: SingleChildScrollView(
              controller: state.scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  child,
                  _SharedFooter(state: state),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AlchemyBrandLogo extends StatelessWidget {
  const AlchemyBrandLogo({
    super.key,
    this.titleSize = 21,
    this.subtitleSize = 9.5,
    this.onTap,
  });

  final double titleSize;
  final double subtitleSize;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              SupabaseConfig.brandTitle,
              style: AlchemyTheme.serif(
                size: titleSize,
                weight: FontWeight.w700,
                color: AlchemyColors.textOnDark,
                letterSpacing: 2.6,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              SupabaseConfig.brandSubtitle,
              style: AlchemyTheme.sans(
                size: subtitleSize,
                weight: FontWeight.w500,
                color: AlchemyColors.goldLight,
                letterSpacing: 1.4,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopUtilityBar extends StatelessWidget {
  const _TopUtilityBar({required this.state, required this.isCompact});

  final AlchemyAppState state;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AlchemyColors.topBarDark,
        border: Border(
          bottom: BorderSide(color: AlchemyColors.darkBorder, width: 0.7),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: isCompact
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _utilityItem(Icons.phone_outlined, SupabaseConfig.phone),
                    InkWell(
                      onTap: () => state.navigateTo(AppPage.contact),
                      child: _utilityItem(
                        Icons.location_on_outlined,
                        'Visit Our Store',
                      ),
                    ),
                  ],
                )
              : Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 16,
                  runSpacing: 6,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _utilityItem(
                          Icons.workspace_premium_outlined,
                          'Premium Eyewear',
                        ),
                        _divider(),
                        _utilityItem(
                          Icons.verified_user_outlined,
                          'Genuine Brands',
                        ),
                        _divider(),
                        _utilityItem(
                          Icons.visibility_outlined,
                          'Expert Eye Care',
                        ),
                      ],
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _utilityItem(
                          Icons.phone_outlined,
                          SupabaseConfig.phone,
                        ),
                        _divider(),
                        _utilityItem(
                          Icons.mail_outline,
                          SupabaseConfig.email,
                        ),
                        _divider(),
                        MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => state.navigateTo(AppPage.contact),
                            child: _utilityItem(
                              Icons.location_on_outlined,
                              'Visit Our Store',
                              highlight: true,
                            ),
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

  Widget _utilityItem(IconData icon, String label, {bool highlight = false}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AlchemyColors.goldLight),
        const SizedBox(width: 5),
        Text(
          label,
          style: AlchemyTheme.sans(
            size: 11,
            weight: highlight ? FontWeight.w500 : FontWeight.w400,
            color: highlight
                ? AlchemyColors.textOnDark
                : AlchemyColors.textOnDarkMuted,
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 1,
      height: 11,
      color: AlchemyColors.darkBorder,
    );
  }
}

class _MainNavBar extends StatelessWidget {
  const _MainNavBar({required this.state, required this.isMobile});

  final AlchemyAppState state;
  final bool isMobile;

  static const _navItems = <(String label, AppPage page)>[
    ('Home', AppPage.home),
    ('Collections', AppPage.collections),
    ('Sunglasses', AppPage.sunglasses),
    ('Eyeglasses', AppPage.eyeglasses),
    ('Brands', AppPage.brands),
    ('About', AppPage.about),
    ('Contact', AppPage.contact),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AlchemyColors.midnight,
        border: Border(
          bottom: BorderSide(color: AlchemyColors.darkBorder, width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: Row(
            children: [
              AlchemyBrandLogo(
                onTap: () => state.navigateTo(AppPage.home),
              ),
              if (!isMobile)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: _navItems.map((item) {
                          final isActive = _isPageActive(item.$2);
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 11),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => state.navigateTo(item.$2),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.$1,
                                      style: AlchemyTheme.sans(
                                        size: 13,
                                        weight: isActive
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isActive
                                            ? AlchemyColors.goldLight
                                            : AlchemyColors.textOnDark,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      height: 1.5,
                                      width: isActive ? 28 : 0,
                                      color: AlchemyColors.goldLight,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                )
              else
                const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NavIconBtn(
                    icon: Icons.search,
                    tooltip: 'Search eyewear',
                    onTap: () => _showSearchDialog(context, state),
                  ),
                  const SizedBox(width: 4),
                  _NavIconBtn(
                    icon: Icons.favorite_border,
                    tooltip: 'Wishlist',
                    badgeCount: state.wishlistIds.length,
                    onTap: () => _showWishlistDialog(context, state),
                  ),
                  const SizedBox(width: 4),
                  _NavIconBtn(
                    icon: Icons.shopping_bag_outlined,
                    tooltip: 'Shopping Cart',
                    badgeCount: state.totalCartCount,
                    isActive: state.currentPage == AppPage.cart,
                    onTap: () => state.navigateTo(AppPage.cart),
                  ),
                  const SizedBox(width: 12),
                  _GoldNavButton(
                    label: 'Book Eye Test',
                    onTap: () => state.navigateTo(AppPage.contact),
                  ),
                  if (isMobile) ...[
                    const SizedBox(width: 8),
                    Builder(
                      builder: (ctx) => IconButton(
                        icon: const Icon(
                          Icons.menu,
                          color: AlchemyColors.textOnDark,
                        ),
                        onPressed: () => Scaffold.of(ctx).openEndDrawer(),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isPageActive(AppPage page) {
    if (state.currentPage == page) return true;
    if (state.currentPage == AppPage.productDetail &&
        page == AppPage.sunglasses) {
      return state.selectedProduct.category == 'Sunglasses';
    }
    if (state.currentPage == AppPage.productDetail &&
        page == AppPage.eyeglasses) {
      return state.selectedProduct.category == 'Eyeglasses';
    }
    return false;
  }

  void _showSearchDialog(BuildContext context, AlchemyAppState state) {
    final controller = TextEditingController(text: state.globalSearchQuery);
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AlchemyColors.creamBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            'Search Alchemy Collections',
            style: AlchemyTheme.serif(size: 24, weight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search Ray-Ban, Tom Ford, Aviator, Gucci...',
                    prefixIcon: Icon(Icons.search, color: AlchemyColors.gold),
                  ),
                  onSubmitted: (val) {
                    Navigator.of(ctx).pop();
                    state.openCollections(search: val.trim());
                  },
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    'Ray-Ban',
                    'Tom Ford',
                    'Aviator',
                    'Gucci',
                    'Contact Lenses',
                  ].map((tag) {
                    return ActionChip(
                      label: Text(tag, style: AlchemyTheme.sans(size: 12)),
                      backgroundColor: AlchemyColors.cardWhite,
                      side: const BorderSide(color: AlchemyColors.borderLight),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        state.openCollections(search: tag);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(
                'Cancel',
                style: AlchemyTheme.sans(color: AlchemyColors.inkSecondary),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AlchemyColors.midnight,
                foregroundColor: AlchemyColors.textOnDark,
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                state.openCollections(search: controller.text.trim());
              },
              child: const Text('Search'),
            ),
          ],
        );
      },
    );
  }

  void _showWishlistDialog(BuildContext context, AlchemyAppState state) {
    final saved = state.products
        .where((p) => state.wishlistIds.contains(p.id))
        .toList();
    showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AlchemyColors.creamBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: Text(
            'Your Wishlist (${saved.length})',
            style: AlchemyTheme.serif(size: 24, weight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: saved.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No frames saved yet. Tap the heart icon on any eyewear piece to save it here.',
                      style: AlchemyTheme.sans(
                        size: 13,
                        color: AlchemyColors.inkSecondary,
                      ),
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: saved.map((product) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          '${product.brandName} ${product.name}',
                          style: AlchemyTheme.sans(
                            size: 13,
                            weight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          AlchemyTheme.formatInr(product.price),
                          style: AlchemyTheme.sans(
                            size: 12,
                            weight: FontWeight.w700,
                            color: AlchemyColors.goldDark,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                state.openProduct(product);
                              },
                              child: const Text('View'),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                size: 18,
                                color: AlchemyColors.inkMuted,
                              ),
                              onPressed: () {
                                state.toggleWishlist(product.id);
                                Navigator.of(ctx).pop();
                              },
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}

class _NavIconBtn extends StatelessWidget {
  const _NavIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
    this.isActive = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                size: 19,
                color: isActive
                    ? AlchemyColors.goldLight
                    : AlchemyColors.textOnDark,
              ),
              if (badgeCount > 0)
                Positioned(
                  top: -6,
                  right: -7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.5,
                      vertical: 1,
                    ),
                    decoration: const BoxDecoration(
                      color: AlchemyColors.gold,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$badgeCount',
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
      ),
    );
  }
}

class _GoldNavButton extends StatelessWidget {
  const _GoldNavButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            gradient: AlchemyColors.goldButtonGradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AlchemyColors.gold.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Text(
            label,
            style: AlchemyTheme.sans(
              size: 12,
              weight: FontWeight.w700,
              color: AlchemyColors.midnight,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileNavDrawer extends StatelessWidget {
  const _MobileNavDrawer({required this.state});
  final AlchemyAppState state;

  @override
  Widget build(BuildContext context) {
    final items = <(String, AppPage, IconData)>[
      ('Home', AppPage.home, Icons.home_outlined),
      ('Collections', AppPage.collections, Icons.grid_view_outlined),
      ('Sunglasses', AppPage.sunglasses, Icons.wb_sunny_outlined),
      ('Eyeglasses', AppPage.eyeglasses, Icons.visibility_outlined),
      ('Brands', AppPage.brands, Icons.workspace_premium_outlined),
      ('About Us', AppPage.about, Icons.info_outline),
      ('Contact & Eye Test', AppPage.contact, Icons.calendar_today_outlined),
      ('Cart & Checkout', AppPage.cart, Icons.shopping_bag_outlined),
    ];

    return Drawer(
      backgroundColor: AlchemyColors.midnight,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: AlchemyBrandLogo(
                onTap: () {
                  Navigator.of(context).pop();
                  state.navigateTo(AppPage.home);
                },
              ),
            ),
            const Divider(color: AlchemyColors.darkBorder),
            ...items.map((item) {
              final active = state.currentPage == item.$2;
              return ListTile(
                leading: Icon(
                  item.$3,
                  color: active
                      ? AlchemyColors.goldLight
                      : AlchemyColors.textOnDarkMuted,
                  size: 20,
                ),
                title: Text(
                  item.$1,
                  style: AlchemyTheme.sans(
                    size: 14,
                    weight: active ? FontWeight.w600 : FontWeight.w400,
                    color: active
                        ? AlchemyColors.goldLight
                        : AlchemyColors.textOnDark,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  state.navigateTo(item.$2);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SharedFooter extends StatelessWidget {
  const _SharedFooter({required this.state});
  final AlchemyAppState state;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 820;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: AlchemyColors.midnight,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AlchemyTheme.maxContentWidth,
              ),
              child: isCompact
                  ? Wrap(
                      spacing: 32,
                      runSpacing: 28,
                      children: [
                        SizedBox(width: 260, child: _brandColumn()),
                        SizedBox(width: 150, child: _quickLinksColumn()),
                        SizedBox(width: 160, child: _customerCareColumn()),
                        SizedBox(width: 250, child: _contactColumn()),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _brandColumn()),
                        const SizedBox(width: 32),
                        Expanded(flex: 2, child: _quickLinksColumn()),
                        const SizedBox(width: 24),
                        Expanded(flex: 2, child: _customerCareColumn()),
                        const SizedBox(width: 24),
                        Expanded(flex: 3, child: _contactColumn()),
                      ],
                    ),
            ),
          ),
        ),
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            color: AlchemyColors.topBarDark,
            border: Border(
              top: BorderSide(color: AlchemyColors.darkBorder, width: 0.8),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          child: Column(
            children: [
              Text(
                '© 2025 Alchemy Luxury Eyewear. All Rights Reserved.',
                style: AlchemyTheme.sans(
                  size: 11,
                  color: AlchemyColors.textOnDarkMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AlchemyColors.darkSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AlchemyColors.gold.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      size: 12,
                      color: AlchemyColors.goldLight,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Developed by Thirumani IT Solutions',
                      style: AlchemyTheme.sans(
                        size: 11,
                        weight: FontWeight.w500,
                        color: AlchemyColors.goldLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _brandColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AlchemyBrandLogo(
          titleSize: 20,
          onTap: () => state.navigateTo(AppPage.home),
        ),
        const SizedBox(height: 12),
        Text(
          'Your destination for luxury eyewear.\nPremium brands, expert care and timeless style.',
          style: AlchemyTheme.sans(
            size: 12,
            color: AlchemyColors.textOnDarkMuted,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _socialIcon(Icons.camera_alt_outlined),
            const SizedBox(width: 8),
            _socialIcon(Icons.facebook_outlined),
            const SizedBox(width: 8),
            _socialIcon(Icons.alternate_email),
            const SizedBox(width: 8),
            _socialIcon(Icons.play_circle_outline),
          ],
        ),
      ],
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AlchemyColors.gold.withValues(alpha: 0.45),
        ),
      ),
      child: Icon(icon, size: 14, color: AlchemyColors.goldLight),
    );
  }

  Widget _quickLinksColumn() {
    final links = <(String, AppPage)>[
      ('Home', AppPage.home),
      ('Collections', AppPage.collections),
      ('Sunglasses', AppPage.sunglasses),
      ('Eyeglasses', AppPage.eyeglasses),
      ('Brands', AppPage.brands),
      ('About Us', AppPage.about),
      ('Contact', AppPage.contact),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Links',
          style: AlchemyTheme.sans(
            size: 13,
            weight: FontWeight.w600,
            color: AlchemyColors.textOnDark,
          ),
        ),
        const SizedBox(height: 12),
        ...links.map(
          (l) => Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => state.navigateTo(l.$2),
                child: Text(
                  l.$1,
                  style: AlchemyTheme.sans(
                    size: 12,
                    color: AlchemyColors.textOnDarkMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _customerCareColumn() {
    final links = <(String, VoidCallback)>[
      ('Book Eye Test', () => state.navigateTo(AppPage.contact)),
      ('Track Order', () => state.navigateTo(AppPage.cart)),
      ('Shipping & Delivery', () => state.navigateTo(AppPage.cart)),
      ('Returns & Exchange', () => state.navigateTo(AppPage.about)),
      ('FAQs', () => state.navigateTo(AppPage.contact)),
      ('Privacy Policy', () => state.navigateTo(AppPage.about)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customer Care',
          style: AlchemyTheme.sans(
            size: 13,
            weight: FontWeight.w600,
            color: AlchemyColors.textOnDark,
          ),
        ),
        const SizedBox(height: 12),
        ...links.map(
          (l) => Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: l.$2,
                child: Text(
                  l.$1,
                  style: AlchemyTheme.sans(
                    size: 12,
                    color: AlchemyColors.textOnDarkMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _contactColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Contact',
          style: AlchemyTheme.sans(
            size: 13,
            weight: FontWeight.w600,
            color: AlchemyColors.textOnDark,
          ),
        ),
        const SizedBox(height: 12),
        _contactRow(Icons.location_on_outlined, SupabaseConfig.address),
        const SizedBox(height: 8),
        _contactRow(Icons.phone_outlined, SupabaseConfig.phone),
        const SizedBox(height: 8),
        _contactRow(Icons.mail_outline, SupabaseConfig.email),
        const SizedBox(height: 8),
        _contactRow(Icons.access_time, SupabaseConfig.timings),
      ],
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 14, color: AlchemyColors.goldLight),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AlchemyTheme.sans(
              size: 12,
              color: AlchemyColors.textOnDarkMuted,
              height: 1.45,
            ),
          ),
        ),
      ],
    );
  }
}
