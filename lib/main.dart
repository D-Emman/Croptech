import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'auth/login_screen.dart';

void main() {
  runApp(const AgroLinkApp());
}

class AgroLinkApp extends StatelessWidget {
  const AgroLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroLink Africa',
      theme: ThemeData(primarySwatch: Colors.green),
      // home: const LoginScreen(),
      routes: {
        '/': (_) => const LoginScreen(),
        // '/role': (_) => const RolePage(),
        // '/login': (_) => const LoginPage(),
        // '/gemini': (_) => const TenantDashboard(),
        // '/landlord': (_) => const LandlordDashboard(),
      },
    );
  }
}
