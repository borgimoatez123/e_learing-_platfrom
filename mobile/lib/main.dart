import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/theme/theme.dart';
import 'screens/splash_screen.dart.dart';
import 'screens/home/homescrren.dart';
import 'controllers/auth_controller.dart';
import 'controllers/course_controller.dart';
import 'controllers/timetable_controller.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthController _authController = AuthController();
  Widget _defaultHome = const SplashScreen();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    bool loggedIn = await _authController.tryAutoLogin();
    setState(() {
      if (loggedIn) {
        _defaultHome = const HomeScreen();
      } else {
        _defaultHome = const SplashScreen();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CourseController()),
        ChangeNotifierProvider(create: (_) => TimetableController()),
        // Add other providers as needed
      ],
      child: MaterialApp(
        title: 'Stellar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: _defaultHome,
      ),
    );
  }
}
