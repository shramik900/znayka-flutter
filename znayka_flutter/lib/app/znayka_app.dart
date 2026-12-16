import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/screen_time_guard.dart';
import '../screens/home/home_screen.dart';

class ZnaykaApp extends StatelessWidget {
  const ZnaykaApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Портрет и альбом разрешены: на Android манифест также без жёсткого
    // screenOrientation (см. android/app/src/main/AndroidManifest.xml).
    SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]).ignore();
    return MaterialApp(
      title: 'Знайка',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
      builder: (context, child) => ScreenTimeGuard(
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
