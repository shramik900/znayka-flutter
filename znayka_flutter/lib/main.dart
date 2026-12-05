import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app/znayka_app.dart';
import 'core/services/save_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SaveManager.instance.init();
  runApp(const ZnaykaApp());
}
