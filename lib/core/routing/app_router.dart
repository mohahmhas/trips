import 'package:flutter/material.dart';
import 'package:mohamed_hassan_trips/core/routing/routes.dart';

import '../../features/add_trips/presentation/AddTripPage.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/setting/presentation/pages/settings_screen.dart';
import '../../features/trips/presentation/pages/trips_page.dart';

class AppRouter {
  Route generateRoute(RouteSettings settings) {
    //this argument is be based on the route name
    final argments = settings.arguments;
    switch (settings.name) {
      case Routes.settingsScreen:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case Routes.tripsScreen:
        return MaterialPageRoute(builder: (_) => const TripsPage());
      case Routes.loginScreen:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case Routes.signUpScreen:
        return MaterialPageRoute(builder: (_) => const SignUpPage());
      case Routes.addTripScreen:
        return MaterialPageRoute(builder: (_) => const AddTripPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
