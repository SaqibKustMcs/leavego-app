import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/models/task_detail_response.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';

class TaskActivityLogScreen extends StatefulWidget {
  const TaskActivityLogScreen({super.key, required this.taskId});

  final String taskId;

  @override
  State<TaskActivityLogScreen> createState() => _TaskActivityLogScreenState();
}

class _TaskActivityLogScreenState extends State<TaskActivityLogScreen> {
  late final AppController _appController;
  late Future<TaskDetailData?> _future;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _future = _appController.loadTaskDetail(taskId: widget.taskId);
  }

  String _formatEventLabel(String raw) {
    if (raw.trim().isEmpty) return 'Activity';
    return raw
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _formatLogDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    try {
      final normalized = raw.contains(' ') ? raw.replaceFirst(' ', 'T') : raw;
      final date = DateTime.parse(normalized).toLocal();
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
      final day = date.day.toString().padLeft(2, '0');
      return '$day ${months[date.month - 1]}, ${date.year}';
    } catch (_) {
      return raw;
    }
  }

  List<TaskActivityLogItem> _sortedLogs(List<TaskActivityLogItem> logs) {
    final copy = List<TaskActivityLogItem>.from(logs);
    copy.sort((a, b) {
      final ad = DateTime.tryParse((a.createdAt ?? '').replaceFirst(' ', 'T')) ?? DateTime(1970);
      final bd = DateTime.tryParse((b.createdAt ?? '').replaceFirst(' ', 'T')) ?? DateTime(1970);
      return bd.compareTo(ad);
    });
    return copy;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(color: colors.primary),
        title: Text(
          'Activity log',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
      ),
      body: FutureBuilder<TaskDetailData?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: AppLoader());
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

          final logs = _sortedLogs(snapshot.data?.activityLogs ?? const []);
          if (logs.isEmpty) {
            return Center(
              child: Text(
                'No activity logs found.',
                style: TextStyle(color: colors.textSecondary, fontSize: 14),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            itemCount: logs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final log = logs[index];
              return _ActivityLogEntryCard(
                title: _formatEventLabel(log.event),
                userName: log.user?.name ?? 'User',
                dateLabel: _formatLogDate(log.createdAt),
              );
            },
          );
        },
      ),
    );
  }
}

class _ActivityLogEntryCard extends StatelessWidget {
  const _ActivityLogEntryCard({
    required this.title,
    required this.userName,
    required this.dateLabel,
  });

  final String title;
  final String userName;
  final String dateLabel;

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
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                dateLabel,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'By $userName',
            style: TextStyle(
              fontSize: 14,
              color: colors.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
