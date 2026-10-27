import 'package:flutter/material.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

/// Empty state for Today's Glance tasks or meetings (same illustration).
class TodayGlanceEmptyTasks extends StatelessWidget {
  const TodayGlanceEmptyTasks({
    super.key,
    this.compact = false,
    this.message = 'No tasks due today.',
  });

  final bool compact;
  final String message;

  static const String asset = 'assets/images/empty_today_glance_task.webp';

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = Image.asset(
      asset,
      width: compact ? 128 : 220,
      height: compact ? 96 : 160,
      fit: BoxFit.contain,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDark)
          Opacity(opacity: 0.92, child: image)
        else
          image,
        SizedBox(height: compact ? 8 : 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: compact ? 13 : 14,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
