import 'package:flutter/material.dart';

import '../features/analysis/presentation/screens/market_analysis_screen.dart';
import '../features/analysis/presentation/screens/scam_detection_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/dashboard/presentation/screens/business_dashboard.dart';
import '../features/dashboard/presentation/screens/farmer_dashboard.dart';
import '../features/produce/presentation/screens/produce_detail_screen.dart';
import '../features/produce/presentation/screens/produce_list_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import 'app.dart';

class AppRoutes {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Route names
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String verification = '/verification';
  static const String suspended = '/suspended';

  static const String farmerDashboard = '/farmer-dashboard';
  static const String businessDashboard = '/business-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  static const String produceList = '/produce';
  static const String produceDetail = '/produce/detail';
  static const String addProduce = '/produce/add';
  static const String myListings = '/produce/my-listings';

  static const String orders = '/orders';
  static const String orderDetail = '/orders/detail';
  static const String createOrder = '/orders/create';
  static const String orderTracking = '/orders/tracking';

  static const String chatList = '/chat';
  static const String chat = '/chat/detail';

  static const String marketAnalysis = '/market-analysis';
  static const String scamDetection = '/scam-detection';
  static const String priceForecast = '/price-forecast';

  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String settings = '/settings';
  static const String security = '/security';

  static const String notifications = '/notifications';
  static const String notificationDetail = '/notifications/detail';

  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashLoader(),
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
        );

      case farmerDashboard:
        return MaterialPageRoute(
          builder: (_) => const FarmerDashboard(),
        );

      case businessDashboard:
        return MaterialPageRoute(
          builder: (_) => const BusinessDashboardScreen(),
        );

      case produceList:
        return MaterialPageRoute(
          builder: (_) => const ProduceListScreen(),
        );

      case produceDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(

          //prodscreen
          builder: (_) => ProduceDetailScreen(),
        );

      case chat:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(chatData: args ?? {}),
        );

      case marketAnalysis:
        return MaterialPageRoute(
          builder: (_) => const MarketAnalysisScreen(),
        );

      case scamDetection:
        return MaterialPageRoute(
          builder: (_) => const ScamDetectionScreen(),
        );

      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

    // Add more routes as needed...

      default:
      // 404 page
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: const Text('Page Not Found'),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Page Not Found',
                    style:  Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The requested page does not exist',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      navigatorKey.currentState?.pushNamedAndRemoveUntil(
                        farmerDashboard,
                            (route) => false,
                      );
                    },
                    child: const Text('Go to Dashboard'),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }

  // Helper method for navigation
  static Future<dynamic> pushNamed(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushNamed(
      routeName,
      arguments: arguments,
    );
  }

  static Future<dynamic> pushReplacementNamed(String routeName, {Object? arguments}) {
    return navigatorKey.currentState!.pushReplacementNamed(
      routeName,
      arguments: arguments,
    );
  }

  static void pop([dynamic result]) {
    navigatorKey.currentState!.pop(result);
  }

  static Future<dynamic> pushNamedAndRemoveUntil(
      String routeName,
      bool Function(Route<dynamic>) predicate, {
        Object? arguments,
      }) {
    return navigatorKey.currentState!.pushNamedAndRemoveUntil(
      routeName,
      predicate,
      arguments: arguments,
    );
  }
}
//
// // Import screens (add these imports at the top of the actual file)
// import '../../features/auth/presentation/screens/login_screen.dart';
// import '../../features/auth/presentation/screens/register_screen.dart';
// import '../../features/dashboard/presentation/screens/farmer_dashboard.dart';
// import '../../features/dashboard/presentation/screens/business_dashboard.dart';
// import '../../features/produce/presentation/screens/produce_list_screen.dart';
// import '../../features/produce/presentation/screens/produce_detail_screen.dart';
// import '../../features/chat/presentation/screens/chat_screen.dart';
// import '../../features/analysis/presentation/screens/market_analysis_screen.dart';
// import '../../features/analysis/presentation/screens/scam_detection_screen.dart';
// import '../../features/profile/presentation/screens/profile_screen.dart';
// import '../app.dart'; // For SplashLoader