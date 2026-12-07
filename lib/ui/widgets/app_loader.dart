import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';

/// Animated TaskBulls logo — `assets/images/2.gif` (splash branding).
class AppLogoGif extends StatelessWidget {
  const AppLogoGif({super.key, this.size = 40});

  static const String asset = 'assets/images/2.gif';

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: size,
      width: size,
      fit: BoxFit.contain,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// [SpinKitSpinningLines] loader. Use [fill] for full-screen / body loading states.
class AppLoader extends StatelessWidget {
  const AppLoader({
    super.key,
    this.color = AppTheme.navy,
    this.size = 64,
    this.fill = false,
  });

  final Color color;
  final double size;

  /// When true, expands to the parent bounds and centers the spinner (e.g. scaffold body).
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color == AppTheme.navy ? AppColors.of(context).primary : color;
    final spinner = SpinKitSpinningLines(
      color: effectiveColor,
      size: size,
      lineWidth: (size / 50).clamp(1.5, 3.5),
    );

    final centered = Center(child: spinner);
    if (fill) {
      return SizedBox.expand(child: centered);
    }
    return centered;
  }
}

/// Tall centered loader for list / scroll empty states (uses ~50% of screen height).
class AppScreenLoader extends StatelessWidget {
  const AppScreenLoader({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.5;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: AppLoader(size: size, fill: true),
    );
  }
}

/// Compact [SpinKitSpinningLines] for buttons and inline rows.
class AppButtonLoader extends StatelessWidget {
  const AppButtonLoader({super.key, this.color = Colors.white, this.size = 22});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SpinKitSpinningLines(
      color: color,
      size: size,
      lineWidth: (size / 22).clamp(1.2, 2.5),
    );
  }
}