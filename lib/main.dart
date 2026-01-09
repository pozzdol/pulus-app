import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'providers/transaction_provider.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final prefs = await SharedPreferences.getInstance();
  final bool isAppLockEnabled = prefs.getBool('is_app_lock_enabled') ?? false;

  runApp(MyApp(startWithLock: isAppLockEnabled));
}

class MyApp extends StatelessWidget {
  final bool startWithLock;

  const MyApp({super.key, required this.startWithLock});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TransactionProvider()),
      ],
      child: MaterialApp(
        title: 'Sistem Keuangan',
        theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
        home: startWithLock ? const AuthScreen() : const HomeScreen(),
      ),
    );
  }
}
