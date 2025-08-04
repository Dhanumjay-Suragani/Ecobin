import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/user/dashboard_screen.dart';
import 'screens/user/leaderboard_screen.dart';
import 'screens/user/scan_history_screen.dart';
import 'screens/user/rewards_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/user/profile_screen.dart';
import 'screens/user/settings_screen.dart';
import 'screens/user/account_screen.dart';
import 'screens/user/edit_account_screen.dart';
import 'screens/user/scan_item_screen.dart';
import 'screens/user/eco_chart_screen.dart';
import 'theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'screens/user/notifications_screen.dart';
import 'screens/user/privacy_screen.dart';
import 'screens/user/help_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/user_management_screen.dart';
import 'screens/admin/picker_management_screen.dart';
import 'screens/picker/picker_dashboard_screen.dart';
import 'screens/picker/collection_screen.dart';
import 'screens/picker/picker_profile_screen.dart';
import 'screens/picker/picker_history_screen.dart';
import 'screens/picker/picker_schedule_screen.dart';
import 'screens/picker/zone_details_screen.dart';
import 'screens/auth/admin_login_screen.dart';
import 'screens/auth/picker_login_screen.dart';
import 'services/auth_service.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EcoBin',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: Provider.of<ThemeProvider>(context).themeMode,
      home: const SplashScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/admin-login': (context) => const AdminLoginScreen(),
        '/picker-login': (context) => const PickerLoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/admin/dashboard': (context) => const AdminDashboardScreen(),
        '/picker/dashboard': (context) => const PickerDashboardScreen(),
        '/leaderboard': (context) => const LeaderboardScreen(),
        '/scan-history': (context) => const ScanHistoryScreen(),
        '/rewards': (context) => const RewardsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/settings': (context) => const SettingsScreen(),
        '/account': (context) => const AccountScreen(),
        '/edit-account': (context) => const EditAccountScreen(),
        '/scan-item': (context) => const ScanItemScreen(),
        '/ecochart': (context) => const EcoChartScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/privacy': (context) => const PrivacyScreen(),
        '/help': (context) => const HelpScreen(),
        '/admin/users': (context) => const UserManagementScreen(),
        '/admin/pickers': (context) => const PickerManagementScreen(),
        '/admin/stats': (context) => const AdminDashboardScreen(),
        '/admin/settings': (context) => const AdminDashboardScreen(),
        '/admin/reports': (context) => const AdminDashboardScreen(),
        '/admin/item-types': (context) => const AdminDashboardScreen(),
        '/picker/collection': (context) => const CollectionScreen(),
        '/picker/history': (context) => const PickerHistoryScreen(),
        '/picker/profile': (context) => const PickerProfileScreen(),
        '/picker/schedule': (context) => const PickerScheduleScreen(),
        '/picker/zone-details': (context) {
          final args = ModalRoute.of(context)?.settings.arguments as String?;
          if (args == null) {
            return const Scaffold(
              body: Center(child: Text('Zone ID is required')),
            );
          }
          return ZoneDetailsScreen(zoneId: args);
        },
      },
    );
  }
}
