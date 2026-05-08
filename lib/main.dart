import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'config/constants.dart';
import 'config/theme.dart';
import 'services/api_service.dart';
import 'services/app_state.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screens.dart';
import 'screens/dashboard_screen.dart';
import 'screens/register_customer_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final api = ApiService();
  await api.init();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(api),
      child: const NIVRSApp(),
    ),
  );
}

class NIVRSApp extends StatelessWidget {
  const NIVRSApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConstants.appName,
      theme: AppTheme.darkTheme,
      initialRoute: state.isLoggedIn ? '/dashboard' : '/',
      routes: {
        '/': (ctx) => const HomeScreen(),
        '/login': (ctx) => const LoginScreen(),
        '/signup': (ctx) => const SignupScreen(),
        '/dashboard': (ctx) => const AdminDashboard(),
        '/register-customer': (ctx) => const RegisterCustomerScreen(),
      },
    );
  }
}
