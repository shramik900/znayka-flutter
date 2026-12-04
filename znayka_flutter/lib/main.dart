import 'package:flutter/material.dart';
import 'app/znayka_app.dart';
import 'core/services/save_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Do not lock the device orientation: the responsive UI adapts to rotation.
  await SaveManager.instance.init();
  runApp(const ZnaykaApp());
}
