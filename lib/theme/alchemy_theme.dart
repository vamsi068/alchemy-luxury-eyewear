import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AlchemyColors {
  AlchemyColors._();

  static const Color topBarDark = Color(0xFF0A0E16);
  static const Color midnight = Color(0xFF101521);
  static const Color darkSurface = Color(0xFF161C2B);
  static const Color darkCard = Color(0xFF1C2333);
  static const Color darkBorder = Color(0xFF283044);

  static const Color creamBg = Color(0xFFFAF7F2);
  static const Color warmCream = Color(0xFFF3EDE3);
  static const Color studioCardBg = Color(0xFFF1ECE4);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color borderLight = Color(0xFFE7DFD3);

  static const Color gold = Color(0xFFC8A252);
  static const Color goldLight = Color(0xFFE0BE74);
  static const Color goldDark = Color(0xFFA67E33);
  static const Color goldSoftTint = Color(0xFFF8F1E1);

  static const Color ink = Color(0xFF1A1E28);
  static const Color inkSecondary = Color(0xFF5C616E);
  static const Color inkMuted = Color(0xFF8C909B);
  static const Color textOnDark = Color(0xFFF6F1E9);
  static const Color textOnDarkMuted = Color(0xFFA8AEBC);

  static const Color successGreen = Color(0xFF1F8F5B);
  static const Color whatsappGreen = Color(0xFF28A755);
  static const Color dangerRed = Color(0xFFC94242);

  static const LinearGradient goldButtonGradient = LinearGradient(
    colors: [Color(0xFFDFBE74), Color(0xFFC29644)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient heroDarkGradient = LinearGradient(
    colors: [Color(0xFF0B0F18), Color(0xFF141A29), Color(0xFF1F1B17)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AlchemyTheme {
  AlchemyTheme._();

  static const double maxContentWidth = 1220;

  static TextStyle serif({
    double size = 32,
    FontWeight weight = FontWeight.w600,
    Color color = AlchemyColors.ink,
    FontStyle fontStyle = FontStyle.normal,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontStyle: fontStyle,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AlchemyColors.ink,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
    );
  }

  static ThemeData buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AlchemyColors.creamBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AlchemyColors.gold,
        primary: AlchemyColors.gold,
        secondary: AlchemyColors.midnight,
        surface: AlchemyColors.creamBg,
      ),
    );
    return base.copyWith(
      textTheme: GoogleFonts.plusJakartaSansTextTheme(base.textTheme),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AlchemyColors.cardWhite,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AlchemyColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AlchemyColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AlchemyColors.gold, width: 1.4),
        ),
        hintStyle: sans(size: 13, color: AlchemyColors.inkMuted),
      ),
    );
  }

  /// Formats Indian Rupee numbers like `₹12,990` or `₹34,540`.
  static String formatInr(num value) {
    final rounded = value.round();
    final negative = rounded < 0;
    final digits = rounded.abs().toString();
    if (digits.length <= 3) {
      return '${negative ? '- ' : ''}₹$digits';
    }
    final lastThree = digits.substring(digits.length - 3);
    final remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    for (int i = 0; i < remaining.length; i++) {
      buffer.write(remaining[i]);
      final posFromRight = remaining.length - 1 - i;
      if (posFromRight > 0 && posFromRight % 2 == 0) {
        buffer.write(',');
      }
    }
    return '${negative ? '- ' : ''}₹$buffer,$lastThree';
  }
}

Color hexToColor(String hex, {Color fallback = AlchemyColors.midnight}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final parsed = int.tryParse('FF$cleaned', radix: 16);
    if (parsed != null) return Color(parsed);
  }
  return fallback;
}
