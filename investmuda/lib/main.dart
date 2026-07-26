import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:investmuda/core/app_theme.dart';
import 'package:investmuda/features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const InvestMudaApp());
}

class InvestMudaApp extends StatelessWidget {
  const InvestMudaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'InvestMuda',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}