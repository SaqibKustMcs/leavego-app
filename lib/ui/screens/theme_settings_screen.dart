import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/theme_controller.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';

class ThemeSettingsScreen extends StatefulWidget {
  const ThemeSettingsScreen({super.key});

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController = Get.find<ThemeController>();
    _themeController.addListener(_onThemeUpdate);
  }

  void _onThemeUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _themeController.removeListener(_onThemeUpdate);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                AppBackButton(color: colors.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Theme',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.appBarForeground,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Choose how TaskBulls looks on this device.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            _ThemeOptionsCard(
              selected: _themeController.themeMode,
              onSelected: _themeController.setThemeMode,
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionsCard extends StatelessWidget {
  const _ThemeOptionsCard({required this.selected, required this.onSelected});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Column(
        children: [
          _ThemeModeTile(
            icon: Icons.light_mode_outlined,
            title: 'Light',
            subtitle: 'Always use light appearance',
            selected: selected == ThemeMode.light,
            onTap: () => onSelected(ThemeMode.light),
          ),
          Divider(height: 1, thickness: 1, color: colors.divider, indent: 16, endIndent: 16),
          _ThemeModeTile(
            icon: Icons.dark_mode_outlined,
            title: 'Dark',
            subtitle: 'Always use dark appearance',
            selected: selected == ThemeMode.dark,
            onTap: () => onSelected(ThemeMode.dark),
          ),
          Divider(height: 1, thickness: 1, color: colors.divider, indent: 16, endIndent: 16),
          _ThemeModeTile(
            icon: Icons.brightness_auto_outlined,
            title: 'System default',
            subtitle: 'Match your device settings',
            selected: selected == ThemeMode.system,
            onTap: () => onSelected(ThemeMode.system),
          ),
        ],
      ),
    );
  }
}

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              height: 32,
              width: 32,
              decoration: BoxDecoration(
                color: colors.chipBackgroundAlt,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Icon(icon, size: 20, color: colors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w400,
                      fontSize: 12,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, color: colors.primary, size: 22)
            else
              Icon(Icons.circle_outlined, color: colors.textSecondary, size: 22),
          ],
        ),
      ),
    );
  }
}

String themeModeLabel(ThemeMode mode) {
  return switch (mode) {
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System default',
    ThemeMode.light => 'Light',
  };
}
