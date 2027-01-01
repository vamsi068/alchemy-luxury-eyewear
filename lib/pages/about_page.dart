import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/alchemy_theme.dart';
import '../widgets/alchemy_image.dart';
import '../widgets/product_card.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.state});
  final AlchemyAppState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHero(context),
        _buildOurStory(context),
        _buildWhatDefinesAlchemy(context),
        _buildStoreAndReviews(context),
        _buildClosingBanner(context),
      ],
    );
  }

  Widget _buildHero(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 860;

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
                    stops: [0.0, 0.35],
                  ).createShader(rect),
                  blendMode: BlendMode.dstIn,
                  child: const Opacity(
                    opacity: 0.65,
                    child: AlchemyImage(
                      url:
                          'https://images.unsplash.com/photo-1556740738-b6a63e27c4df?auto=format&fit=crop&w=1200&q=80',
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
                            '— ABOUT ALCHEMY',
                            style: AlchemyTheme.sans(
                              size: 10.5,
                              weight: FontWeight.w700,
                              color: AlchemyColors.goldLight,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Our Story',
                            style: AlchemyTheme.serif(
                              size: isCompact ? 38 : 48,
                              weight: FontWeight.w600,
                              color: AlchemyColors.textOnDark,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            'Luxury in Every Look',
                            style: AlchemyTheme.serif(
                              size: isCompact ? 36 : 46,
                              weight: FontWeight.w600,
                              fontStyle: FontStyle.italic,
                              color: AlchemyColors.goldLight,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: Text(
                              'At Alchemy, eyewear is more than an accessory — it is an expression of personality, precision and purpose. Since 2018, we have brought the world\'s finest eyewear to discerning customers, blending timeless craftsmanship with expert eye care.',
                              style: AlchemyTheme.sans(
                                size: 13,
                                color: AlchemyColors.textOnDarkMuted,
                                height: 1.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Wrap(
                            spacing: 12,
                            runSpacing: 10,
                            children: [
                              GoldPillButton(
                                label: 'Visit Our Store',
                                trailingIcon: Icons.arrow_forward,
                                onTap: () => state.navigateTo(AppPage.contact),
                              ),
                              DarkPillButton(
                                label: 'Book Eye Test',
                                leadingIcon: Icons.visibility_outlined,
                                outlinedOnDark: true,
                                onTap: () => state.navigateTo(AppPage.contact),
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
                          alignment: Alignment.bottomCenter,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AlchemyColors.midnight
                                  .withValues(alpha: 0.86),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    AlchemyColors.gold.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Since 2018',
                                  style: AlchemyTheme.serif(
                                    size: 16,
                                    weight: FontWeight.w700,
                                    color: AlchemyColors.goldLight,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Trusted by 10,000+\nHappy Customers',
                                  textAlign: TextAlign.center,
                                  style: AlchemyTheme.sans(
                                    size: 11.5,
                                    color: AlchemyColors.textOnDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.star, size: 12, color: AlchemyColors.gold),
                                    Icon(Icons.star, size: 12, color: AlchemyColors.gold),
                                    Icon(Icons.star, size: 12, color: AlchemyColors.gold),
                                    Icon(Icons.star, size: 12, color: AlchemyColors.gold),
                                    Icon(Icons.star, size: 12, color: AlchemyColors.gold),
                                  ],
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

  Widget _buildOurStory(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 880;
    const stats = [
      (Icons.groups_outlined, '10,000+', 'Happy Customers'),
      (Icons.diamond_outlined, '50+', 'Premium Brands'),
      (Icons.visibility_outlined, '15,000+', 'Frames In Store'),
      (Icons.star_outline, '4.9 ★', 'Google Rating'),
    ];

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
              isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _storyCopy(),
                        const SizedBox(height: 22),
                        _storyPhotoCollage(),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: _storyCopy()),
                        const SizedBox(width: 32),
                        Expanded(flex: 6, child: _storyPhotoCollage()),
                      ],
                    ),
              const SizedBox(height: 28),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AlchemyColors.borderLight),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceAround,
                  spacing: 24,
                  runSpacing: 16,
                  children: stats.map((s) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(s.$1, size: 22, color: AlchemyColors.goldDark),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.$2,
                              style: AlchemyTheme.sans(
                                size: 17,
                                weight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              s.$3,
                              style: AlchemyTheme.sans(
                                size: 11,
                                color: AlchemyColors.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _storyCopy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '— OUR STORY',
          style: AlchemyTheme.sans(
            size: 10.5,
            weight: FontWeight.w700,
            color: AlchemyColors.goldDark,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'A Vision Crafted with Clarity',
          style: AlchemyTheme.serif(size: 32, weight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Text(
          'What began as a passion for exceptional eyewear has grown into a destination for luxury seekers. From sourcing authentic global brands to offering personalized fittings and advanced eye examinations, every detail at Alchemy is thoughtfully designed around you.',
          style: AlchemyTheme.sans(
            size: 13,
            color: AlchemyColors.inkSecondary,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '— Team Alchemy',
          style: AlchemyTheme.serif(
            size: 22,
            fontStyle: FontStyle.italic,
            color: AlchemyColors.goldDark,
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => state.navigateTo(AppPage.collections),
          child: Text(
            'Read More About Our Journey →',
            style: AlchemyTheme.sans(
              size: 12.5,
              weight: FontWeight.w700,
              color: AlchemyColors.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _storyPhotoCollage() {
    return SizedBox(
      height: 210,
      child: Row(
        children: [
          const Expanded(
            flex: 6,
            child: AlchemyImage(
              url:
                  'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=800&q=80',
              height: 210,
              borderRadius: BorderRadius.all(Radius.circular(10)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 5,
            child: Column(
              children: const [
                Expanded(
                  child: AlchemyImage(
                    url:
                        'https://images.unsplash.com/photo-1576091160550-2173dba999ef?auto=format&fit=crop&w=600&q=80',
                    width: double.infinity,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
                SizedBox(height: 10),
                Expanded(
                  child: AlchemyImage(
                    url:
                        'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=600&q=80',
                    width: double.infinity,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatDefinesAlchemy(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 820;
    const pillars = [
      (
        Icons.verified_user_outlined,
        'Genuine Brands',
        '100% authentic eyewear from the world\'s most loved luxury houses, sourced directly and verified.'
      ),
      (
        Icons.diamond_outlined,
        'Premium Quality',
        'Handpicked collections with superior materials, balanced weight and artisan finesse.'
      ),
      (
        Icons.visibility_outlined,
        'Expert Eye Care',
        'Comprehensive computerized eye examination by certified optometrists for precise vision.'
      ),
      (
        Icons.favorite_border,
        'Customer First',
        'Personal styling, honest guidance and dedicated after-sales support at every step.'
      ),
    ];

    return Container(
      width: double.infinity,
      color: AlchemyColors.midnight,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AlchemyTheme.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '— WHY WE EXIST',
                style: AlchemyTheme.sans(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: AlchemyColors.goldLight,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 4),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'What Defines ',
                      style: AlchemyTheme.serif(
                        size: 32,
                        weight: FontWeight.w600,
                        color: AlchemyColors.textOnDark,
                      ),
                    ),
                    TextSpan(
                      text: 'Alchemy',
                      style: AlchemyTheme.serif(
                        size: 32,
                        weight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                        color: AlchemyColors.goldLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              isCompact
                  ? Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: pillars
                          .map((p) => SizedBox(width: 260, child: _pillarCard(p)))
                          .toList(),
                    )
                  : Row(
                      children: pillars.map((p) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: _pillarCard(p),
                          ),
                        );
                      }).toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillarCard((IconData, String, String) p) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AlchemyColors.darkSurface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AlchemyColors.gold.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Icon(p.$1, size: 24, color: AlchemyColors.goldLight),
          const SizedBox(height: 10),
          Text(
            p.$2,
            style: AlchemyTheme.sans(
              size: 13.5,
              weight: FontWeight.w700,
              color: AlchemyColors.textOnDark,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            p.$3,
            textAlign: TextAlign.center,
            style: AlchemyTheme.sans(
              size: 11.5,
              color: AlchemyColors.textOnDarkMuted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreAndReviews(BuildContext context) {
    final isCompact = MediaQuery.sizeOf(context).width < 880;
    const brandLogos = [
      'Ray-Ban',
      'TOM FORD',
      'OAKLEY',
      'GUCCI',
      'PRADA',
      'DIOR',
      'BURBERRY',
      'PERSOL',
      'MONTBLANC',
      'CARRERA',
    ];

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
              // Store Experience
              isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _storeExperienceCopy(),
                        const SizedBox(height: 16),
                        _flagshipBanner(),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 4, child: _storeExperienceCopy()),
                        const SizedBox(width: 24),
                        Expanded(flex: 6, child: _flagshipBanner()),
                      ],
                    ),
              const SizedBox(height: 30),

              // Genuine Brands strip
              Text(
                'GENUINE BRANDS',
                style: AlchemyTheme.sans(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: AlchemyColors.goldDark,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Home to the World's Finest Eyewear",
                style: AlchemyTheme.serif(size: 28, weight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AlchemyColors.cardWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AlchemyColors.borderLight),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceEvenly,
                  spacing: 22,
                  runSpacing: 12,
                  children: brandLogos
                      .map(
                        (b) => Text(
                          b,
                          style: AlchemyTheme.serif(
                            size: 17,
                            weight: FontWeight.w700,
                            color: AlchemyColors.ink,
                            letterSpacing: 1.2,
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 22),

              // Google Reviews row
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: state.reviews.take(4).map((r) {
                  return SizedBox(
                    width: isCompact ? 300 : 280,
                    child: _ReviewCard(review: r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 18),
              GestureDetector(
                onTap: () => state.navigateTo(AppPage.brands),
                child: Text(
                  'Explore All Brands →',
                  style: AlchemyTheme.sans(
                    size: 12.5,
                    weight: FontWeight.w700,
                    color: AlchemyColors.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _storeExperienceCopy() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '— THE STORE EXPERIENCE',
          style: AlchemyTheme.sans(
            size: 10.5,
            weight: FontWeight.w700,
            color: AlchemyColors.goldDark,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Step Inside Our World',
          style: AlchemyTheme.serif(size: 30, weight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Located on MG Road, Bengaluru, our flagship store is designed as a luxury lounge — curated collections, private consultation spaces and a dedicated eye care studio.',
          style: AlchemyTheme.sans(
            size: 12.5,
            color: AlchemyColors.inkSecondary,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _flagshipBanner() {
    return SizedBox(
      height: 120,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const AlchemyImage(
            url:
                'https://images.unsplash.com/photo-1556740738-b6a63e27c4df?auto=format&fit=crop&w=900&q=80',
            borderRadius: BorderRadius.all(Radius.circular(10)),
            darkFallback: true,
          ),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: AlchemyColors.midnight.withValues(alpha: 0.42),
            ),
          ),
          Positioned(
            left: 14,
            bottom: 14,
            child: DarkPillButton(
              label: 'Visit Our Flagship Store',
              trailingIcon: Icons.arrow_forward,
              outlinedOnDark: true,
              verticalPadding: 8,
              onTap: () => state.navigateTo(AppPage.contact),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClosingBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: AlchemyColors.heroDarkGradient,
        border: Border(top: BorderSide(color: AlchemyColors.darkBorder)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Experience Luxury. See ',
                  style: AlchemyTheme.serif(
                    size: 30,
                    weight: FontWeight.w600,
                    color: AlchemyColors.textOnDark,
                  ),
                ),
                TextSpan(
                  text: 'Clearly.',
                  style: AlchemyTheme.serif(
                    size: 30,
                    weight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: AlchemyColors.goldLight,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Visit our store today or book your eye test online.',
            style: AlchemyTheme.sans(
              size: 12.5,
              color: AlchemyColors.textOnDarkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});
  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AlchemyColors.cardWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AlchemyColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipOval(
                child: AlchemyImage(
                  url: review.avatarUrl,
                  width: 38,
                  height: 38,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: List.generate(
                        review.rating,
                        (_) => const Icon(
                          Icons.star,
                          size: 12,
                          color: AlchemyColors.gold,
                        ),
                      ),
                    ),
                    Text(
                      review.customerName,
                      style: AlchemyTheme.sans(
                        size: 12.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      review.city,
                      style: AlchemyTheme.sans(
                        size: 10.5,
                        color: AlchemyColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AlchemyColors.creamBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: AlchemyColors.borderLight),
                ),
                child: Text(
                  'G',
                  style: AlchemyTheme.sans(
                    size: 11,
                    weight: FontWeight.w800,
                    color: const Color(0xFF4285F4),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '"${review.comment}"',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AlchemyTheme.sans(
              size: 11.5,
              color: AlchemyColors.inkSecondary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}
