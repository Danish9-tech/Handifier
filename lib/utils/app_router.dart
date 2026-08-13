import 'package:flutter/material.dart';
import 'package:handifier/screens/auth/forgot_password_screen.dart';
import 'package:handifier/screens/auth/login_screen.dart';
import 'package:handifier/screens/auth/register_screen.dart';
import 'package:handifier/screens/home_screen.dart';
import 'package:handifier/screens/profile_screen.dart';
import 'package:handifier/screens/settings_screen.dart';
import 'package:handifier/screens/splash_screen.dart';
import 'package:handifier/utils/constants.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case AppRoutes.forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}

