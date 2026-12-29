import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../widgets/game_app_bar.dart';
import '../../widgets/pixar_sky_background.dart';

class PreschoolMusicScreen extends StatelessWidget {
  const PreschoolMusicScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: null,
      body: SafeArea(
        child: Column(
          children: [
            const Text('Музыкальная туманность'),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
