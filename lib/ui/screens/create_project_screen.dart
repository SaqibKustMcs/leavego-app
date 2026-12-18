import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/projects_response.dart';
import 'package:leavego_app/ui/screens/select_project_members_screen.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';
import 'package:leavego_app/ui/widgets/app_text_field.dart';
import 'package:leavego_app/ui/widgets/share_with_row.dart';

class CreateProjectScreen extends StatefulWidget {
  const CreateProjectScreen({super.key, this.project});

  final ProjectItem? project;

  @override
  State<CreateProjectScreen> createState() => _CreateProjectScreenState();
}

class _CreateProjectScreenState extends State<CreateProjectScreen> {
  static const double _fieldHeight = 54;
  static const double _fieldRadius = 8;
  static const double _fieldBorderWidth = 0.5;
  static const String _calendarIcon = 'assets/images/calendar-range.png';

  late final AppController _appController;
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _startDateController = TextEditingController();
  final _dueDateController = TextEditingController();

  String _selectedStatus = 'active';
  final Set<int> _selectedMemberIds = <int>{};

  static const _statuses = <String>['active', 'on_hold', 'completed', 'cancelled'];

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _appController.addListener(_onUpdate);
    _appController.loadUsers();
    if (_appController.meData == null) {
      _appController.loadMe();
    }
    _prefillFromProject();
    _ensureProjectCreatorInMembers();
  }

  /// Project creator must stay a member (create: current user; edit: original creator).
  int? get _lockedProjectCreatorId {
    if (_isEditing) {
      final creatorId = widget.project?.creator?.id;
      if (creatorId != null && creatorId > 0) return creatorId;
      final legacy = int.tryParse(widget.project?.createdBy ?? '');
      if (legacy != null && legacy > 0) return legacy;
    }
    final meId = _appController.meData?.id;
    if (meId != null && meId > 0) return meId;
    return null;
  }

  Set<int> get _lockedProjectCreatorIds {
    final id = _lockedProjectCreatorId;
    if (id == null) return const <int>{};
    return <int>{id};
  }

  void _ensureProjectCreatorInMembers() {
    final id = _lockedProjectCreatorId;
    if (id != null) _selectedMemberIds.add(id);
  }

  void _prefillFromProject() {
    final project = widget.project;
    if (project == null) return;

    _nameController.text = project.name;
    _descriptionController.text = project.description;
    _startDateController.text = _toYmd(project.startDate);
    _dueDateController.text = _toYmd(project.dueDate);
    final status = project.status.trim().toLowerCase();
    if (_statuses.contains(status)) {
      _selectedStatus = status;
    }
    _selectedMemberIds
      ..clear()
      ..addAll(project.members.map((m) => m.id));
    _ensureProjectCreatorInMembers();
  }

  String _toYmd(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    try {
      final normalized = raw.contains(' ') ? raw.replaceFirst(' ', 'T') : raw;
      final date = DateTime.parse(normalized).toLocal();
      return '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw.length >= 10 ? raw.substring(0, 10) : raw;
    }
  }

  void _onUpdate() {
    if (!mounted) return;
    _ensureProjectCreatorInMembers();
    setState(() {});
  }

  @override
  void dispose() {
    _appController.removeListener(_onUpdate);
    _nameController.dispose();
    _descriptionController.dispose();
    _startDateController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  InputDecoration _fieldDecoration(
    AppColors colors, {
    String? hint,
    String? label,
    Widget? suffixIcon,
  }) {
    final borderRadius = BorderRadius.circular(_fieldRadius);
    final border = BorderSide(color: colors.inputBorder, width: _fieldBorderWidth);
    final focusedBorder = BorderSide(color: colors.inputBorderFocused, width: 1);
    final labelStyle = TextStyle(
      color: colors.textSecondary,
      fontWeight: FontWeight.w500,
      fontSize: 14,
    );

    return InputDecoration(
      hintText: hint,
      labelText: label,
      hintStyle: TextStyle(color: colors.textHint, fontWeight: FontWeight.w400),
      labelStyle: labelStyle,
      floatingLabelStyle: labelStyle,
      filled: true,
      fillColor: colors.inputFill,
      isDense: true,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: borderRadius, borderSide: border),
      enabledBorder: OutlineInputBorder(borderRadius: borderRadius, borderSide: border),
      focusedBorder: OutlineInputBorder(borderRadius: borderRadius, borderSide: focusedBorder),
      disabledBorder: OutlineInputBorder(borderRadius: borderRadius, borderSide: border),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    );
  }

  Widget _singleLineField({required Widget child}) {
    return SizedBox(height: _fieldHeight, child: child);
  }

  Widget _calendarSuffix(BuildContext context, AppColors colors, {required VoidCallback onPressed}) {
    final image = Image.asset(_calendarIcon, width: 22, height: 22, fit: BoxFit.contain);
    final icon = Theme.of(context).brightness == Brightness.dark
        ? ColorFiltered(
            colorFilter: ColorFilter.mode(colors.iconMuted, BlendMode.srcIn),
            child: image,
          )
        : image;
    return IconButton(onPressed: onPressed, icon: icon);
  }

  Future<void> _pickDate({required TextEditingController controller, DateTime? firstDate}) async {
    final now = DateTime.now();
    final current = _tryParseDate(controller.text) ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(firstDate ?? DateTime(now.year - 1))
          ? (firstDate ?? now)
          : current,
      firstDate: firstDate ?? DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    controller.text =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
  }

  DateTime? _tryParseDate(String raw) {
    if (raw.trim().isEmpty) return null;
    try {
      return DateTime.parse(raw.trim());
    } catch (_) {
      return null;
    }
  }

  String _toLabel(String raw) {
    if (raw.trim().isEmpty) return '-';
    return raw
        .split('_')
        .map(
          (part) =>
              part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}',
        )
        .join(' ');
  }

  Future<void> _openMembersPicker() async {
    if (_appController.usersLoading) return;
    if (_appController.usersError != null) {
      await _appController.loadUsers();
      if (!mounted) return;
    }

    _ensureProjectCreatorInMembers();
    final selected = Set<int>.from(_selectedMemberIds);
    final result = await Navigator.of(context).push<Set<int>>(
      MaterialPageRoute(
        builder: (_) => SelectProjectMembersScreen(
          initiallySelected: selected,
          lockedMemberIds: _lockedProjectCreatorIds,
        ),
      ),
    );

    if (result == null || !mounted) return;
    setState(() {
      _selectedMemberIds
        ..clear()
        ..addAll(result)
        ..addAll(_lockedProjectCreatorIds);
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) return;

    _ensureProjectCreatorInMembers();

    if (_selectedMemberIds.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select at least one member')));
      return;
    }

    final startDate = _tryParseDate(_startDateController.text.trim());
    final dueDate = _tryParseDate(_dueDateController.text.trim());
    if (startDate != null && dueDate != null && dueDate.isBefore(startDate)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('End date must be same as or after start date')));
      return;
    }

    final description = _descriptionController.text.trim();

    final Map<String, dynamic>? response;
    if (_isEditing) {
      response = await _appController.updateProject(
        projectId: widget.project!.id,
        name: _nameController.text.trim(),
        description: description,
        status: _selectedStatus,
        startDate: _startDateController.text.trim(),
        dueDate: _dueDateController.text.trim(),
        memberIds: _selectedMemberIds.toList()..sort(),
      );
    } else {
      response = await _appController.createProject(
        name: _nameController.text.trim(),
        description: description,
        status: _selectedStatus,
        startDate: _startDateController.text.trim(),
        dueDate: _dueDateController.text.trim(),
        memberIds: _selectedMemberIds.toList()..sort(),
      );
    }

    if (!mounted) return;
    if (response != null) {
      final fallback = _isEditing ? 'Project updated successfully' : 'Project created successfully';
      final message = (response['message'] ?? fallback).toString();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Navigator.of(context).pop(true);
      return;
    }

    final error = _isEditing
        ? (_appController.updateProjectError ?? 'Failed to update project')
        : (_appController.createProjectError ?? 'Failed to create project');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final fieldStyle = TextStyle(fontSize: 16, color: colors.textPrimary, height: 1.2);
    final users = _appController.users.where((user) => user.isActive).toList();
    final usersLoading = _appController.usersLoading;
    final usersError = _appController.usersError;
    final submitting = _isEditing
        ? _appController.updateProjectLoading
        : _appController.createProjectLoading;
    final selectedUsers = users.where((u) => _selectedMemberIds.contains(u.id)).toList();

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(color: colors.primary),
        title: Text(
          _isEditing ? 'Edit Project' : 'Create Project',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                _isEditing ? 'Update Project' : 'New Project',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: colors.textPrimary,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 20),
              _singleLineField(
                child: AppTextFormField(
                  controller: _nameController,
                  style: fieldStyle,
                  cursorColor: colors.primary,
                  decoration: _fieldDecoration(colors, hint: 'Project Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter project name';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              _singleLineField(
                child: AppTextFormField(
                  controller: _startDateController,
                  readOnly: true,
                  style: fieldStyle,
                  cursorColor: colors.primary,
                  decoration: _fieldDecoration(
                    colors,
                    hint: 'Start Date',
                    suffixIcon: _calendarSuffix(
                      context,
                      colors,
                      onPressed: () => _pickDate(controller: _startDateController),
                    ),
                  ),
                  onTap: () => _pickDate(controller: _startDateController),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select start date';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              _singleLineField(
                child: AppTextFormField(
                  controller: _dueDateController,
                  readOnly: true,
                  style: fieldStyle,
                  cursorColor: colors.primary,
                  decoration: _fieldDecoration(
                    colors,
                    hint: 'End Date',
                    suffixIcon: _calendarSuffix(
                      context,
                      colors,
                      onPressed: () => _pickDate(
                        controller: _dueDateController,
                        firstDate: _tryParseDate(_startDateController.text.trim()),
                      ),
                    ),
                  ),
                  onTap: () => _pickDate(
                    controller: _dueDateController,
                    firstDate: _tryParseDate(_startDateController.text.trim()),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please select end date';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 20),
              _singleLineField(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedStatus,
                  isExpanded: true,
                  dropdownColor: colors.surface,
                  icon: Icon(Icons.keyboard_arrow_down_rounded, color: colors.primary),
                  style: fieldStyle,
                  decoration: _fieldDecoration(colors, label: 'Status'),
                  items: _statuses
                      .map(
                        (status) => DropdownMenuItem<String>(
                          value: status,
                          child: Text(
                            _toLabel(status),
                            style: TextStyle(fontSize: 16, color: colors.textPrimary),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _selectedStatus = value);
                  },
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Members',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Select users to add',
                style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              if (usersError != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: colors.errorSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: colors.border, width: 0.5),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          usersError,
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
              ShareWithRow(
                label: 'Members',
                usersLoading: usersLoading,
                usersAvailable: users.isNotEmpty,
                selectedUsers: selectedUsers,
                onTap: usersLoading || users.isEmpty ? null : _openMembersPicker,
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 54,
                width: double.infinity,
                child: FilledButton(
                  onPressed: submitting || usersLoading || users.isEmpty ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.textOnPrimary,
                    disabledBackgroundColor: colors.primary.withValues(alpha: 0.45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_fieldRadius),
                    ),
                    elevation: 0,
                  ),
                  child: submitting
                      ? AppButtonLoader(color: colors.textOnPrimary, size: 22)
                      : Text(
                          _isEditing ? 'Update Project' : 'Create Project',
                          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
