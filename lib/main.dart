import 'package:lam_connect/auth/login_view.dart';
import 'package:lam_connect/auth/register_view.dart';
import 'package:lam_connect/auth/welcome_view.dart';
import 'package:lam_connect/dashboard/dashboard_view.dart';
import 'package:lam_connect/navigation/custom_botton_nav.dart';
import 'package:lam_connect/theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: AppTheme.lightTheme, 
     
      home:  WelcomePage(),
    );
  }
}
