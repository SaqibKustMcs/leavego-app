import 'package:flutter/material.dart';
import 'package:leavego_app/ui/models/today_glance_tab.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

/// Tasks / Meetings toggle shared by home dropdown and Today's Glance detail.
class TodayGlanceTabSwitcher extends StatelessWidget {
  const TodayGlanceTabSwitcher({
    super.key,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    this.showActiveTab = true,
    this.tasksTabLabel,
  });

  final TodayGlanceTab selected;
  final ValueChanged<TodayGlanceTab> onChanged;
  final bool compact;
  /// Home: false (Tasks + Meetings only). View All: true (Today + Active + Meetings).
  final bool showActiveTab;
  final String? tasksTabLabel;

  List<TodayGlanceTab> get _visibleTabs => showActiveTab
      ? TodayGlanceTab.values
      : const [TodayGlanceTab.tasks, TodayGlanceTab.meetings];

  TodayGlanceTab get _displaySelected {
    if (!showActiveTab && selected == TodayGlanceTab.activeTasks) {
      return TodayGlanceTab.tasks;
    }
    return selected;
  }

  String _labelFor(TodayGlanceTab tab) {
    if (tab == TodayGlanceTab.tasks && tasksTabLabel != null) {
      return tasksTabLabel!;
    }
    return tab.label;
  }

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _CompactGlanceDropdown(
        selected: _displaySelected,
        onChanged: onChanged,
        visibleTabs: _visibleTabs,
        labelFor: _labelFor,
      );
    }

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          for (var i = 0; i < _visibleTabs.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: _Segment(
                label: _labelFor(_visibleTabs[i]),
                selected: _displaySelected == _visibleTabs[i],
                onTap: () => onChanged(_visibleTabs[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.progressTrack,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? colors.textOnPrimary : colors.primary,
              fontWeight: FontWeight.w500,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompactGlanceDropdown extends StatelessWidget {
  const _CompactGlanceDropdown({
    required this.selected,
    required this.onChanged,
    required this.visibleTabs,
    required this.labelFor,
  });

  final TodayGlanceTab selected;
  final ValueChanged<TodayGlanceTab> onChanged;
  final List<TodayGlanceTab> visibleTabs;
  final String Function(TodayGlanceTab tab) labelFor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return PopupMenuButton<TodayGlanceTab>(
      initialValue: selected,
      onSelected: onChanged,
      offset: const Offset(0, 40),
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.border, width: 0.5),
      ),
      itemBuilder: (context) {
        return visibleTabs
            .map(
              (tab) => PopupMenuItem<TodayGlanceTab>(
                value: tab,
                child: Text(
                  labelFor(tab),
                  style: TextStyle(
                    fontWeight: tab == selected ? FontWeight.w700 : FontWeight.w500,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            )
            .toList();
      },
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(8)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              labelFor(selected),
              style: TextStyle(
                color: colors.textOnPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(width: 2),
            Icon(Icons.keyboard_arrow_down_rounded, color: colors.textOnPrimary, size: 18),
          ],
        ),
      ),
    );
  }
}
