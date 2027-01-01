import 'package:material_ui/material_ui.dart';

import '../theme/alchemy_theme.dart';

/// Luxury network image with smooth loading shimmer and bespoke eyewear vector
/// fallback so UI cards remain refined even offline or during slow loads.
class AlchemyImage extends StatelessWidget {
  const AlchemyImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.darkFallback = false,
    this.fallbackIcon = Icons.visibility_outlined,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool darkFallback;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (url.trim().isEmpty) {
      child = _buildFallback();
    } else {
      child = Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, img, progress) {
          if (progress == null) return img;
          return _buildLoadingPlaceholder();
        },
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildLoadingPlaceholder() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: darkFallback
              ? const [Color(0xFF161C2A), Color(0xFF21293C)]
              : const [Color(0xFFF3EEE6), Color(0xFFEAE2D6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 1.8,
            color: AlchemyColors.gold.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: darkFallback
              ? const [Color(0xFF141A28), Color(0xFF231F1B)]
              : const [Color(0xFFF5F0E8), Color(0xFFE8DFD1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: CustomPaint(
          size: const Size(84, 34),
          painter: _EyewearSilhouettePainter(
            color: darkFallback
                ? AlchemyColors.goldLight.withValues(alpha: 0.65)
                : AlchemyColors.midnight.withValues(alpha: 0.45),
          ),
        ),
      ),
    );
  }
}

class _EyewearSilhouettePainter extends CustomPainter {
  const _EyewearSilhouettePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final fill = Paint()
      ..color = color.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    final leftLens = RRect.fromRectAndRadius(
      Rect.fromLTWH(6, 5, size.width * 0.36, size.height - 10),
      const Radius.circular(10),
    );
    final rightLens = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.58, 5, size.width * 0.36, size.height - 10),
      const Radius.circular(10),
    );

    canvas.drawRRect(leftLens, fill);
    canvas.drawRRect(rightLens, fill);
    canvas.drawRRect(leftLens, stroke);
    canvas.drawRRect(rightLens, stroke);

    // Double bridge
    canvas.drawLine(
      Offset(size.width * 0.42, size.height * 0.34),
      Offset(size.width * 0.58, size.height * 0.34),
      stroke,
    );
    canvas.drawLine(
      Offset(size.width * 0.44, size.height * 0.48),
      Offset(size.width * 0.56, size.height * 0.48),
      stroke..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _EyewearSilhouettePainter oldDelegate) =>
      oldDelegate.color != color;
}
