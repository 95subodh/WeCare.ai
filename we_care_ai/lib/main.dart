import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:we_care_ai/screens/auth/login_screen.dart';
import 'package:we_care_ai/screens/caregiver/task_dashboard.dart';
import 'package:we_care_ai/services/auth_service.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    print('Firebase initialization error: $e');
  }
  
  runApp(const WeCareApp());
}

class WeCareApp extends StatelessWidget {
  const WeCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => AuthService(),
          lazy: false,
        ),
      ],
      child: MaterialApp(
        title: 'WeCare.ai',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const AuthWrapper(),
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const TaskDashboardScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}

/// Wrapper widget to handle authentication state
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final authService = Provider.of<AuthService>(context);
      final user = authService.currentUser;

      if (user == null) {
        return const LoginScreen();
      } else {
        return const TaskDashboardScreen();
      }
    } catch (e) {
      print('AuthWrapper error: $e');
      return const LoginScreen();
    }
  }
}