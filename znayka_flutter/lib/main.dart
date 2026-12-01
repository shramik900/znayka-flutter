import 'package:flutter/material.dart';
import 'app/znayka_app.dart';
import 'core/services/save_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SaveManager.instance.init();
  runApp(const ZnaykaApp());
}
