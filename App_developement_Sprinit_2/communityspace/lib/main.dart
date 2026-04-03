import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_colors.dart';
import 'core/router/app_router.dart';
import 'data/repositories/repositories.dart';
import 'firebase_options.dart';
import 'providers/providers.dart';

final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

Future<void> _initNotifications({
  required AuthProvider authProvider,
}) async {
  final messaging = FirebaseMessaging.instance;

  // Foreground: show local notification
  FirebaseMessaging.onMessage.listen((RemoteMessage msg) async {
    final notification = msg.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'bookings',
      'Booking Alerts',
      channelDescription: 'Notifications for bookings and availability',
      importance: Importance.max,
      priority: Priority.high,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      const NotificationDetails(android: androidDetails),
    );
  });

  // Background tap: navigate (best-effort; requires valid data payload)
  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage msg) {
    final ctx = _navigatorKey.currentContext;
    if (ctx == null) return;

    final type = msg.data['type'];
    if (type == 'booking_confirmed') {
      final spaceId = msg.data['spaceId'];
      if (spaceId != null && spaceId.isNotEmpty) {
        ctx.go('/space/$spaceId');
      } else {
        ctx.go('/my-bookings');
      }
    } else {
      ctx.go('/home');
    }
  });

  const androidInit =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);
  await _localNotifications.initialize(initSettings);

  // Request permission (iOS/macOS)
  await messaging.requestPermission(alert: true, badge: true, sound: true);

  // Save token on login; also do it now if already logged in.
  final token = await messaging.getToken();
  if (token != null) {
    await authProvider.syncFcmToken(token);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  FirebaseAnalytics.instance;

  // Providers + repos
  final authRepo = AuthRepository();
  final spaceRepo = SpaceRepository();
  final bookingRepo = BookingRepository();

  final authProvider = AuthProvider(authRepo: authRepo);
  final spaceProvider = SpaceProvider(spaceRepo: spaceRepo);
  final bookingProvider = BookingProvider(bookingRepo: bookingRepo);

  // Start listening to spaces stream immediately.
  spaceProvider.startListening();

  // FCM/local notifications
  await _initNotifications(authProvider: authProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: spaceProvider),
        ChangeNotifierProvider.value(value: bookingProvider),
      ],
      child: CommunitySpaceApp(authProvider: authProvider),
    ),
  );
}

class CommunitySpaceApp extends StatelessWidget {
  final AuthProvider authProvider;

  const CommunitySpaceApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    final router = createAppRouter(
      authProvider: authProvider,
      navigatorKey: _navigatorKey,
    );

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: AppColors.background,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0F16),
      ),
    );
  }
}

