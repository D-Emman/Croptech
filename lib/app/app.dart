import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cropsec/app/routes.dart';
import 'package:cropsec/app/theme/app_theme.dart';
import 'package:cropsec/core/services/auth_service.dart';
import 'package:cropsec/core/services/notification_service.dart';
import 'package:cropsec/core/widgets/loaders.dart';

import '../core/services/location_service.dart';

class AgriMarketplaceApp extends StatefulWidget {
  const AgriMarketplaceApp({super.key});

  @override
  State<AgriMarketplaceApp> createState() => _AgriMarketplaceAppState();
}

class _AgriMarketplaceAppState extends State<AgriMarketplaceApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  bool _isInitializing = true;
  String? _initialRoute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeApp();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    final authService = context.read<AuthService>();
    final notificationService = context.read<NotificationService>();

    switch (state) {
      case AppLifecycleState.resumed:
      // App is in foreground
        authService.refreshUserData();
        notificationService.updateBadgeCount(0);
        break;
      case AppLifecycleState.inactive:
      // App is inactive (not receiving user input)
        break;
      case AppLifecycleState.paused:
      // App is in background
        break;
      case AppLifecycleState.detached:
      // App is terminated
        break;
      case AppLifecycleState.hidden:
      // App is hidden (specific to some platforms)
        break;
    }
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize notification service
      final notificationService = context.read<NotificationService>();
      await notificationService.initialize();

      // Initialize location service
      final locationService = context.read<LocationService>();
      await locationService.checkPermission();

      // Check authentication state
      final authService = context.read<AuthService>();
      await authService.refreshUserData();

      // Determine initial route based on authentication
      _initialRoute = await _determineInitialRoute(authService);

      // Listen to authentication state changes
      authService.addListener(_onAuthStateChanged);

      // Listen to notification taps
      notificationService.notificationStream.listen(_handleNotification);

    } catch (e) {
      print('Error during app initialization: $e');
      _initialRoute = AppRoutes.splash;
    } finally {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  Future<String> _determineInitialRoute(AuthService authService) async {
    // Check if user is authenticated
    if (authService.isAuthenticated && authService.user != null) {
      final user = authService.user!;

      // Check if email needs verification
      if (user.status == 'PENDING' || !user.emailVerified) {
        return AppRoutes.verification;
      }

      // Check if account is suspended
      if (user.status == 'SUSPENDED' || user.status == 'BLOCKED') {
        return AppRoutes.suspended;
      }

      // Route based on user type
      switch (user.type) {
        case 'FARMER':
          return AppRoutes.farmerDashboard;
        case 'BUSINESS':
          return AppRoutes.businessDashboard;
        case 'ADMIN':
          return AppRoutes.adminDashboard;
        default:
          return AppRoutes.splash;
      }
    }

    // Not authenticated, go to splash screen
    return AppRoutes.splash;
  }

  void _onAuthStateChanged() {
    final authService = context.read<AuthService>();

    if (!authService.isAuthenticated) {
      // User logged out, navigate to login
      _navigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.login,
            (route) => false,
      );
    }
  }

  void _handleNotification(dynamic notification) {
    // Handle notification based on type
    final type = notification.type;
    final data = notification.data;

    // Navigate based on notification type
    switch (type) {
      case 'ORDER':
        if (data?['orderId'] != null) {
          _navigatorKey.currentState?.pushNamed(
            AppRoutes.orderDetail,
            arguments: data?['orderId'],
          );
        }
        break;
      case 'CHAT':
        if (data?['chatId'] != null) {
          _navigatorKey.currentState?.pushNamed(
            AppRoutes.chat,
            arguments: data?['chatId'],
          );
        }
        break;
      case 'SCAM_ALERT':
        _navigatorKey.currentState?.pushNamed(AppRoutes.scamDetection);
        break;
      default:
      // Show notification details
        _navigatorKey.currentState?.pushNamed(
          AppRoutes.notificationDetail,
          arguments: notification,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Set up navigator key
    AppRoutes.navigatorKey = _navigatorKey;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agri Marketplace',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light, // Can be changed based on user preference

      // Navigator configuration
      navigatorKey: _navigatorKey,
      initialRoute: _isInitializing ? null : _initialRoute,
      onGenerateRoute: AppRoutes.generateRoute,
      onGenerateInitialRoutes: (initialRoute) {
        return [
          _isInitializing
              ? MaterialPageRoute(builder: (_) => const SplashLoader())
              : AppRoutes.generateRoute(
            RouteSettings(name: _initialRoute),
          )!,
        ];
      },

      // Error handling
      builder: (context, child) {
        return Overlay(
          initialEntries: [
            OverlayEntry(
              builder: (context) => child!,
            ),
          ],
        );
      },

      // Localization (optional - uncomment if using localization)
      // localizationsDelegates: const [
      //   GlobalMaterialLocalizations.delegate,
      //   GlobalWidgetsLocalizations.delegate,
      //   GlobalCupertinoLocalizations.delegate,
      // ],
      // supportedLocales: const [
      //   Locale('en', 'US'), // English
      //   Locale('hi', 'IN'), // Hindi
      // ],
    );
  }
}

// Custom splash loader widget
class SplashLoader extends StatelessWidget {
  const SplashLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App logo
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.agriculture,
                size: 60,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 32),
            // App name
            Text(
              'Agri Marketplace',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            // Tagline
            Text(
              'Connecting Farmers & Businesses',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.white.withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 48),
            // Loading indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(Colors.white),
              strokeWidth: 3,
            ),
            const SizedBox(height: 24),
            // Loading text
            Text(
              'Loading...',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}