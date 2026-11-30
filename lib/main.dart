import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/auth_provider.dart';

import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/sales_report_screen.dart';
import 'screens/production_report_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const ProviderScope(child: MobileReportApp()));
}

class MobileReportApp extends ConsumerWidget {
  const MobileReportApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mobile Report',

      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1755A5)),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),

      routes: {
        '/dashboard': (context) => const DashboardScreen(),
        '/sales-reports': (context) => const SalesReportScreen(),
        '/production-reports': (context) => const ProductionReportScreen(),
      },

      // AUTHENTICATION SCREEN
      home: authState.when(
        loading: () {
          // Keep the login screen visible during authentication.
          return const LoginScreen();
        },

        error: (error, stackTrace) {
          return const LoginScreen();
        },

        data: (user) {
          if (user != null) {
            return const DashboardScreen();
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
