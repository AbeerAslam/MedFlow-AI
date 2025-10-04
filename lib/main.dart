import 'package:flutter/material.dart';
import 'package:medflow_ai/pages/login_page.dart';
import 'package:medflow_ai/pages/patient/home_page.dart';
import 'package:medflow_ai/pages/splash_screen.dart';
import 'package:medflow_ai/services/authorization/auth_provider.dart';
import 'package:medflow_ai/theme.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..initialize()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedFlowAI',
      themeMode: ThemeMode.dark,
      darkTheme: medFlowDarkTheme,
      home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}