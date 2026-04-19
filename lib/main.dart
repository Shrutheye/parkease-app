import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'app.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/owner/spot_management/presentation/providers/spot_provider.dart';
import 'features/driver/spot_search/presentation/providers/spot_search_provider.dart';
import 'features/driver/my_bookings/presentation/providers/payment_provider.dart';
import 'features/profile/presentation/providers/profile_provider.dart';
import 'shared/providers/booking_provider.dart';
import 'core/services/notification_service.dart';

/// When true, the app runs without Firebase (placeholder credentials detected).
bool kDemoMode = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Detect placeholder Firebase config → run in demo mode
  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    if (options.apiKey.startsWith('YOUR_')) {
      kDemoMode = true;
      log('Demo mode: Firebase not configured, running offline',
          name: 'ParkEase');
    } else {
      await Firebase.initializeApp(options: options);
      await NotificationService().init();
      log('Firebase and Notifications initialized successfully', name: 'ParkEase');
    }
  } catch (e) {
    kDemoMode = true;
    log('Firebase init failed, running in demo mode: $e', name: 'ParkEase');
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SpotProvider()),
        ChangeNotifierProvider(create: (_) => SpotSearchProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ],
      child: const ParkEaseApp(),
    ),
  );
}

