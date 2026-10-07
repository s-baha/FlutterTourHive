import 'package:first_project/screens/requests/friend_requests.dart';
import 'package:flutter/material.dart';
import '../screens/home/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/requests/tour_requests_page.dart';
import 'package:first_project/models/tour_request.dart';

class AppRouter {
  static const String home = '/home';
  static const String login = '/login';
  static const String register = '/register';
  static const String profile = '/profile';
  static const String main = '/main';
  static const String tourRequests = '/tourRequests';
  static const String friendRequests = '/friendRequests';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case tourRequests:
        final requests = settings.arguments as List<TourRequest>;
        return MaterialPageRoute(
          builder: (_) => TourRequestsPage(initialRequests: requests),
        );

      case friendRequests:
        return MaterialPageRoute(
            builder: (_) => const FriendRequestsPage());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Page not found"))),
        );
    }
  }
}
