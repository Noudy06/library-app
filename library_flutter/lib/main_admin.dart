import 'package:flutter/material.dart';
import 'token_storage.dart';
import 'admin/admin_login_screen.dart';
import 'admin/admin_shell.dart';

void main() => runApp(const AdminApp());

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Time For Books - Admin',
      theme: ThemeData(useMaterial3: false),
      home: const _AdminGate(),
    );
  }
}

class _AdminGate extends StatelessWidget {
  const _AdminGate();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: TokenStorage.readToken(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snap.data != null
            ? const AdminShell()
            : const AdminLoginScreen();
      },
    );
  }
}