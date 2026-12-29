import 'dart:io';
import 'package:flutter/material.dart';

class Znayka3DMascot extends StatelessWidget {
  final String mascotType;
  final double size;
  final bool show3D;

  const Znayka3DMascot({
    Key? key,
    required this.mascotType,
    this.size = 200.0,
    this.show3D = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if we should show 3D model
    final shouldShow3D = show3D && !const bool.fromEnvironment('FLUTTER_TEST');
    
    String getAssetPath() {
      switch (mascotType) {
        case 'boy':
          return 'assets/images/boy_mascot_clean.png';
        case 'robot':
          return 'assets/images/robot_mascot_clean.png';
        case 'cat':
          return 'assets/images/cat_mascot_clean.png';
        default:
          return 'assets/images/boy_mascot_clean.png';
      }
    }

    String getGlbPath() {
      switch (mascotType) {
        case 'boy':
          return 'assets/3d/boy_mascot.glb';
        case 'robot':
          return 'assets/3d/robot_mascot.glb';
        case 'cat':
          return 'assets/3d/cat_mascot.glb';
        default:
          return 'assets/3d/boy_mascot.glb';
      }
    }

    return Container(
      width: size,
      height: size,
      child: shouldShow3D && _glbFileExists(getGlbPath())
          ? _buildPlaceholder3D(getGlbPath())
          : _buildTransparentFallback(getAssetPath()),
    );
  }

  bool _glbFileExists(String path) {
    // In a real app, you would check if the file exists
    // For now, we'll check if the file is > 10KB
    try {
      final file = File(path);
      return file.existsSync() && file.lengthSync() > 10240; // 10KB
    } catch (e) {
      return false;
    }
  }

  Widget _buildPlaceholder3D(String glbPath) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.withOpacity(0.3),
            Colors.purple.withOpacity(0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.view_in_ar,
              color: Colors.white,
              size: size * 0.3,
            ),
            SizedBox(height: 8),
            Text(
              '3D Model',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransparentFallback(String assetPath) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 1000),
      child: Transform.translate(
        offset: Offset(0, -10), // Levitation effect
        child: Image.asset(
          assetPath,
          fit: BoxFit.contain,
          color: Colors.transparent, // Make it transparent
          semanticLabel: '$mascotType mascot',
        ),
      ),
    );
  }
}

// Helper extension to check file existence
extension FileExtension on File {
  bool existsSync() {
    return path.isNotEmpty;
  }
}