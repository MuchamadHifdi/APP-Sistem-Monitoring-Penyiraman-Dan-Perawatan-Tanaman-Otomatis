import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

// Import halaman yang dipakai
import 'pages/login.dart';
import 'pages/dashboard.dart';
import 'pages/history.dart';
import 'pages/chart_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Orchid',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home:  const LoginPage(),
      debugShowCheckedModeBanner: false,
      routes: {
        '/dashboard': (context) => const DashboardPage(),
        '/history': (context) => const HistoryPage(),
        '/grafik': (context) => ChartPage(),
        '/login': (context) => const LoginPage()

      },
    );
  }
}
