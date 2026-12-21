import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:leavego_app/controllers/app_controller.dart';
import 'package:leavego_app/controllers/theme_controller.dart';
import 'package:leavego_app/data/api_service.dart';
import 'package:leavego_app/data/data_service.dart';
import 'package:leavego_app/firebase_options.dart';
import 'package:leavego_app/services/app_http_overrides.dart';
import 'package:leavego_app/services/connectivity_service.dart';
import 'package:leavego_app/services/notification_navigation_service.dart';
import 'package:leavego_app/services/push_notification_service.dart';
import 'package:leavego_app/services/session_storage.dart';
import 'package:leavego_app/ui/screens/splash_screen.dart';
import 'package:leavego_app/ui/theme/app_theme.dart';
import 'package:leavego_app/ui/widgets/connectivity_banner.dart';

/// Handles FCM messages received while the app is in the background/terminated.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> _initFirebaseAndPush() async {
  try {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await PushNotificationService.instance.initialize();
  } catch (e, st) {
    // Older devices without Play Services should still be able to use the API.
    debugPrint('Firebase init skipped/failed: $e\n$st');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Trust newer SSL intermediates on older Android trust stores.
  HttpOverrides.global = await AppHttpOverrides.create();

  // Detect iOS reinstall and clear any Keychain auth token left behind.
  await SessionStorage.init();

  Get.put(DataService(), permanent: true);
  Get.put(ApiService(Get.find<DataService>()), permanent: true);
  Get.put(AppController(Get.find<ApiService>()), permanent: true);
  final themeController = ThemeController();
  Get.put(themeController, permanent: true);
  await themeController.init();
  await Get.putAsync(() => ConnectivityService().init(), permanent: true);

  runApp(const LeaveProApp());

  // Do not block first frame on FCM / local notifications setup.
  unawaited(_initFirebaseAndPush());
}

class LeaveProApp extends StatelessWidget {
  const LeaveProApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'TaskBulls',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeController.themeMode,
          navigatorKey: NotificationNavigationService.navigatorKey,
          home: const SplashScreen(),
          debugShowCheckedModeBanner: false,
          builder: (context, child) {
            final brightness = Theme.of(context).brightness;
            SystemChrome.setSystemUIOverlayStyle(
              SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    brightness == Brightness.dark ? Brightness.light : Brightness.dark,
                statusBarBrightness:
                    brightness == Brightness.dark ? Brightness.dark : Brightness.light,
              ),
            );
            return GestureDetector(
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              behavior: HitTestBehavior.deferToChild,
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(AppTheme.textScale(context))),
                child: ConnectivityBanner(child: child),
              ),
            );
          },
        );
      },
    );
  }
}
