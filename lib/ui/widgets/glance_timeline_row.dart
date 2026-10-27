import 'package:flutter/material.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

/// Task-style row used on Today's Glance (timeline + card).
class GlanceTimelineRow extends StatelessWidget {
  const GlanceTimelineRow({
    super.key,
    required this.isActive,
    required this.isLast,
    required this.title,
    required this.weekday,
    required this.assignment,
    required this.time,
    required this.onTap,
  });

  final bool isActive;
  final bool isLast;
  final String title;
  final String weekday;
  final String assignment;
  final String time;
  final VoidCallback onTap;

  static const double _railWidth = 28;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final cardColor = isActive ? colors.progressTrack : colors.surface;
    final cardBorder = isActive ? colors.progressTrack : colors.border;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: _railWidth,
            child: Column(
              children: [
                GlanceTimelineDot(filled: isActive),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: colors.primary.withValues(alpha: 0.25),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: cardBorder, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: TextStyle(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            if (weekday.isNotEmpty)
                              Text(
                                weekday,
                                style: TextStyle(
                                  color: colors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                          ],
                        ),
                        if (assignment.isNotEmpty || time.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  assignment,
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              if (time.isNotEmpty)
                                Text(
                                  time,
                                  style: TextStyle(
                                    color: colors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GlanceTimelineDot extends StatelessWidget {
  const GlanceTimelineDot({super.key, required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    if (filled) {
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
      );
    }
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primary, width: 1.5),
        color: colors.scaffoldBackground,
      ),
    );
  }
}
