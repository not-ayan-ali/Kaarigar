import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  // ── Brand ───────────────────────────────────────────────────────────────
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryLight = Color(0xFF1E88E5);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color accent = Color(0xFFFF8F00);
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFD32F2F);

  // ── Accent chip palette (reference: green/orange pills) ─────────────────
  static const Color chipGreen = Color(0xFF43A047);
  static const Color chipOrange = Color(0xFFFF8F00);
  static const Color chipBlue = Color(0xFF1E88E5);
  static const Color chipPurple = Color(0xFF7C4DFF);
  static const Color chipRed = Color(0xFFE53935);
  static const Color chipTeal = Color(0xFF00897B);

  // ── Light surfaces ───────────────────────────────────────────────────────
  static const Color background = Color(0xFFF7F8FA);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFF0F2F5);
  static const Color onSurface = Color(0xFF1A1A2E);
  static const Color onSurfaceVariant = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color inputFill = Color(0xFFF7F8FA);

  // ── Stars / ratings ─────────────────────────────────────────────────────
  static const Color starActive = Color(0xFFFFB300);
  static const Color starInactive = Color(0xFFE0E0E0);

  // ── Status ──────────────────────────────────────────────────────────────
  static const Color statusOpen = chipBlue;
  static const Color statusAccepted = chipGreen;
  static const Color statusCompleted = Color(0xFF757575);

  // ── Chat ────────────────────────────────────────────────────────────────
  static const Color chatBubbleMine = Color(0xFFE3F2FD);
  static const Color chatBubbleOther = Color(0xFFF5F5F5);

  // ── Skeleton ────────────────────────────────────────────────────────────
  static const Color skeleton = Color(0xFFE5E7EB);

  // ── Dark surfaces ────────────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F0F14);
  static const Color darkSurface = Color(0xFF1A1A24);
  static const Color darkSurfaceVariant = Color(0xFF242432);
  static const Color darkOnSurface = Color(0xFFF1F1F5);
  static const Color darkOnSurfaceVariant = Color(0xFF9CA3AF);
  static const Color darkDivider = Color(0xFF2D2D3D);
  static const Color darkInputFill = Color(0xFF242432);
  static const Color darkChatBubbleMine = Color(0xFF1A3A5C);
  static const Color darkChatBubbleOther = Color(0xFF2C2C3C);
  static const Color darkSkeleton = Color(0xFF2D2D3D);

  // ── Shadows ─────────────────────────────────────────────────────────────
  static const Color shadow = Color(0x08000000);
  static const Color darkShadow = Color(0x1A000000);
}

class AppSpacing {
  AppSpacing._();
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  AppRadius._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double card = 16;
  static const double pill = 24;
  static const double full = 999;
}

/// Centralised text-style presets (all use Inter via google_fonts).
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get display => GoogleFonts.inter(
        fontSize: 32, fontWeight: FontWeight.w800, height: 1.2, letterSpacing: -0.5);

  static TextStyle get heading => GoogleFonts.inter(
        fontSize: 22, fontWeight: FontWeight.w700, height: 1.3);

  static TextStyle get subheading => GoogleFonts.inter(
        fontSize: 18, fontWeight: FontWeight.w600, height: 1.4);

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w400, height: 1.5);

  static TextStyle get bodyEmph => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600, height: 1.5);

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 13, fontWeight: FontWeight.w400, height: 1.4);

  static TextStyle get badge => GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.2);

  static TextStyle get label => GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.3);

  static TextStyle get statValue => GoogleFonts.inter(
        fontSize: 20, fontWeight: FontWeight.w800, height: 1.1);
}

Map<String, IconData> tradeIcons = {
  'electrician': Icons.bolt,
  'plumber': Icons.plumbing,
  'tailor': Icons.content_cut,
  'AC technician': Icons.ac_unit,
  'carpenter': Icons.handyman,
};

/// Chip colors keyed by trade for colored trade pills
Map<String, Color> tradeColors = {
  'electrician': AppColors.chipOrange,
  'plumber': AppColors.chipBlue,
  'tailor': AppColors.chipPurple,
  'AC technician': AppColors.chipTeal,
  'carpenter': AppColors.chipGreen,
};

Map<String, Color> statusColorMap = {
  'open': AppColors.statusOpen,
  'accepted': AppColors.statusAccepted,
  'completed': AppColors.statusCompleted,
};

String capitalize(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

extension ThemeColorsX on BuildContext {
  Color get onSurface => Theme.of(this).colorScheme.onSurface;
  Color get onSurfaceVariant => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get surface => Theme.of(this).colorScheme.surface;
  Color get background => Theme.of(this).scaffoldBackgroundColor;
  Color get divider => Theme.of(this).colorScheme.outline;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      error: AppColors.error,
      surface: AppColors.surface,
      surfaceContainerHighest: AppColors.surfaceVariant,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onError: Colors.white,
      onSurface: AppColors.onSurface,
      onSurfaceVariant: AppColors.onSurfaceVariant,
      outline: AppColors.divider,
    );

    return _buildTheme(colorScheme, AppColors.background, AppColors.inputFill,
        AppColors.divider, AppColors.onSurfaceVariant, isLight: true);
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.accent,
      error: AppColors.error,
      surface: AppColors.darkSurface,
      surfaceContainerHighest: AppColors.darkSurfaceVariant,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onError: Colors.white,
      onSurface: AppColors.darkOnSurface,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      outline: AppColors.darkDivider,
    );

    return _buildTheme(
        colorScheme,
        AppColors.darkBackground,
        AppColors.darkInputFill,
        AppColors.darkDivider,
        AppColors.darkOnSurfaceVariant,
        isLight: false);
  }

  static ThemeData _buildTheme(
    ColorScheme colorScheme,
    Color scaffoldBg,
    Color inputFill,
    Color dividerColor,
    Color hintColor, {
    required bool isLight,
  }) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: GoogleFonts.interTextTheme(ThemeData(brightness: colorScheme.brightness).textTheme),
      // ── AppBar ──────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: AppTextStyles.subheading.copyWith(
          color: colorScheme.onSurface,
        ),
        surfaceTintColor: Colors.transparent,
      ),
      // ── Inputs ──────────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: BorderSide(color: dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 14),
        labelStyle: AppTextStyles.caption.copyWith(color: hintColor),
        hintStyle:
            AppTextStyles.caption.copyWith(color: hintColor.withValues(alpha: 0.7)),
      ),
      // ── Cards ─────────────────────────────────────────────────────────────
      // Flat style: no shadow, subtle border instead
      cardTheme: CardThemeData(
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: dividerColor, width: 1),
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        color: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      // ── Filled Buttons ───────────────────────────────────────────────────
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          elevation: 0,
          textStyle: AppTextStyles.bodyEmph,
        ),
      ),
      // ── Outlined Buttons ─────────────────────────────────────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          side: const BorderSide(color: AppColors.primary),
          textStyle: AppTextStyles.bodyEmph,
        ),
      ),
      // ── Text Buttons ─────────────────────────────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          textStyle: AppTextStyles.caption
              .copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      // ── Chips ────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        side: BorderSide.none,
        backgroundColor: AppColors.primary.withValues(alpha: 0.12),
        labelStyle: AppTextStyles.badge.copyWith(color: AppColors.primary),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      // ── NavigationBar ────────────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: colorScheme.surface,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.label.copyWith(
            color: selected ? AppColors.primary : hintColor,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.primary : hintColor,
            size: 22,
          );
        }),
      ),
      // ── Divider ──────────────────────────────────────────────────────────
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
