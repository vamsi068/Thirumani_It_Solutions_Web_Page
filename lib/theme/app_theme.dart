import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Thirumani IT Solutions — Luxury Brand Identity & Design System
/// Palette: Ivory White (#F8F6F0) | Deep Navy (#0F1B3D) | Royal Blue (#2563EB) | Gold (#C9A24B)
/// Typography: Plus Jakarta Sans (Headings) | DM Sans (UI / Body) | Great Vibes (Signatures)
class AppColors {
  static const Color ivory = Color(0xFFF8F6F0);
  static const Color ivoryLight = Color(0xFFFCFBF8);
  static const Color ivoryWarm = Color(0xFFF3EFE6);
  static const Color ivoryBorder = Color(0xFFE7DFCE);
  static const Color white = Color(0xFFFFFFFF);

  static const Color navy = Color(0xFF0F1B3D);
  static const Color navyDeep = Color(0xFF09122B);
  static const Color navyMid = Color(0xFF162654);
  static const Color navyLight = Color(0xFF1F3470);

  static const Color royal = Color(0xFF2563EB);
  static const Color royalHover = Color(0xFF1D4ED8);

  static const Color gold = Color(0xFFC9A24B);
  static const Color goldLight = Color(0xFFDFC076);
  static const Color goldBright = Color(0xFFE6C87B);
  static const Color goldDark = Color(0xFFA68232);
  static const Color goldSoft = Color(0x24C9A24B);
  static const Color goldBorder = Color(0x6BC9A24B);

  static const Color textPrimary = Color(0xFF0F1B3D);
  static const Color textBody = Color(0xFF475066);
  static const Color textMuted = Color(0xFF6E768A);
  static const Color textOnDark = Color(0xFFF8F6F0);
  static const Color textOnDarkMuted = Color(0xC2F8F6F0);

  static const LinearGradient gradSignature = LinearGradient(
    colors: [navy, royal, gold],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient gradGold = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD9B664), Color(0xFFC9A24B), Color(0xFFB38A35)],
  );

  static const LinearGradient gradNavy = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0B1430), Color(0xFF0F1B3D), Color(0xFF162959)],
  );

  static const LinearGradient gradPromo = LinearGradient(
    colors: [Color(0xFFFBF4E1), Color(0xFFF5E8C6)],
  );

  static const List<BoxShadow> shadowSm = [
    BoxShadow(
      color: Color(0x0D0F1B3D),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(
      color: Color(0x140F1B3D),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      color: Color(0x240F1B3D),
      blurRadius: 54,
      offset: Offset(0, 22),
    ),
  ];

  static const List<BoxShadow> shadowGold = [
    BoxShadow(
      color: Color(0x40C9A24B),
      blurRadius: 36,
      offset: Offset(0, 14),
    ),
  ];

  static Color parseHex(String hex, {Color fallback = navy}) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      return Color(int.tryParse('FF$cleaned', radix: 16) ?? fallback.toARGB32());
    }
    if (cleaned.length == 8) {
      return Color(int.tryParse(cleaned, radix: 16) ?? fallback.toARGB32());
    }
    return fallback;
  }
}

class AppTypography {
  static final String? _displayFamily =
      GoogleFonts.plusJakartaSans().fontFamily;
  static final String? _bodyFamily = GoogleFonts.dmSans().fontFamily;
  static final String? _scriptFamily = GoogleFonts.greatVibes().fontFamily;

  static TextStyle display({
    double size = 32,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.navy,
    FontStyle fontStyle = FontStyle.normal,
    double height = 1.16,
    double letterSpacing = -0.4,
  }) {
    return TextStyle(
      fontFamily: _displayFamily,
      fontFamilyFallback: const ['Plus Jakarta Sans', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      fontStyle: fontStyle,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle body({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textBody,
    double height = 1.6,
    double letterSpacing = 0,
    FontStyle fontStyle = FontStyle.normal,
  }) {
    return TextStyle(
      fontFamily: _bodyFamily,
      fontFamilyFallback: const ['DM Sans', 'sans-serif'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
    );
  }

  static TextStyle script({
    double size = 32,
    Color color = AppColors.navy,
  }) {
    return TextStyle(
      fontFamily: _scriptFamily,
      fontFamilyFallback: const ['Great Vibes', 'cursive'],
      fontSize: size,
      color: color,
      height: 1.1,
    );
  }
}

class AppTheme {
  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.ivory,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.gold,
        surface: AppColors.ivory,
      ),
      fontFamily: GoogleFonts.dmSans().fontFamily,
      dividerColor: AppColors.ivoryBorder,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.ivoryLight,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.ivoryBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.ivoryBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5),
        ),
        hintStyle: AppTypography.body(size: 14, color: AppColors.textMuted),
      ),
    );
  }
}

class Responsive {
  static const double maxContentWidth = 1440;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 700;

  static bool isTablet(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w >= 700 && w < 1100;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1100;

  static double horizontalPadding(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    if (w < 640) return 18;
    if (w < 1100) return 28;
    return 44;
  }
}
