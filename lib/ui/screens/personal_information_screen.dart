import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/utils/app_roles.dart';

class PersonalInformationScreen extends StatefulWidget {
  const PersonalInformationScreen({super.key});

  @override
  State<PersonalInformationScreen> createState() => _PersonalInformationScreenState();
}

class _PersonalInformationScreenState extends State<PersonalInformationScreen> {
  late final AppController _appController;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _appController.addListener(_onUpdate);
    if (_appController.meData == null) {
      _appController.loadMe();
    }
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _appController.removeListener(_onUpdate);
    super.dispose();
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'U';
    final parts = trimmed.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts[0].characters.first + parts[1].characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final me = _appController.meData;
    final name = me?.name ?? '-';
    final email = me?.email ?? '-';
    final role = AppRoles.displayName(me?.role);
    final department = (me?.department?.trim().isNotEmpty == true)
        ? me!.department!.trim()
        : (me?.departmentId ?? '-');
    final isActive = me?.isActive == true;
    final statusLabel = isActive ? 'Active' : 'Inactive';
    final statusColor = isActive ? colors.statusApprovedForeground : colors.error;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(color: colors.primary),
        title: Text(
          'Personal Information',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: RefreshIndicator(
        onRefresh: () => _appController.loadMe(),
        color: colors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics()),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const SizedBox(height: 8),
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      color: colors.avatarBackground,
                      shape: BoxShape.circle,
                      border: Border.all(width: 0.5, color: colors.primary),
                    ),
                    child: Center(
                      child: Text(
                        _initials(name),
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  // Positioned(
                  //   right: 0,
                  //   bottom: 0,
                  //   child: Container(
                  //     width: 24,
                  //     height: 24,
                  //     decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
                  //     child: Icon(Icons.edit_outlined, color: colors.textOnPrimary, size: 18),
                  //   ),
                  // ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Employee Information',
              style: TextStyle(color: colors.primary, fontWeight: FontWeight.w600, fontSize: 16),
            ),
            const SizedBox(height: 12),
            if (_appController.meError != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _appController.meError!,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border, width: 0.5),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    iconAsset: 'assets/images/profile_name.webp',
                    label: 'Name',
                    value: name,
                  ),
                  const _RowDivider(),
                  _InfoRow(
                    iconAsset: 'assets/images/profile_email.webp',
                    label: 'E-Mail',
                    value: email,
                  ),
                  const _RowDivider(),
                  _InfoRow(
                    iconAsset: 'assets/images/profile_role.webp',
                    label: 'Role',
                    value: role,
                  ),
                  const _RowDivider(),
                  _InfoRow(
                    iconAsset: 'assets/images/profile_department.webp',
                    label: 'Department',
                    value: department,
                  ),
                  const _RowDivider(),
                  _InfoRow(
                    iconAsset: 'assets/images/profile_status.webp',
                    label: 'Status',
                    value: statusLabel,
                    valueColor: statusColor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 5),
      child: Divider(height: 1, thickness: 1, color: colors.divider),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.iconAsset,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String iconAsset;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = Image.asset(iconAsset, width: 20, height: 20, fit: BoxFit.contain);
    final icon = isDark
        ? ColorFiltered(
            colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
            child: image,
          )
        : image;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                color: colors.textPrimary,
                fontWeight: FontWeight.w400,
                fontSize: 16,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor ?? colors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
