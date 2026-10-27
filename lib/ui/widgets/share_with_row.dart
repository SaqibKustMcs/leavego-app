import 'package:flutter/material.dart';
import 'package:leavego_app/models/users_response.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';

class ShareWithRow extends StatelessWidget {
  const ShareWithRow({
    super.key,
    required this.usersLoading,
    required this.usersAvailable,
    required this.selectedUsers,
    required this.onTap,
    this.label = 'Share with',
  });

  final bool usersLoading;
  final bool usersAvailable;
  final List<AppUserItem> selectedUsers;
  final VoidCallback? onTap;
  final String label;

  static const List<Color> _avatarColors = <Color>[
    Color(0xFF7986CB),
    Color(0xFF4DB6AC),
    Color(0xFFE57373),
    Color(0xFFBA68C8),
  ];

  Color _avatarColor(int id) => _avatarColors[id % _avatarColors.length];

  String _initial(AppUserItem user) {
    final name = user.name.trim();
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final extraCount = selectedUsers.length > 1 ? selectedUsers.length - 1 : 0;

    return Material(
      color: colors.inputFill,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.inputBorder, width: 0.5),
          ),
          child: Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colors.textSecondary,
                ),
              ),
              const Spacer(),
              if (usersLoading)
                SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: colors.primary),
                )
              else if (selectedUsers.isNotEmpty) ...[
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: _avatarColor(selectedUsers.first.id),
                      child: Text(
                        _initial(selectedUsers.first),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (extraCount > 0)
                      Positioned(
                        right: -20,
                        child: Row(
                          children: [
                            const SizedBox(width: 6),
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: colors.chipBackground,
                              child: Text(
                                '+$extraCount',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ] else
                Text(
                  usersAvailable ? 'Select' : 'No users',
                  style: TextStyle(color: colors.textSecondary, fontSize: 14),
                ),
              const SizedBox(width: 17),
              Icon(Icons.chevron_right_rounded, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
