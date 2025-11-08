import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mohamed_hassan_trips/core/services/hive_service.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'core/routing/app_router.dart';
import 'core/routing/routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/trips/presentation/providers/theme_provider.dart';


class TripsApp extends ConsumerWidget {
  final AppRouter appRouter;
  const TripsApp({super.key,required this.appRouter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final authState = HiveService.isLoggedIn();
    return MaterialApp(
      debugShowMaterialGrid:false,
      builder: (context, child) => ResponsiveBreakpoints(
        breakpoints: [
          const Breakpoint(start: 0, end: 450, name: MOBILE),
          const Breakpoint(start: 451, end: 800, name: TABLET),
          const Breakpoint(start: 801, end: 1920, name: DESKTOP),
          const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
        child: child!,
      ),
      title: 'Mohamed Hassan Trips',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      initialRoute:authState ? Routes.tripsScreen : Routes.loginScreen,
      onGenerateRoute: appRouter.generateRoute,
    );
  }
}
