import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/users_response.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';
import 'package:leavego_app/ui/widgets/app_text_field.dart';

class SelectProjectMembersScreen extends StatefulWidget {
  const SelectProjectMembersScreen({
    super.key,
    required this.initiallySelected,
    this.allowedUserIds,
    this.lockedMemberIds = const <int>{},
    this.maxSelections,
    this.appBarTitle = 'Select Members',
    this.asBottomSheet = false,
  });

  final Set<int> initiallySelected;
  final Set<int>? allowedUserIds;

  /// Cannot be removed (e.g. project creator). Used for project member pick only.
  final Set<int> lockedMemberIds;
  final int? maxSelections;
  final String appBarTitle;
  final bool asBottomSheet;

  static Future<Set<int>?> showBottomSheet(
    BuildContext context, {
    required Set<int> initiallySelected,
    Set<int>? allowedUserIds,
    Set<int> lockedMemberIds = const <int>{},
    int? maxSelections,
    String appBarTitle = 'Select Members',
  }) {
    final colors = AppColors.of(context);
    return showModalBottomSheet<Set<int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.scaffoldBackground,
      barrierColor: colors.overlayScrim,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.borderStrong, width: 0.5),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        final topInset = MediaQuery.paddingOf(sheetContext).top;
        return Padding(
          padding: EdgeInsets.only(top: topInset > 0 ? 8 : 0),
          child: FractionallySizedBox(
            heightFactor: 0.92,
            child: SelectProjectMembersScreen(
              initiallySelected: initiallySelected,
              allowedUserIds: allowedUserIds,
              lockedMemberIds: lockedMemberIds,
              maxSelections: maxSelections,
              appBarTitle: appBarTitle,
              asBottomSheet: true,
            ),
          ),
        );
      },
    );
  }

  @override
  State<SelectProjectMembersScreen> createState() => _SelectProjectMembersScreenState();
}

class _SelectProjectMembersScreenState extends State<SelectProjectMembersScreen> {
  static const List<Color> _avatarColors = <Color>[
    Color(0xFFE57373),
    Color(0xFF4DB6AC),
    Color(0xFFFFB74D),
    Color(0xFFBA68C8),
    Color(0xFF9E9D24),
    Color(0xFF7986CB),
    Color(0xFF8D6E63),
  ];

  late final AppController _appController;
  late final Set<int> _selected;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _selected = Set<int>.from(widget.initiallySelected)..addAll(widget.lockedMemberIds);
    _appController.addListener(_onUpdate);
    if (_appController.users.isEmpty && !_appController.usersLoading) {
      _appController.loadUsers();
    }
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _appController.removeListener(_onUpdate);
    _searchController.dispose();
    super.dispose();
  }

  void _popWithSelection() {
    Navigator.of(context).pop(Set<int>.from(_selected));
  }

  Widget _addButton(AppColors colors) {
    return TextButton.icon(
      onPressed: _popWithSelection,
      icon: Icon(Icons.add, size: 18, color: colors.primary),
      label: const Text('Add'),
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        visualDensity: VisualDensity.compact,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }

  List<AppUserItem> _activeUsersUnique() {
    final seen = <int>{};
    final users = <AppUserItem>[];
    final allowed = widget.allowedUserIds;
    for (final user in _appController.users) {
      if (!user.isActive) continue;
      if (allowed != null && !allowed.contains(user.id)) continue;
      if (seen.add(user.id)) users.add(user);
    }
    users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return users;
  }

  List<AppUserItem> _filteredUsers(List<AppUserItem> users) {
    if (_query.isEmpty) return users;
    return users.where((user) {
      final name = user.name.toLowerCase();
      final email = user.email.toLowerCase();
      return name.contains(_query) || email.contains(_query);
    }).toList();
  }

  Color _avatarColor(int id) => _avatarColors[id % _avatarColors.length];

  String _initial(AppUserItem user) {
    final name = user.name.trim();
    if (name.isEmpty) return '?';
    return name[0].toUpperCase();
  }

  AppUserItem? _userById(int id, List<AppUserItem> users) {
    for (final user in users) {
      if (user.id == id) return user;
    }
    return null;
  }

  void _toggleUser(int id) {
    setState(() {
      if (_selected.contains(id)) {
        if (widget.lockedMemberIds.contains(id)) return;
        _selected.remove(id);
        return;
      }
      if (widget.maxSelections == 1) {
        _selected
          ..clear()
          ..add(id);
      } else {
        _selected.add(id);
      }
    });
  }

  bool get _canSelectAll => widget.maxSelections != 1;

  bool _allEmployeesSelected(List<AppUserItem> allUsers) {
    if (allUsers.isEmpty) return false;
    return allUsers.every((user) => _selected.contains(user.id));
  }

  bool? _selectAllCheckboxValue(List<AppUserItem> allUsers) {
    if (allUsers.isEmpty) return false;
    var selectedCount = 0;
    for (final user in allUsers) {
      if (_selected.contains(user.id)) selectedCount++;
    }
    if (selectedCount == 0) return false;
    if (selectedCount == allUsers.length) return true;
    return null;
  }

  void _toggleSelectAll(List<AppUserItem> allUsers) {
    if (allUsers.isEmpty) return;
    setState(() {
      if (_allEmployeesSelected(allUsers)) {
        _selected.removeWhere((id) => !widget.lockedMemberIds.contains(id));
      } else {
        for (final user in allUsers) {
          _selected.add(user.id);
        }
      }
    });
  }

  InputDecoration _searchDecoration(AppColors colors) {
    final radius = BorderRadius.circular(8);
    final border = BorderSide(color: colors.inputBorder, width: 0.5);
    final focused = BorderSide(color: colors.inputBorderFocused, width: 1);

    return InputDecoration(
      hintText: 'Search',
      hintStyle: TextStyle(color: colors.textHint),
      prefixIcon: Icon(Icons.search_rounded, color: colors.primary),
      filled: true,
      fillColor: colors.inputFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      border: OutlineInputBorder(borderRadius: radius, borderSide: border),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: border),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: focused),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final allUsers = _activeUsersUnique();
    final filtered = _filteredUsers(allUsers);
    final selectedUsers =
        _selected.map((id) => _userById(id, allUsers)).whereType<AppUserItem>().toList()
          ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _popWithSelection();
      },
      child: Scaffold(
        backgroundColor: colors.scaffoldBackground,
        appBar: widget.asBottomSheet
            ? null
            : AppBar(
                backgroundColor: colors.scaffoldBackground,
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: AppBackButton(color: colors.primary, onPressed: _popWithSelection),
                title: Text(
                  widget.appBarTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.appBarForeground,
                    fontWeight: FontWeight.w500,
                    fontSize: 18,
                  ),
                ),
                centerTitle: false,
                actions: [_addButton(colors)],
              ),
        body: widget.asBottomSheet
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: colors.divider,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _popWithSelection,
                          icon: Icon(Icons.close_rounded, color: colors.primary),
                        ),
                        Expanded(
                          child: Text(
                            widget.appBarTitle,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.appBarForeground,
                              fontWeight: FontWeight.w500,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        _addButton(colors),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _buildMemberBody(theme, colors, allUsers, filtered, selectedUsers),
                  ),
                ],
              )
            : _buildMemberBody(theme, colors, allUsers, filtered, selectedUsers),
      ),
    );
  }

  Widget _buildMemberBody(
    ThemeData theme,
    AppColors colors,
    List<AppUserItem> allUsers,
    List<AppUserItem> filtered,
    List<AppUserItem> selectedUsers,
  ) {
    return _appController.usersLoading && allUsers.isEmpty
        ? const AppLoader(fill: true)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: SizedBox(
                  height: 54,
                  child: AppTextFormField(
                    controller: _searchController,
                    style: TextStyle(fontSize: 16, color: colors.textPrimary),
                    cursorColor: colors.primary,
                    decoration: _searchDecoration(colors),
                  ),
                ),
              ),
              if (selectedUsers.isNotEmpty)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                    itemCount: selectedUsers.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final user = selectedUsers[index];
                      return _MemberChip(
                        user: user,
                        avatarColor: _avatarColor(user.id),
                        initial: _initial(user),
                        onRemove: widget.lockedMemberIds.contains(user.id)
                            ? null
                            : () => setState(() => _selected.remove(user.id)),
                      );
                    },
                  ),
                ),
              if (_appController.usersError != null && allUsers.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.errorSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colors.border, width: 0.5),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            _appController.usersError!,
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
                          ),
                        ),
                        TextButton(
                          onPressed: _appController.loadUsers,
                          style: TextButton.styleFrom(foregroundColor: colors.primary),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'People',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.textPrimary,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Select users to add',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_canSelectAll)
                      InkWell(
                        onTap: allUsers.isEmpty ? null : () => _toggleSelectAll(allUsers),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _allEmployeesSelected(allUsers) ? 'Deselect All' : 'Select All',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: colors.primary,
                                ),
                              ),
                              Checkbox(
                                tristate: true,
                                value: _selectAllCheckboxValue(allUsers),
                                activeColor: colors.primary,
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                onChanged: allUsers.isEmpty
                                    ? null
                                    : (_) => _toggleSelectAll(allUsers),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          allUsers.isEmpty ? 'No users available' : 'No matches found',
                          style: theme.textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colors.border, width: 0.5),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ListView.separated(
                              padding: EdgeInsets.zero,
                              itemCount: filtered.length,
                              separatorBuilder: (context, index) =>
                                  Divider(height: 1, thickness: 1, color: colors.divider),
                              itemBuilder: (context, index) {
                                final user = filtered[index];
                                final isSelected = _selected.contains(user.id);
                                final isLocked = widget.lockedMemberIds.contains(user.id);
                                final displayName = user.name.isEmpty ? user.email : user.name;
                                return Material(
                                  color: isSelected
                                      ? colors.chipBackgroundAlt.withValues(alpha: 0.55)
                                      : Colors.transparent,
                                  child: InkWell(
                                    onTap: isLocked && isSelected
                                        ? null
                                        : () => _toggleUser(user.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            height: 36,
                                            width: 36,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: _avatarColor(user.id),
                                            ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              _initial(user),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  displayName,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w500,
                                                    fontSize: 16,
                                                    color: colors.textPrimary,
                                                  ),
                                                ),
                                                if (user.name.isNotEmpty && user.email.isNotEmpty)
                                                  Text(
                                                    user.email,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: colors.textSecondary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          if (isLocked && isSelected)
                                            Padding(
                                              padding: const EdgeInsets.only(right: 4),
                                              child: Icon(
                                                Icons.lock_rounded,
                                                color: colors.iconMuted,
                                                size: 20,
                                              ),
                                            ),
                                          Checkbox(
                                            value: isSelected,
                                            activeColor: colors.primary,
                                            visualDensity: VisualDensity.compact,
                                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            onChanged: isLocked && isSelected
                                                ? null
                                                : (_) => _toggleUser(user.id),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({
    required this.user,
    required this.avatarColor,
    required this.initial,
    this.onRemove,
  });

  final AppUserItem user;
  final Color avatarColor;
  final String initial;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final label = user.name.isEmpty ? user.email : user.name;

    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 4, 6),
      decoration: BoxDecoration(
        color: colors.surfaceVariant,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: avatarColor,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (onRemove != null)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onRemove,
                borderRadius: BorderRadius.circular(999),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.close_rounded, size: 18, color: colors.textSecondary),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
