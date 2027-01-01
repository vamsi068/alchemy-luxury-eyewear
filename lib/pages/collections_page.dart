import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class CollectionsPage extends StatefulWidget {
  const CollectionsPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  State<CollectionsPage> createState() => _CollectionsPageState();
}

class _CollectionsPageState extends State<CollectionsPage> {
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedGenders = {};
  final Set<String> _selectedBrands = {};
  final Set<String> _selectedShapes = {};
  String? _selectedColor;
  RangeValues _priceRange = const RangeValues(1000, 50000);
  String _sortBy = 'Featured';
  bool _isGridView = true;
  int _currentPageNum = 1;
  static const int _pageSize = 8;

  String? _lastAppliedCategory;
  String? _lastAppliedBrand;

  @override
  void initState() {
    super.initState();
    _syncFromAppState();
  }

  @override
  void didUpdateWidget(covariant CollectionsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncFromAppState();
  }

  void _syncFromAppState() {
    final incomingCat = widget.state.collectionCategoryFilter;
    final incomingBrand = widget.state.collectionBrandFilter;

    if (incomingCat != _lastAppliedCategory ||
        incomingBrand != _lastAppliedBrand) {
      _selectedCategories.clear();
      _selectedBrands.clear();
      if (incomingCat != null && incomingCat.isNotEmpty) {
        _selectedCategories.add(incomingCat);
      }
      if (incomingBrand != null && incomingBrand.isNotEmpty) {
        _selectedBrands.add(incomingBrand.toUpperCase());
      }
      _lastAppliedCategory = incomingCat;
      _lastAppliedBrand = incomingBrand;
      _currentPageNum = 1;
    }
  }

  void _clearAllFilters() {
    setState(() {
      _selectedCategories.clear();
      _selectedGenders.clear();
      _selectedBrands.clear();
      _selectedShapes.clear();
      _selectedColor = null;
      _priceRange = const RangeValues(1000, 50000);
      _currentPageNum = 1;
    });
    widget.state.clearSearch();
  }

  List<ProductModel> _filteredProducts() {
    final q = widget.state.globalSearchQuery.trim().toLowerCase();
    var list = widget.state.products.where((p) {
      if (q.isNotEmpty) {
        final hay =
            '${p.brandName} ${p.name} ${p.category} ${p.frameShape} ${p.frameColor}'
                .toLowerCase();
        if (!hay.contains(q)) return false;
      }
      if (_selectedCategories.isNotEmpty &&
          !_selectedCategories.contains(p.category)) {
        return false;
      }
      if (_selectedGenders.isNotEmpty &&
          !_selectedGenders.contains(p.gender)) {
        return false;
      }
      if (_selectedBrands.isNotEmpty &&
          !_selectedBrands.contains(p.brandName.toUpperCase())) {
        return false;
      }
      if (_selectedShapes.isNotEmpty &&
          !_selectedShapes.contains(p.frameShape)) {
        return false;
      }
      if (_selectedColor != null &&
          p.frameColor.toLowerCase() != _selectedColor!.toLowerCase()) {
        return false;
      }
      if (p.price < _priceRange.start || p.price > _priceRange.end) {
        return false;
      }
      return true;
    }).toList();

    switch (_sortBy) {
      case 'Price: Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
      case 'Price: High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
      case 'Top Rated':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      default:
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 900;
    final filtered = _filteredProducts();
    final totalPages = (filtered.length / _pageSize).ceil().clamp(1, 99);
    if (_currentPageNum > totalPages) _currentPageNum = 1;
    final startIdx = (_currentPageNum - 1) * _pageSize;
    final paged = filtered.skip(startIdx).take(_pageSize).toList();

    return Column(
      children: [
        _buildBanner(context),
        Container(
          width: double.infinity,
          color: AlchemyColors.creamBg,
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
                        _buildToolbar(filtered.length),
                        const SizedBox(height: 16),
                        _buildSidebar(),
                        const SizedBox(height: 20),
                        _buildProductsArea(paged, width, totalPages),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 245, child: _buildSidebar()),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            children: [
                              _buildToolbar(filtered.length),
                              const SizedBox(height: 16),
                              _buildProductsArea(paged, width, totalPages),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        const SharedTrustStrip(),
      ],
    );
  }

  Widget _buildBanner(BuildContext context) {
    final titleCat = _selectedCategories.length == 1
        ? _selectedCategories.first
        : 'Our Collections';

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AlchemyColors.heroDarkGradient),
      child: Stack(
        children: [
          Positioned.fill(
            child: Align(
              alignment: Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.55,
                child: ShaderMask(
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [Colors.transparent, Colors.black],
                    stops: [0.0, 0.45],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: const Opacity(
                    opacity: 0.52,
                    child: AlchemyImage(
                      url:
                          'https://images.unsplash.com/photo-1577803645773-f96470509666?auto=format&fit=crop&w=1200&q=80',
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
                  vertical: 34,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Home  /  Collections${_selectedCategories.length == 1 ? '  /  ${_selectedCategories.first}' : ''}',
                      style: AlchemyTheme.sans(
                        size: 11,
                        color: AlchemyColors.textOnDarkMuted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      titleCat,
                      style: AlchemyTheme.serif(
                        size: 42,
                        weight: FontWeight.w600,
                        color: AlchemyColors.textOnDark,
                        height: 1.0,
                      ),
                    ),
                    Text(
                      'Curated For You',
                      style: AlchemyTheme.serif(
                        size: 40,
                        weight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AlchemyColors.goldLight,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Text(
                        'Discover timeless frames, premium sunglasses and designer eyewear crafted for comfort, clarity and style.',
                        style: AlchemyTheme.sans(
                          size: 13,
                          color: AlchemyColors.textOnDarkMuted,
                          height: 1.5,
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

  Widget _buildSidebar() {
    const categories = ['Sunglasses', 'Eyeglasses', 'Contact Lenses', 'Kids'];
    const genders = ['Men', 'Women', 'Unisex', 'Kids'];
    const brands = ['RAY-BAN', 'TOM FORD', 'GUCCI', 'OAKLEY', 'PRADA', 'PERSOL'];
    const shapes = ['Aviator', 'Wayfarer', 'Round', 'Rectangle', 'Cat Eye'];
    const colors = [
      ('Black', Color(0xFF1A1D24)),
      ('Tortoise', Color(0xFF7B4A28)),
      ('Gold', Color(0xFFC8A252)),
      ('Silver', Color(0xFFB7BCC4)),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AlchemyColors.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.tune, size: 16, color: AlchemyColors.ink),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Filters',
                        overflow: TextOverflow.ellipsis,
                        style: AlchemyTheme.sans(
                          size: 14,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _clearAllFilters,
                child: Text(
                  'Clear All',
                  style: AlchemyTheme.sans(
                    size: 11.5,
                    weight: FontWeight.w600,
                    color: AlchemyColors.goldDark,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22, color: AlchemyColors.borderLight),

          // Category
          _filterHeading('Category'),
          ...categories.map(
            (cat) => _checkboxRow(
              label: cat,
              checked: _selectedCategories.contains(cat),
              onChanged: (v) => setState(() {
                if (v) {
                  _selectedCategories.add(cat);
                } else {
                  _selectedCategories.remove(cat);
                }
                _currentPageNum = 1;
              }),
            ),
          ),
          const Divider(height: 20, color: AlchemyColors.borderLight),

          // Gender
          _filterHeading('Gender'),
          Wrap(
            spacing: 8,
            children: genders
                .map(
                  (g) => SizedBox(
                    width: 96,
                    child: _checkboxRow(
                      label: g,
                      checked: _selectedGenders.contains(g),
                      onChanged: (v) => setState(() {
                        if (v) {
                          _selectedGenders.add(g);
                        } else {
                          _selectedGenders.remove(g);
                        }
                        _currentPageNum = 1;
                      }),
                    ),
                  ),
                )
                .toList(),
          ),
          const Divider(height: 20, color: AlchemyColors.borderLight),

          // Price Slider
          _filterHeading('Price'),
          RangeSlider(
            values: _priceRange,
            min: 1000,
            max: 50000,
            divisions: 49,
            activeColor: AlchemyColors.gold,
            inactiveColor: AlchemyColors.borderLight,
            onChanged: (vals) => setState(() {
              _priceRange = vals;
              _currentPageNum = 1;
            }),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AlchemyTheme.formatInr(_priceRange.start),
                style: AlchemyTheme.sans(
                  size: 11,
                  weight: FontWeight.w600,
                ),
              ),
              Text(
                AlchemyTheme.formatInr(_priceRange.end),
                style: AlchemyTheme.sans(
                  size: 11,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _pricePresetChip('Under ₹10k', 1000, 10000),
              _pricePresetChip('₹10k – ₹20k', 10000, 20000),
              _pricePresetChip('₹20k – ₹30k', 20000, 30000),
            ],
          ),
          const Divider(height: 20, color: AlchemyColors.borderLight),

          // Brand
          _filterHeading('Brand'),
          ...brands.map(
            (b) => _checkboxRow(
              label: b,
              checked: _selectedBrands.contains(b),
              onChanged: (v) => setState(() {
                if (v) {
                  _selectedBrands.add(b);
                } else {
                  _selectedBrands.remove(b);
                }
                _currentPageNum = 1;
              }),
            ),
          ),
          const Divider(height: 20, color: AlchemyColors.borderLight),

          // Frame Shape
          _filterHeading('Frame Shape'),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: shapes.map((s) {
              final active = _selectedShapes.contains(s);
              return FilterChip(
                label: Text(
                  s,
                  style: AlchemyTheme.sans(
                    size: 11,
                    color: active ? AlchemyColors.textOnDark : AlchemyColors.ink,
                  ),
                ),
                selected: active,
                selectedColor: AlchemyColors.midnight,
                backgroundColor: AlchemyColors.creamBg,
                checkmarkColor: AlchemyColors.goldLight,
                side: const BorderSide(color: AlchemyColors.borderLight),
                padding: EdgeInsets.zero,
                onSelected: (v) => setState(() {
                  if (v) {
                    _selectedShapes.add(s);
                  } else {
                    _selectedShapes.remove(s);
                  }
                  _currentPageNum = 1;
                }),
              );
            }).toList(),
          ),
          const Divider(height: 20, color: AlchemyColors.borderLight),

          // Frame Color
          _filterHeading('Frame Color'),
          const SizedBox(height: 6),
          Row(
            children: colors.map((c) {
              final active = _selectedColor == c.$1;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Tooltip(
                  message: c.$1,
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _selectedColor = active ? null : c.$1;
                      _currentPageNum = 1;
                    }),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active
                              ? AlchemyColors.gold
                              : AlchemyColors.borderLight,
                          width: active ? 2 : 1,
                        ),
                      ),
                      child: CircleAvatar(radius: 10, backgroundColor: c.$2),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),

          // Free Eye Test sidebar promo card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: AlchemyColors.heroDarkGradient,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AlchemyColors.gold.withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Free Eye Test',
                  style: AlchemyTheme.serif(
                    size: 20,
                    weight: FontWeight.w700,
                    color: AlchemyColors.goldLight,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Comprehensive computerized eye examination by certified optometrists.',
                  style: AlchemyTheme.sans(
                    size: 11,
                    color: AlchemyColors.textOnDarkMuted,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                GoldPillButton(
                  label: 'Book Now',
                  trailingIcon: Icons.arrow_forward,
                  verticalPadding: 8,
                  horizontalPadding: 14,
                  onTap: () => widget.state.navigateTo(AppPage.contact),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pricePresetChip(String label, double min, double max) {
    final active = _priceRange.start == min && _priceRange.end == max;
    return GestureDetector(
      onTap: () => setState(() {
        _priceRange = RangeValues(min, max);
        _currentPageNum = 1;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AlchemyColors.goldSoftTint : AlchemyColors.creamBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AlchemyColors.gold : AlchemyColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: AlchemyTheme.sans(
            size: 10.5,
            weight: FontWeight.w600,
            color: active ? AlchemyColors.goldDark : AlchemyColors.inkSecondary,
          ),
        ),
      ),
    );
  }

  Widget _filterHeading(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: AlchemyTheme.sans(
          size: 12.5,
          weight: FontWeight.w700,
          color: AlchemyColors.ink,
        ),
      ),
    );
  }

  Widget _checkboxRow({
    required String label,
    required bool checked,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!checked),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3.5),
        child: Row(
          children: [
            Container(
              width: 15,
              height: 15,
              decoration: BoxDecoration(
                color: checked ? AlchemyColors.gold : Colors.transparent,
                borderRadius: BorderRadius.circular(3.5),
                border: Border.all(
                  color:
                      checked ? AlchemyColors.gold : AlchemyColors.inkMuted,
                ),
              ),
              child: checked
                  ? const Icon(
                      Icons.check,
                      size: 11,
                      color: AlchemyColors.midnight,
                    )
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AlchemyTheme.sans(
                  size: 12,
                  color: checked ? AlchemyColors.ink : AlchemyColors.inkSecondary,
                  weight: checked ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(int totalMatched) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 10,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Showing $totalMatched of ${widget.state.products.length} Products',
              style: AlchemyTheme.sans(
                size: 13,
                weight: FontWeight.w500,
                color: AlchemyColors.inkSecondary,
              ),
            ),
            if (widget.state.globalSearchQuery.isNotEmpty) ...[
              const SizedBox(width: 10),
              Chip(
                label: Text(
                  'Search: "${widget.state.globalSearchQuery}"',
                  style: AlchemyTheme.sans(size: 11.5),
                ),
                onDeleted: widget.state.clearSearch,
                backgroundColor: AlchemyColors.goldSoftTint,
              ),
            ],
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
              decoration: BoxDecoration(
                color: AlchemyColors.cardWhite,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AlchemyColors.borderLight),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _sortBy,
                  isDense: true,
                  style: AlchemyTheme.sans(size: 12.5, color: AlchemyColors.ink),
                  items: const [
                    'Featured',
                    'Price: Low to High',
                    'Price: High to Low',
                    'Top Rated',
                  ]
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text('Sort by: $s'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _sortBy = v);
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            _viewToggleIcon(Icons.grid_view, _isGridView, () {
              setState(() => _isGridView = true);
            }),
            const SizedBox(width: 4),
            _viewToggleIcon(Icons.view_list, !_isGridView, () {
              setState(() => _isGridView = false);
            }),
          ],
        ),
      ],
    );
  }

  Widget _viewToggleIcon(IconData icon, bool active, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: active ? AlchemyColors.goldSoftTint : AlchemyColors.cardWhite,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AlchemyColors.gold : AlchemyColors.borderLight,
          ),
        ),
        child: Icon(
          icon,
          size: 16,
          color: active ? AlchemyColors.goldDark : AlchemyColors.inkSecondary,
        ),
      ),
    );
  }

  Widget _buildProductsArea(
    List<ProductModel> products,
    double screenWidth,
    int totalPages,
  ) {
    if (products.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
        decoration: BoxDecoration(
          color: AlchemyColors.cardWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AlchemyColors.borderLight),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.search_off_outlined,
              size: 42,
              color: AlchemyColors.inkMuted,
            ),
            const SizedBox(height: 12),
            Text(
              'No frames match your selected filters',
              style: AlchemyTheme.serif(size: 24, weight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            GoldPillButton(
              label: 'Reset Filters',
              onTap: _clearAllFilters,
            ),
          ],
        ),
      );
    }

    int crossAxisCount = 4;
    if (screenWidth < 620) {
      crossAxisCount = 1;
    } else if (screenWidth < 900) {
      crossAxisCount = 2;
    } else if (screenWidth < 1140) {
      crossAxisCount = 3;
    }

    return Column(
      children: [
        if (_isGridView)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              mainAxisExtent: 336,
            ),
            itemBuilder: (_, idx) => CollectionProductCard(
              product: products[idx],
              state: widget.state,
            ),
          )
        else
          Column(
            children: products.map((p) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AlchemyColors.borderLight),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => widget.state.openProduct(p),
                      child: AlchemyImage(
                        url: p.imageUrl,
                        width: 110,
                        height: 84,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.brandName,
                            style: AlchemyTheme.sans(
                              size: 11,
                              weight: FontWeight.w700,
                              color: AlchemyColors.inkMuted,
                            ),
                          ),
                          Text(
                            p.name,
                            style: AlchemyTheme.sans(
                              size: 15,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            p.subtitle,
                            style: AlchemyTheme.sans(
                              size: 12,
                              color: AlchemyColors.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          AlchemyTheme.formatInr(p.price),
                          style: AlchemyTheme.sans(
                            size: 16,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DarkPillButton(
                          label: 'Add to Cart',
                          verticalPadding: 8,
                          onTap: () => widget.state.addToCart(p),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 24),
        // Pagination bar
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _pageButton(
              child: const Icon(Icons.chevron_left, size: 16),
              onTap: _currentPageNum > 1
                  ? () => setState(() => _currentPageNum--)
                  : null,
            ),
            ...List.generate(totalPages, (idx) {
              final page = idx + 1;
              final active = page == _currentPageNum;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _pageButton(
                  active: active,
                  child: Text(
                    '$page',
                    style: AlchemyTheme.sans(
                      size: 12,
                      weight: FontWeight.w700,
                      color: active ? AlchemyColors.midnight : AlchemyColors.ink,
                    ),
                  ),
                  onTap: () => setState(() => _currentPageNum = page),
                ),
              );
            }),
            _pageButton(
              child: const Icon(Icons.chevron_right, size: 16),
              onTap: _currentPageNum < totalPages
                  ? () => setState(() => _currentPageNum++)
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _pageButton({
    required Widget child,
    bool active = false,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AlchemyColors.gold : AlchemyColors.cardWhite,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: active ? AlchemyColors.gold : AlchemyColors.borderLight,
          ),
        ),
        child: child,
      ),
    );
  }
}
