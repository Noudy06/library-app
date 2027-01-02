import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import 'token_storage.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Time For Books',
      theme: appTheme,
      home: FutureBuilder<String?>(
        future: TokenStorage.readToken(),
        builder: (_, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          // إذا في token محفوظ بنفوت مباشرة على الرئيسية
          return snap.data != null ? const HomeScreen() : const LoginScreen();
        },
      ),
    );
  }
}