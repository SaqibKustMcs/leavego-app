import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:leavego_app/config/google_calendar_config.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/ui/theme/app_colors.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';
import 'package:leavego_app/ui/widgets/app_back_button.dart';
import 'package:leavego_app/ui/widgets/app_loader.dart';
import 'package:leavego_app/ui/widgets/google_calendar_android_setup_help.dart';
import 'package:leavego_app/ui/widgets/today_glance_meetings_body.dart';

class GoogleCalendarScreen extends StatefulWidget {
  const GoogleCalendarScreen({super.key});

  @override
  State<GoogleCalendarScreen> createState() => _GoogleCalendarScreenState();
}

class _GoogleCalendarScreenState extends State<GoogleCalendarScreen> {
  late final AppController _appController;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _appController = Get.find<AppController>();
    _scrollController = ScrollController()..addListener(_onScroll);
    _appController.addListener(_onUpdate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _appController.ensureGoogleCalendarReady();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_appController.googleCalendarEventsLoadingMore ||
        !_appController.googleCalendarEventsHasMore) {
      return;
    }
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _appController.loadMoreGoogleCalendarEvents();
    }
  }

  void _onUpdate() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _appController.removeListener(_onUpdate);
    super.dispose();
  }

  Future<void> _onRefresh() async {
    await _appController.ensureGoogleCalendarReady(refreshEvents: true);
  }

  Future<void> _connect() async {
    final ok = await _appController.connectGoogleCalendar();
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Calendar connected')),
      );
    } else {
      final err = _appController.googleCalendarConnectError;
      if (err != null && err.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  Future<void> _disconnect() async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final dialogColors = AppColors.of(ctx);
        return AlertDialog(
          backgroundColor: dialogColors.surface,
          title: Text(
            'Disconnect Google Calendar?',
            style: TextStyle(color: dialogColors.textPrimary),
          ),
          content: Text(
            'TaskBulls will stop syncing your Google Calendar events. You can connect again anytime.',
            style: TextStyle(color: dialogColors.textSecondary, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel', style: TextStyle(color: dialogColors.primary)),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              child: const Text('Disconnect'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    final ok = await _appController.disconnectGoogleCalendar();
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Calendar disconnected')),
      );
    } else {
      final err = _appController.googleCalendarDisconnectError;
      if (err != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
      }
    }
  }

  void _showSettingsSheet() {
    final connected = _appController.googleCalendarConnected;
    final email = _appController.googleCalendarGoogleEmail;
    final colors = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.scaffoldBackground,
      shape: RoundedRectangleBorder(
        side: BorderSide(width: 0.5, color: colors.borderStrong),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final sheetColors = AppColors.of(ctx);
        final sheetTheme = Theme.of(ctx);
        return Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + MediaQuery.paddingOf(ctx).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: sheetColors.divider,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                connected ? 'Connected' : 'Not connected',
                style: TextStyle(
                  color: sheetColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              if (email != null && email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  email,
                  style: TextStyle(color: sheetColors.textSecondary, fontSize: 13),
                ),
              ],
              if (!GoogleCalendarConfig.isConfigured) ...[
                const SizedBox(height: 12),
                const GoogleCalendarAndroidSetupHelp(),
              ],
              const SizedBox(height: 16),
              if (!connected)
                FilledButton(
                  onPressed: _appController.googleCalendarConnectLoading
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _connect();
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: sheetColors.primary,
                    foregroundColor: sheetColors.textOnPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                    ),
                  ),
                  child: _appController.googleCalendarConnectLoading
                      ? AppButtonLoader(color: sheetColors.textOnPrimary, size: 18)
                      : const Text('Connect Google Calendar'),
                )
              else ...[
                OutlinedButton(
                  onPressed: _appController.googleCalendarEventsLoading
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _appController.loadGoogleCalendarEvents(
                            refresh: true,
                            allowInteractiveAuth: true,
                          );
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: sheetColors.primary,
                    side: BorderSide(color: sheetColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                    ),
                  ),
                  child: const Text('Sync events'),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _appController.googleCalendarDisconnectLoading
                      ? null
                      : () {
                          Navigator.pop(ctx);
                          _disconnect();
                        },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: sheetTheme.colorScheme.error,
                    side: BorderSide(color: sheetTheme.colorScheme.error.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                    ),
                  ),
                  child: const Text('Disconnect'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final connected = _appController.googleCalendarConnected;
    final upcoming = _appController.googleCalendarUpcomingMeetings;
    final loading = _appController.googleCalendarEventsLoading;
    final loadingMore = _appController.googleCalendarEventsLoadingMore;

    return Scaffold(
      backgroundColor: colors.scaffoldBackground,
      appBar: AppBar(
        backgroundColor: colors.scaffoldBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: AppBackButton(color: colors.primary),
        title: Text(
          'Google Calendar',
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.appBarForeground,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: Icon(Icons.settings_outlined, color: colors.primary),
            onPressed: _showSettingsSheet,
          ),
        ],
      ),
      body: TodayGlanceMeetingsBody(
        scrollController: _scrollController,
        connected: connected,
        loading: loading && upcoming.isEmpty,
        loadingMore: loadingMore,
        error: _appController.googleCalendarEventsError,
        events: upcoming,
        onRefresh: _onRefresh,
        onConnect: _connect,
        connectLoading: _appController.googleCalendarConnectLoading,
      ),
    );
  }
}
