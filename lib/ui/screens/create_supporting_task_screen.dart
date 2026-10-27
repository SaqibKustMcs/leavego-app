import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/tasks_response.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';

class CreateSupportingTaskScreen extends StatefulWidget {
  const CreateSupportingTaskScreen({super.key, required this.task});

  final TaskItem task;

  @override
  State<CreateSupportingTaskScreen> createState() =>
      _CreateSupportingTaskScreenState();
}

class _CreateSupportingTaskScreenState extends State<CreateSupportingTaskScreen> {
  late final AppController _appController;
  final _timelineNoteController = TextEditingController();

  String? _selectedRequestedTo;

  final requestedToError = ''.obs;
  final timelineNoteError = ''.obs;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _appController.addListener(_onControllerUpdate);
    if (_appController.meData == null) {
      _appController.loadMe();
    }
    if (_appController.users.isEmpty) {
      _appController.loadUsers();
    }
    _selectedRequestedTo = widget.task.assignedTo;
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _appController.removeListener(_onControllerUpdate);
    _timelineNoteController.dispose();
    super.dispose();
  }

  void _clearErrors() {
    requestedToError.value = '';
    timelineNoteError.value = '';
  }

  Future<void> _submit() async {
    _clearErrors();
    var isValid = true;

    if (_selectedRequestedTo == null || _selectedRequestedTo!.isEmpty) {
      requestedToError.value = 'Please select requested user';
      isValid = false;
    }

    if (_timelineNoteController.text.trim().isEmpty) {
      timelineNoteError.value = 'Please enter timeline note';
      isValid = false;
    }

    if (!isValid) return;

    final response = await _appController.createSupportingTask(
      taskId: widget.task.id.toString(),
      requestedTo: _selectedRequestedTo!,
      timelineNote: _timelineNoteController.text.trim(),
    );

    if (!mounted) return;

    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : 'Supporting task created successfully',
          ),
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }

    if (_appController.createSupportingTaskError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_appController.createSupportingTaskError!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentUserId = _appController.meData?.id.toString();
    final users = _appController.users
        .where(
          (user) => user.isActive && user.id.toString() != currentUserId,
        )
        .toList();

    if (_selectedRequestedTo != null &&
        !users.any((user) => user.id.toString() == _selectedRequestedTo)) {
      _selectedRequestedTo = null;
    }

    final colors = AppColors.of(context);
    final fieldStyle = TextStyle(color: colors.textPrimary, fontSize: 14);

    InputDecoration fieldDec({required String label, String? hint, String? error}) {
      return InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: error,
        filled: true,
        fillColor: colors.inputFill,
        labelStyle: TextStyle(color: colors.textSecondary),
        hintStyle: TextStyle(color: colors.textHint),
      );
    }

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Create Supporting Task',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: AppBackButton(color: colors.primary),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: colors.border, width: 0.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Support Request',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Create a supporting task request for this task.',
                    style: theme.textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  _ReadOnlyInfo(
                    label: 'Parent Task',
                    value: widget.task.title,
                  ),
                  const SizedBox(height: 12),
                  _ReadOnlyInfo(
                    label: 'Task ID',
                    value: '#${widget.task.id}',
                  ),
                  if (_appController.usersLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: AppLoader(size: 24),
                    ),
                  const SizedBox(height: 12),
                  Obx(
                    () => DropdownButtonFormField<String>(
                      value: _selectedRequestedTo,
                      dropdownColor: colors.surface,
                      style: fieldStyle,
                      items: users
                          .map(
                            (user) => DropdownMenuItem<String>(
                              value: user.id.toString(),
                              child: Text('${user.name} • ${user.role}', style: fieldStyle),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedRequestedTo = value);
                        requestedToError.value = '';
                      },
                      decoration: fieldDec(
                        label: 'Requested To',
                        error: requestedToError.value.isEmpty ? null : requestedToError.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => TextField(
                      controller: _timelineNoteController,
                      maxLines: 4,
                      onChanged: (_) => timelineNoteError.value = '',
                      style: fieldStyle,
                      cursorColor: colors.primary,
                      decoration: fieldDec(
                        label: 'Timeline Note',
                        hint: 'Need support by tomorrow noon',
                        error: timelineNoteError.value.isEmpty ? null : timelineNoteError.value,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: _appController.createSupportingTaskLoading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.textOnPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                        ),
                      ),
                      child: _appController.createSupportingTaskLoading
                          ? AppButtonLoader(color: colors.textOnPrimary, size: 22)
                          : const Text('Create Supporting Task'),
                    ),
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

class _ReadOnlyInfo extends StatelessWidget {
  const _ReadOnlyInfo({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.chipBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
