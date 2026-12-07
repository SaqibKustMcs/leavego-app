import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/task_detail_response.dart';
import 'package:leavego_app/models/tasks_response.dart';
import 'package:leavego_app/ui/screens/edit_task_screen.dart';
import 'package:leavego_app/ui/screens/task_activity_log_screen.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';
import 'package:leavego_app/ui/widgets/app_text_field.dart';
import 'package:leavego_app/ui/widgets/app_scroll_collapse_fab.dart';
import 'package:leavego_app/services/authenticated_download_service.dart';
import 'package:leavego_app/services/session_storage.dart';
import 'package:leavego_app/utils/task_datetime_format.dart';

class TaskDetailScreen extends StatefulWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  static const String _iconAssignedTo = 'assets/images/task_assigned_to.webp';
  static const String _iconAssignedBy = 'assets/images/assigend_by.webp';
  static const String _iconStartDate = 'assets/images/start_date_task.webp';
  static const String _iconDueDate = 'assets/images/due_date_task.webp';
  static const String _iconDownload = 'assets/images/bx-download.webp';
  static const String _iconGallery = 'assets/images/images-galary.webp';
  static const String _iconPriorityFlag = 'assets/images/priority_flag.webp';
  late final AppController _appController;
  late final ScrollCollapseFabController _fabScrollController;
  late Future<TaskDetailData?> _future;
  String? _selectedStatus;

  /// The task creator may also call the task off.
  static const _creatorStatusOptions = <String>['in_progress', 'completed', 'cancelled'];

  static const _assigneeStatusOptions = <String>['in_progress', 'completed'];

  @override
  void initState() {
    super.initState();
    _fabScrollController = ScrollCollapseFabController();
    _appController = Get.find<AppController>();
    if (_appController.meData == null) {
      _appController.loadMe();
    }
    _future = _appController.loadTaskDetail(taskId: widget.taskId);
    _appController.addListener(_onControllerUpdate);
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _appController.removeListener(_onControllerUpdate);
    _fabScrollController.dispose();
    super.dispose();
  }

  void _reloadDetail() {
    setState(() {
      _selectedStatus = null;
      _future = _appController.loadTaskDetail(taskId: widget.taskId);
    });
  }

  String _assigneeDisplayName(TaskItem task) {
    if (task.assignments.length == 1) {
      final user = task.assignments.first.user;
      if (user != null && user.name.isNotEmpty) return user.name;
    }
    return task.assignee?.name ?? '-';
  }

  /// True when the signed-in user created this task (`creator`, else legacy `assigned_by`).
  bool _isTaskCreator(TaskItem task, int? meId) {
    if (meId == null || meId <= 0) return false;
    final creatorId = task.creator?.id ?? 0;
    if (creatorId > 0) return creatorId == meId;
    final assignedBy = int.tryParse(task.assignedBy ?? '') ?? 0;
    return assignedBy > 0 && assignedBy == meId;
  }

  String _preferredStatusForUser(TaskItem task, {required bool isAssignee}) {
    if (isAssignee && task.myAssignment != null && task.myAssignment!.status.trim().isNotEmpty) {
      return task.myAssignment!.status;
    }
    return task.status;
  }

  String? _toAbsoluteUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final value = raw.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    const origin = 'https://taskbulls.devbay.ai';
    if (value.startsWith('/')) return '$origin$value';
    return '$origin/$value';
  }

  Future<void> _openTaskLink(String link) async {
    final url = _toAbsoluteUrl(link);
    if (url == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid link')));
      return;
    }
    final uri = Uri.tryParse(url);
    if (uri == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid link')));
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open link')));
    }
  }

  String? _attachmentAbsoluteUrl(TaskAttachmentItem attachment) {
    final url = _toAbsoluteUrl(attachment.fileUrl);
    if (url == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Attachment URL not found')));
      }
      return null;
    }
    return url;
  }

  Future<void> _withAttachmentLoader(Future<void> Function() action) async {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AppLoader(size: 64, fill: true),
    );
    try {
      await action();
    } finally {
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  Future<void> _openAttachment(TaskAttachmentItem attachment) async {
    final url = _attachmentAbsoluteUrl(attachment);
    if (url == null) return;

    await _withAttachmentLoader(() async {
      final token = await SessionStorage.readToken();
      final service = const AuthenticatedDownloadService();
      var opened = false;

      if (token != null && token.trim().isNotEmpty && mounted) {
        opened = await service.openAttachment(
          url: url,
          token: token,
          fileNameHint: attachment.fileName,
          context: context,
        );
      }

      if (!opened) {
        final uri = Uri.tryParse(url);
        if (uri != null) {
          opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      }

      if (!opened && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not open attachment')));
      }
    });
  }

  Future<void> _downloadAttachment(TaskAttachmentItem attachment) async {
    final url = _attachmentAbsoluteUrl(attachment);
    if (url == null) return;

    await _withAttachmentLoader(() async {
      final token = await SessionStorage.readToken();
      if (token == null || token.trim().isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Please sign in to download attachments')));
        return;
      }

      final service = const AuthenticatedDownloadService();
      final result = await service.saveAttachmentToDevice(
        url: url,
        token: token,
        fileNameHint: attachment.fileName,
      );

      if (!mounted) return;
      if (result == null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Could not download attachment')));
        return;
      }

      final message = result.savedToGallery
          ? 'Download Successfully'
          : 'Saved to Downloads: ${result.fileName}';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    });
  }

  Future<void> _updateStatus(String fallbackStatus) async {
    final toSubmit = (_selectedStatus ?? fallbackStatus).trim();
    if (toSubmit.isEmpty) return;

    final response = await _appController.updateTaskStatus(taskId: widget.taskId, status: toSubmit);

    if (!mounted) return;

    if (response != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty ? response.message : 'Task status updated successfully',
          ),
        ),
      );
      _reloadDetail();
      return;
    }

    if (_appController.updateTaskStatusError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_appController.updateTaskStatusError!)));
    }
  }

  Future<void> _showAddCommentSheet() async {
    final sheetColors = AppColors.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: sheetColors.scaffoldBackground,
      barrierColor: sheetColors.overlayScrim,
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 0.5, color: sheetColors.borderStrong),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) => _AddTaskCommentSheet(
        taskId: widget.taskId,
        onPosted: () {
          if (!mounted) return;
          _reloadDetail();
        },
      ),
    );
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    try {
      final date = DateTime.parse(raw).toLocal();
      const months = <String>[
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return raw;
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

  String _priorityLabel(String priority) {
    final value = priority.trim().toLowerCase();
    if (value == 'medium' || value == 'low' || value == 'normal') return 'Normal';
    return _toLabel(priority);
  }

  Color _priorityColor(AppColors colors, String priority) {
    switch (priority.trim().toLowerCase()) {
      case 'critical':
      case 'urgent':
      case 'high':
        return colors.priorityHigh;
      default:
        return colors.priorityNormal;
    }
  }

  ({Color background, Color foreground}) _statusChipStyle(AppColors colors, String status) {
    switch (status.trim().toLowerCase()) {
      case 'completed':
        return (
          background: colors.statusApprovedBackground,
          foreground: colors.statusApprovedForeground,
        );
      case 'in_progress':
        return (
          background: colors.statusInProgressBackground,
          foreground: colors.statusInProgressForeground,
        );
      case 'assigned':
        return (
          background: colors.statusAssignedBackground,
          foreground: colors.statusAssignedForeground,
        );
      case 'cancelled':
        return (background: colors.errorSurface, foreground: colors.error);
      default:
        return (background: colors.surfaceVariant, foreground: colors.textSecondary);
    }
  }

  String _formatChipDate(String? dateRaw) {
    return TaskDateTimeFormat.formatDate(dateRaw);
  }

  Widget _tintedAssetIcon(BuildContext context, String asset, Color color, {double size = 16}) {
    final image = Image.asset(asset, width: size, height: size, fit: BoxFit.contain);
    if (Theme.of(context).brightness == Brightness.dark) {
      return ColorFiltered(colorFilter: ColorFilter.mode(color, BlendMode.srcIn), child: image);
    }
    return Image.asset(asset, width: size, height: size, fit: BoxFit.contain, color: color);
  }

  String _formatTimelineDate(String? dateRaw, String? timeRaw) {
    final formatted = TaskDateTimeFormat.formatDateTime(date: dateRaw, time: timeRaw);
    if (formatted == '-') return '-';
    final parsed = _tryParseDisplayDateTime(formatted);
    if (parsed == null) return formatted;
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final day = parsed.day.toString().padLeft(2, '0');
    final month = months[parsed.month - 1];
    final year = parsed.year;
    final hasTime =
        formatted.contains(':') && (formatted.contains('AM') || formatted.contains('PM'));
    if (hasTime) {
      final hour12 = parsed.hour == 0 ? 12 : (parsed.hour > 12 ? parsed.hour - 12 : parsed.hour);
      final minute = parsed.minute.toString().padLeft(2, '0');
      final period = parsed.hour >= 12 ? 'PM' : 'AM';
      return '$day $month, $year, ${hour12.toString().padLeft(2, '0')}:$minute $period';
    }
    return '$day $month, $year';
  }

  DateTime? _tryParseDisplayDateTime(String raw) {
    final amPmMatch = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})\s+(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(raw.trim());
    if (amPmMatch != null) {
      final year = int.parse(amPmMatch.group(1)!);
      final month = int.parse(amPmMatch.group(2)!);
      final day = int.parse(amPmMatch.group(3)!);
      var hour = int.parse(amPmMatch.group(4)!);
      final minute = int.parse(amPmMatch.group(5)!);
      final period = amPmMatch.group(6)!.toUpperCase();
      if (period == 'AM') {
        if (hour == 12) hour = 0;
      } else if (hour != 12) {
        hour += 12;
      }
      return DateTime(year, month, day, hour, minute);
    }
    try {
      return DateTime.parse(raw.contains(' ') ? raw.replaceFirst(' ', 'T') : raw).toLocal();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      floatingActionButton: ListenableBuilder(
        listenable: _fabScrollController,
        builder: (context, _) => AppScrollCollapseFab(
          label: 'Add Comment',
          collapsed: _fabScrollController.collapsed,
          onPressed: _showAddCommentSheet,
          backgroundColor: colors.fabBackground,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: SafeArea(
        child: AppFabScrollListener(
          controller: _fabScrollController,
          child: FutureBuilder<TaskDetailData?>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const AppLoader(fill: true);
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      snapshot.error.toString().replaceFirst('Exception: ', ''),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
                );
              }

              final detail = snapshot.data;
              if (detail == null) {
                return Center(
                  child: Text(
                    'Task detail not found.',
                    style: TextStyle(color: colors.textSecondary),
                  ),
                );
              }

              final task = detail.task;
              final meId = _appController.meData?.id;
              final isCreator = _isTaskCreator(task, meId);
              final canEditTask = isCreator;
              final isAssignee = meId != null && task.isAssignedToUserId(meId);
              final hasMultipleAssignees = task.assignments.length > 1;

              // Creator updates overall task status; assignees update their assignment via /status.
              final statusOptions = isCreator
                  ? _creatorStatusOptions
                  : (isAssignee ? _assigneeStatusOptions : const <String>[]);

              final preferredStatus = _preferredStatusForUser(task, isAssignee: isAssignee);
              final effectiveStatus = _selectedStatus ?? preferredStatus;

              final statusStyle = _statusChipStyle(colors, task.status);
              final priorityColor = _priorityColor(colors, task.priority);
              final chipDate = _formatChipDate(task.completionDate ?? task.dueDate);

              return ListView(
                addAutomaticKeepAlives: true,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
                children: [
                  Row(
                    children: [
                      AppBackButton(color: colors.primary),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          'Task Detail',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: colors.appBarForeground,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      if (canEditTask)
                        IconButton(
                          onPressed: () async {
                            final updated = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(builder: (_) => EditTaskScreen(task: task)),
                            );
                            if (updated == true) {
                              _reloadDetail();
                            }
                          },
                          icon: Icon(Icons.edit_outlined, color: colors.primary),
                          tooltip: 'Edit task',
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    task.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _MetaChip(
                        border: colors.border,
                        label: _toLabel(task.status),
                        background: statusStyle.background,
                        foreground: statusStyle.foreground,
                        leading: Icon(
                          task.status.toLowerCase() == 'completed'
                              ? Icons.check_circle_outline
                              : Icons.radio_button_unchecked,
                          size: 16,
                          color: statusStyle.foreground,
                        ),
                      ),
                      _MetaChip(
                        label: chipDate,
                        background: colors.surface,
                        foreground: colors.textPrimary,
                        border: colors.border,
                        leading: _tintedAssetIcon(context, _iconDueDate, colors.iconMuted),
                      ),
                      _MetaChip(
                        label: _priorityLabel(task.priority),
                        background: colors.surface,
                        foreground: priorityColor,
                        border: colors.border,
                        leading: ColorFiltered(
                          colorFilter: ColorFilter.mode(priorityColor, BlendMode.srcIn),
                          child: Image.asset(
                            _iconPriorityFlag,
                            width: 16,
                            height: 16,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // _DetailSection(
                  //   title: 'Supporting Task',
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         'Create a support request for this task when you need help from another team member.',
                  //         style: theme.textTheme.bodySmall?.copyWith(
                  //           color: const Color(0xFF6A778B),
                  //           height: 1.4,
                  //         ),
                  //       ),
                  //       const SizedBox(height: 12),
                  //       if (canCreateSupportingTask) ...[
                  //         OutlinedButton.icon(
                  //           onPressed: () async {
                  //             final created = await Navigator.of(context).push<bool>(
                  //               MaterialPageRoute(
                  //                 builder: (_) => CreateSupportingTaskScreen(task: task),
                  //               ),
                  //             );
                  //             if (created == true) {
                  //               _reloadDetail();
                  //             }
                  //           },
                  //           icon: const Icon(Icons.support_agent_rounded),
                  //           label: const Text('Create Supporting Task'),
                  //         ),
                  //         const SizedBox(height: 10),
                  //       ] else
                  //         Text(
                  //           'Only the assigned user can create a supporting task for this item.',
                  //           style: theme.textTheme.bodySmall?.copyWith(
                  //             color: const Color(0xFF6A778B),
                  //             fontWeight: FontWeight.w600,
                  //           ),
                  //         ),
                  //       OutlinedButton.icon(
                  //         onPressed: () {
                  //           Navigator.of(
                  //             context,
                  //           ).push(MaterialPageRoute(builder: (_) => const SupportingTasksScreen()));
                  //         },
                  //         icon: const Icon(Icons.list_alt_rounded),
                  //         label: const Text('View Supporting Tasks'),
                  //       ),
                  //     ],
                  //   ),
                  // ),
                  // const SizedBox(height: 12),
                  _InfoCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _DetailRow(
                          iconAsset: _iconAssignedBy,
                          label: 'Task Assign by:',
                          value: task.creator?.name ?? '-',
                        ),
                        const SizedBox(height: 14),
                        if (hasMultipleAssignees) ...[
                          Row(
                            children: [
                              _tintedAssetIcon(
                                context,
                                _iconAssignedTo,
                                colors.iconMuted,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Assigned users',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ...task.assignments.map(
                            (assignment) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _AssignmentAssigneeRow(
                                assignment: assignment,
                                isCurrentUser: meId != null && assignment.userId == meId,
                                toLabel: _toLabel,
                                statusStyle: _statusChipStyle,
                              ),
                            ),
                          ),
                        ] else
                          _DetailRow(
                            iconAsset: _iconAssignedTo,
                            label: 'Task Assign to:',
                            value: _assigneeDisplayName(task),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoCard(
                    child: Column(
                      children: [
                        _DetailRow(
                          iconAsset: _iconStartDate,
                          label: 'Start Date & Time',
                          value: _formatTimelineDate(task.startDate, task.startTime),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          iconAsset: _iconDueDate,
                          label: 'Due Date & Time',
                          value: _formatTimelineDate(task.dueDate, task.dueTime),
                        ),
                        const SizedBox(height: 14),
                        _DetailRow(
                          iconAsset: _iconDueDate,
                          label: 'Completion Date',
                          value: task.completionDate == null
                              ? '-'
                              : _formatTimelineDate(task.completionDate, null),
                        ),
                      ],
                    ),
                  ),
                  if (statusOptions.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _InfoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (isAssignee && hasMultipleAssignees)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Text(
                                'Update your assignment status',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          DropdownButtonFormField<String>(
                            key: ValueKey<String>('status-$effectiveStatus-${task.updatedAt}'),
                            initialValue: statusOptions.contains(effectiveStatus)
                                ? effectiveStatus
                                : statusOptions.first,
                            dropdownColor: colors.surface,
                            style: TextStyle(color: colors.textPrimary, fontSize: 14),
                            items: statusOptions
                                .map(
                                  (status) => DropdownMenuItem<String>(
                                    value: status,
                                    child: Text(
                                      _toLabel(status),
                                      style: TextStyle(color: colors.textPrimary),
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) => setState(() => _selectedStatus = value),
                            decoration: InputDecoration(
                              labelText: isAssignee ? 'Your status' : 'Update status',
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed:
                                  _appController.updateTaskStatusLoading ||
                                      !statusOptions.contains(effectiveStatus)
                                  ? null
                                  : () => _updateStatus(effectiveStatus),
                              style: FilledButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.textOnPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _appController.updateTaskStatusLoading
                                  ? AppButtonLoader(color: colors.textOnPrimary, size: 22)
                                  : const Text('Update Status'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _SectionHeading(title: 'Attachments & links'),
                  const SizedBox(height: 10),
                  if (task.links.isEmpty && detail.attachments.isEmpty)
                    Text(
                      'No attachments or links.',
                      style: TextStyle(color: colors.textSecondary, fontSize: 14),
                    )
                  else ...[
                    if (task.links.isNotEmpty)
                      ...task.links.map(
                        (link) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _TaskLinkCard(link: link, onOpen: () => _openTaskLink(link)),
                        ),
                      ),
                    ...detail.attachments.map(
                      (attachment) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AttachmentCard(
                          attachment: attachment,
                          galleryIcon: _iconGallery,
                          downloadIcon: _iconDownload,
                          onOpen: () => _openAttachment(attachment),
                          onDownload: () => _downloadAttachment(attachment),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _SectionHeading(title: 'Details'),
                  const SizedBox(height: 10),
                  _InfoCard(
                    child: Text(
                      task.description.isEmpty ? '-' : task.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.5,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SectionHeading(title: 'Comments'),
                  const SizedBox(height: 10),
                  if (detail.comments.isEmpty)
                    Text(
                      'No comments yet.',
                      style: TextStyle(color: colors.textSecondary, fontSize: 14),
                    )
                  else
                    ...detail.comments.map(
                      (comment) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CommentCard(comment: comment, formatDate: _formatDate),
                      ),
                    ),
                  const SizedBox(height: 20),
                  Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TaskActivityLogScreen(taskId: widget.taskId),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: colors.border, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'Activity log',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            if (detail.activityLogs.isNotEmpty)
                              Text(
                                '${detail.activityLogs.length}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right_rounded, color: colors.primary),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AddTaskCommentSheet extends StatefulWidget {
  const _AddTaskCommentSheet({required this.taskId, required this.onPosted});

  final String taskId;
  final VoidCallback onPosted;

  @override
  State<_AddTaskCommentSheet> createState() => _AddTaskCommentSheetState();
}

class _AddTaskCommentSheetState extends State<_AddTaskCommentSheet> {
  late final AppController _appController;
  late final TextEditingController _controller;
  String _errorText = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  InputDecoration _commentDecoration(AppColors colors, ThemeData theme) {
    final radius = BorderRadius.circular(8);
    final border = BorderSide(color: colors.inputBorder, width: 0.5);
    final focused = BorderSide(color: colors.inputBorderFocused, width: 1);
    final error = BorderSide(color: theme.colorScheme.error, width: 1);

    return InputDecoration(
      hintText: 'Comment',
      hintStyle: TextStyle(color: colors.textHint, fontWeight: FontWeight.w400),
      errorText: _errorText.isEmpty ? null : _errorText,
      filled: true,
      fillColor: colors.inputFill,
      border: OutlineInputBorder(borderRadius: radius, borderSide: border),
      enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: border),
      focusedBorder: OutlineInputBorder(borderRadius: radius, borderSide: focused),
      errorBorder: OutlineInputBorder(borderRadius: radius, borderSide: error),
      focusedErrorBorder: OutlineInputBorder(borderRadius: radius, borderSide: error),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }

  Future<void> _submit() async {
    final comment = _controller.text.trim();
    if (comment.isEmpty) {
      setState(() => _errorText = 'Please enter a comment');
      return;
    }

    setState(() {
      _errorText = '';
      _isSubmitting = true;
    });

    final response = await _appController.addTaskComment(taskId: widget.taskId, comment: comment);

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    if (response != null) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty ? response.message : 'Comment added successfully',
          ),
        ),
      );
      widget.onPosted();
      return;
    }

    setState(() {
      _errorText = _appController.addTaskCommentError ?? 'Failed to add comment';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.paddingOf(context).bottom;

    return Material(
      color: colors.scaffoldBackground,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 10, 20, 20 + bottomInset + safeBottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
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
            const SizedBox(height: 16),
            Text(
              'Add Comment',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Share a quick progress update or note for this task.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 16),
            AppTextFormField(
              controller: _controller,
              maxLines: 4,
              minLines: 3,
              style: TextStyle(color: colors.textPrimary, fontSize: 15, height: 1.4),
              cursorColor: colors.primary,
              decoration: _commentDecoration(colors, theme),
              onChanged: (_) {
                if (_errorText.isNotEmpty) {
                  setState(() => _errorText = '');
                }
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 54,
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.textOnPrimary,
                  disabledBackgroundColor: colors.primary.withValues(alpha: 0.45),
                  disabledForegroundColor: colors.textOnPrimary.withValues(alpha: 0.7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                child: _isSubmitting
                    ? AppButtonLoader(color: colors.textOnPrimary, size: 22)
                    : const Text(
                        'Post Comment',
                        style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
        fontSize: 16,
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: child,
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.leading,
    this.border,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Widget? leading;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
        border: border != null ? Border.all(color: border!, width: 0.5) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          Text(
            label,
            style: TextStyle(color: foreground, fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _AssignmentAssigneeRow extends StatelessWidget {
  const _AssignmentAssigneeRow({
    required this.assignment,
    required this.isCurrentUser,
    required this.toLabel,
    required this.statusStyle,
  });

  final TaskAssignmentItem assignment;
  final bool isCurrentUser;
  final String Function(String) toLabel;
  final ({Color background, Color foreground}) Function(AppColors, String) statusStyle;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final name = assignment.user?.name.isNotEmpty == true
        ? assignment.user!.name
        : 'User #${assignment.userId}';
    final chip = statusStyle(colors, assignment.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isCurrentUser ? colors.chipBackground : colors.surfaceVariant,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isCurrentUser ? colors.primary.withValues(alpha: 0.35) : colors.border,
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: isCurrentUser ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                if (isCurrentUser)
                  Text(
                    'You',
                    style: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: chip.background,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              toLabel(assignment.status),
              style: TextStyle(color: chip.foreground, fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.iconAsset});

  final String label;
  final String value;
  final String? iconAsset;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget? iconWidget;
    if (iconAsset != null) {
      final icon = Image.asset(iconAsset!, width: 18, height: 18, fit: BoxFit.contain);
      iconWidget = isDark
          ? ColorFiltered(
              colorFilter: ColorFilter.mode(colors.iconMuted, BlendMode.srcIn),
              child: icon,
            )
          : Image.asset(
              iconAsset!,
              width: 18,
              height: 18,
              fit: BoxFit.contain,
              color: colors.iconMuted,
            );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (iconWidget != null) ...[iconWidget, const SizedBox(width: 8)],
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w400, fontSize: 16),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: colors.textSecondary,
              fontWeight: FontWeight.w400,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

class _TaskLinkCard extends StatelessWidget {
  const _TaskLinkCard({required this.link, required this.onOpen});

  final String link;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border, width: 0.5),
          ),
          child: Row(
            children: [
              Icon(Icons.link_rounded, size: 22, color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  link,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    color: colors.link,
                    height: 1.3,
                  ),
                ),
              ),
              Icon(Icons.open_in_new_rounded, size: 20, color: colors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

class _AttachmentCard extends StatelessWidget {
  const _AttachmentCard({
    required this.attachment,
    required this.galleryIcon,
    required this.downloadIcon,
    required this.onOpen,
    required this.onDownload,
  });

  final TaskAttachmentItem attachment;
  final String galleryIcon;
  final String downloadIcon;
  final VoidCallback onOpen;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget tintAsset(String asset, {double size = 24}) {
      final image = Image.asset(asset, width: size, height: size, fit: BoxFit.contain);
      if (isDark) {
        return ColorFiltered(
          colorFilter: ColorFilter.mode(colors.iconMuted, BlendMode.srcIn),
          child: image,
        );
      }
      return image;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border, width: 0.5),
      ),
      child: Row(
        children: [
          tintAsset(galleryIcon, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  attachment.fileName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onOpen,
            tooltip: 'Open',
            icon: Icon(Icons.visibility_outlined, color: colors.primary, size: 22),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          IconButton(
            onPressed: onDownload,
            tooltip: 'Download',
            icon: tintAsset(downloadIcon, size: 22),
            padding: const EdgeInsets.all(6),
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({required this.comment, required this.formatDate});

  final TaskCommentItem comment;
  final String Function(String?) formatDate;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final theme = Theme.of(context);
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
            comment.user?.name ?? 'User',
            style: TextStyle(fontWeight: FontWeight.w700, color: colors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            comment.comment.isEmpty ? '-' : comment.comment,
            style: theme.textTheme.bodyMedium?.copyWith(color: colors.textPrimary, height: 1.45),
          ),
          const SizedBox(height: 6),
          Text(
            formatDate(comment.createdAt),
            style: TextStyle(
              fontSize: 12,
              color: colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
