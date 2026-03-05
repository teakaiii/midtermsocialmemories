import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'providers/post_provider.dart';
import 'providers/map_provider.dart';
import 'providers/social_provider.dart';
import 'providers/user_provider.dart';
import 'screens/simple_login_screen.dart';
import 'screens/map_screen.dart';

/// Main entry point for the Social Memories app - Clean Local Version
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SocialMemoriesApp());
}

/// Root widget of the application
class SocialMemoriesApp extends StatelessWidget {
  const SocialMemoriesApp({super.key});

  @override
  Widget build(BuildContext context) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => MapProvider()),
        ChangeNotifierProvider(create: (_) => SocialProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'Social Memories',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
}

/// Wrapper to handle authentication state locally
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    // If still initializing local storage
    if (userProvider.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF66BB6A),
          ),
        ),
      );
    }

    // Direct local state check
    return userProvider.isLoggedIn ? const MainScreen() : const SimpleLoginScreen();
  }
}

/// Main screen wrapper
class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) => const MapScreen();
}
