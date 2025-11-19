import 'package:enmaz_data_logger/screens/splash_screen.dart';
import 'package:enmaz_data_logger/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return GetMaterialApp(
          title: 'Enmaz Data Logger',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(context),
          color: Colors.white,
          home: const SplashScreen(),
        );
      },
    );
  }
}
