import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

class AppTheme {
  static const double controlRadius = 4;
  static const String fontFamily = 'Inter';

  // Legacy const aliases (same values as [AppColors.light]). Prefer AppColors.of(context).
  static const Color navy = Color(0xFF173559);
  static const Color lightNavy = Color(0xFF3757D8);
  static const Color appBackground = Color(0xFFFCFFFF);
  static const Color authFlowBackground = Color(0xFFF4F6FA);
  static const Color cardBackground = Color(0xFFFFFFFF);

  static double textScale(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return (shortestSide / 390).clamp(1.0, 1.1);
  }

  static ThemeData light() => _buildTheme(AppColors.light, Brightness.light);

  static ThemeData dark() => _buildTheme(AppColors.dark, Brightness.dark);

  static ThemeData _buildTheme(AppColors colors, Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.primary,
      onPrimary: colors.textOnPrimary,
      secondary: colors.primaryGradientEnd,
      onSecondary: colors.textOnPrimary,
      error: colors.error,
      onError: colors.textOnPrimary,
      surface: colors.surface,
      onSurface: colors.textPrimary,
    );

    final textTheme = ThemeData(brightness: brightness).textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    );

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.scaffoldBackground,
      dividerColor: colors.divider,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.scaffoldBackground,
        foregroundColor: colors.appBarForeground,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: colors.appBarForeground),
        actionsIconTheme: IconThemeData(color: colors.appBarForeground),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontFamily: fontFamily,
          fontWeight: FontWeight.w700,
          color: colors.appBarForeground,
        ),
        systemOverlayStyle: overlayStyle,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.inputFill,
        hintStyle: TextStyle(color: colors.textHint),
        labelStyle: TextStyle(color: colors.textHint),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: colors.inputBorderFocused, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: colors.textOnPrimary,
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(controlRadius)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: colors.link),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.fabBackground,
        foregroundColor: colors.fabForeground,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: colors.bottomNavBackground,
        selectedItemColor: colors.bottomNavSelected,
        unselectedItemColor: colors.bottomNavUnselected,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
