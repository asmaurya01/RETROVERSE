import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const RetroverseApp());
}

class RetroverseApp extends StatelessWidget {
  const RetroverseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RETROVERSE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const ArcadeHome(),
    );
  }
}
