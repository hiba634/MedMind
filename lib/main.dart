import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:medmind/core/constants/app_constants.dart';
import 'package:medmind/core/theme/app_theme.dart';
import 'package:medmind/features/auth/screens/auth_screens.dart';
import 'package:medmind/features/dispenser/screens/dispenser_screens.dart';
import 'package:medmind/features/user/screens/user_screens.dart';
import 'package:medmind/features/user/screens/history_screen.dart';
import 'package:medmind/models/models.dart';
import 'package:medmind/services/auth_service.dart';
import 'package:medmind/services/database_service.dart';
import 'package:medmind/services/seed_service.dart';
import 'package:medmind/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize notifications service for alarms
  await NotificationService().init();

  // Lock to dark status bar for consistent dark UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppTheme.bgCard,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  UserModel? initialUser;
  try {
    // Initialize SQLite Database
    final db = await DatabaseService().database;
    await SeedService.seedIfEmpty(db);

    // Check session
    initialUser = await AuthService().getInitialUser();
  } catch (e) {
    debugPrint('Database initialization failed: $e');
    // Fallback or show error screen if needed
  }

  runApp(MedMindApp(initialUser: initialUser));
}

class MedMindApp extends StatelessWidget {
  final UserModel? initialUser;
  const MedMindApp({super.key, this.initialUser});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: _AuthGate(initialUser: initialUser),
      onGenerateRoute: _generateRoute,
    );
  }

  static Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _slide(const RoleSelectionScreen());

      case '/signup':
        final role = settings.arguments as String? ?? AppConstants.roleUser;
        return _slide(SignUpScreen(role: role));

      case '/login':
        return _slide(const LoginScreen());

      case '/dispenser/setup':
        return _slide(const StoreSetupScreen());

      case '/dispenser/home':
        return _slide(const DispenserHomeScreen());

      case '/dispenser/add-medicine':
        final storeId = settings.arguments as String? ?? '';
        return _slide(AddMedicineScreen(storeId: storeId));

      case '/user/profile-setup':
        return _slide(const UserProfileSetupScreen());

      case '/user/home':
        return _slide(const UserHomeScreen());

      case '/user/history':
        return _slide(const HistoryScreen());

      case '/user/medicine-detail':
        final args = settings.arguments as Map<String, dynamic>;
        return _slide(MedicineDetailScreen(
          medicine: args['medicine'] as MedicineModel,
          user: args['user'] as UserModel?,
        ));

      default:
        return _slide(const RoleSelectionScreen());
    }
  }

  static PageRoute _slide(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final tween = Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 260),
    );
  }
}

class _AuthGate extends StatelessWidget {
  final UserModel? initialUser;
  const _AuthGate({this.initialUser});

  @override
  Widget build(BuildContext context) {
    if (initialUser == null) return const RoleSelectionScreen();
    if (initialUser!.role == AppConstants.roleDispenser) {
      return const DispenserHomeScreen();
    }
    return const UserHomeScreen();
  }
}
