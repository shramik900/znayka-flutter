import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/screen_time_guard.dart';
import '../screens/home/home_screen.dart';

class ZnaykaApp extends StatelessWidget {
  const ZnaykaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Знайка',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
        builder: (context, child) => ScreenTimeGuard(
          child: child ?? const SizedBox.shrink(),
        ),
      );
}
