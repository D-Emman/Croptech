import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:cropsec/app/app.dart';
import 'package:cropsec/core/services/storage_service.dart';
import 'package:cropsec/core/services/auth_service.dart';
import 'package:cropsec/core/services/location_service.dart';
import 'package:cropsec/core/services/notification_service.dart';
import 'package:cropsec/core/services/api_service.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env file
  await dotenv.load(fileName: ".env");

  // Initialize storage service
  await StorageService.init();

  runApp(
    MultiProvider(
      providers: [
        // Auth Service (state management for authentication)
        ChangeNotifierProvider(create: (_) => AuthService()),

        // Location Service (GPS and geolocation)
        ChangeNotifierProvider(create: (_) => LocationService()),

        // Notification Service (local and push notifications)
        ChangeNotifierProvider(create: (_) => NotificationService()),

        // API Service (singleton for network requests)
        Provider<ApiService>(create: (_) => ApiService()),
      ],
      child: const AgriMarketplaceApp(),
    ),
  );
}

// Optional: App Initializer class for complex initialization
class AppInitializer {
  static Future<void> initialize() async {
    print('🚀 Initializing Agri Marketplace App...');

    // Initialize notification service
    final notificationService = NotificationService();
    await notificationService.initialize();
    print('✅ Notification service initialized');

    // Initialize location service
    final locationService = LocationService();
    await locationService.checkPermission();
    print('✅ Location service initialized');

    // Start location updates if permission granted
    if (locationService.permissionGranted) {
      locationService.startLocationUpdates();
      print('📍 Location updates started');
    }

    // Check app version and updates
    await _checkAppVersion();

    print('🎉 App initialization complete!');
  }

  static Future<void> _checkAppVersion() async {
    // You can add app version checking logic here
    // For example, check with your backend if update is required
    print('📱 App version check completed');
  }
}

// For testing - run this in initState of your first screen
// AppInitializer.initialize();