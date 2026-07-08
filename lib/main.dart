import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/ormawa_provider.dart';
import 'providers/event_provider.dart';
import 'providers/student_provider.dart';
import 'providers/mpm_provider.dart';
import 'providers/ormawa_admin_provider.dart';
import 'providers/ormawa_finance_provider.dart';
import 'views/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => OrmawaProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => StudentProvider()),
        ChangeNotifierProvider(create: (_) => MpmProvider()),
        ChangeNotifierProvider(create: (_) => OrmawaAdminProvider()),
        ChangeNotifierProvider(create: (_) => OrmawaFinanceProvider()),
      ],
      child: MaterialApp(
        title: 'ORMAWAVE',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
