import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/core/services/voice_manager.dart';
import 'package:znayka/theme/app_theme.dart';

/// Интерактивный говорящий маскот с тактильной обратной связью
class InteractiveMascot extends StatefulWidget {
  final String mascotType;
  final String message;
  final VoidCallback? onTap;
  final double size;

  const InteractiveMascot({
    super.key,
    required this.mascotType,
    required this.message,
    this.onTap,
    this.size = 80.0,
  });

  @override
  State<InteractiveMascot> createState() => _InteractiveMascotState();
}

class _InteractiveMascotState extends State<InteractiveMascot>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _pulseController;
  late AnimationController _speechBubbleController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _speechBubbleAnimation;
  bool _isAnimating = false;
  bool _showSpeechBubble = false;
  String _currentMessage = '';

  @override
  void initState() {
    super.initState();
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _speechBubbleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _speechBubbleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _speechBubbleController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    _pulseController.dispose();
    _speechBubbleController.dispose();
    super.dispose();
  }

  void _onTap() {
    // Тактильная обратная связь
    HapticFeedback.lightImpact();

    // Анимация подпрыгивания
    _bounceController.forward().then((_) {
      _bounceController.reverse();
    });

    // Анимация пульсации
    _pulseController.forward().then((_) {
      _pulseController.reverse();
    });

    // Показ сообщения
    setState(() {
      _showSpeechBubble = true;
      _currentMessage = widget.message;
    });

    // Озвучка сообщения
    _speakMessage();

    // Скрытие сообщения через 3 секунды
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSpeechBubble = false;
        });
      }
    });

    // Вызов колбека если есть
    widget.onTap?.call();
  }

  void _speakMessage() {
    switch (widget.mascotType) {
      case 'boy':
        VoiceManager.instance.speak(_currentMessage, character: VoiceCharacter.znayka);
        break;
      case 'robot':
        VoiceManager.instance.speak(_currentMessage, character: VoiceCharacter.robot);
        break;
      case 'cat':
        VoiceManager.instance.speak(_currentMessage, character: VoiceCharacter.cat);
        break;
      default:
        VoiceManager.instance.speak(_currentMessage);
    }
  }

  String _getAssetPath() {
    switch (widget.mascotType) {
      case 'boy':
        return 'assets/images/boy_graduate.png';
      case 'robot':
        return 'assets/images/robot_quiz.png';
      case 'cat':
        return 'assets/images/cat_mascot.png';
      default:
        return 'assets/images/boy_graduate.png';
    }
  }

  Color _getMascotColor() {
    switch (widget.mascotType) {
      case 'boy':
        return Colors.blue;
      case 'robot':
        return Colors.grey;
      case 'cat':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Анимированный контейнер маскота
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Transform.scale(
                scale: _pulseAnimation.value,
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 1.0,
                      colors: [
                        _getMascotColor(),
                        _getMascotColor().withValues(alpha: 0.7),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _getMascotColor().withValues(alpha: 0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: AnimatedBuilder(
                    animation: _bounceController,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -_bounceAnimation.value * 20),
                        child: ClipOval(
                          child: Image.asset(
                            _getAssetPath(),
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.emoji_people_rounded,
                                size: widget.size * 0.8,
                                color: Colors.white,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          // Речевое облачко
          if (_showSpeechBubble)
            Positioned(
              top: -60,
              child: AnimatedBuilder(
                animation: _speechBubbleController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _speechBubbleAnimation.value,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _getMascotColor(), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Text(
                        _currentMessage,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _getMascotColor(),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Вспомогательный виджет для HoloProjectorMascot с интерактивностью
class HoloProjectorMascot extends InteractiveMascot {
  final String mascotType;
  final String message;
  final VoidCallback? onTap;
  final double size;

  const HoloProjectorMascot({
    super.key,
    required this.mascotType,
    required this.message,
    this.onTap,
    this.size = 80.0,
  }) : super(
          mascotType: mascotType,
          message: message,
          onTap: onTap,
          size: size,
        );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 1.0,
          colors: [
            Colors.blue.withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const SizedBox.shrink(),
    );
  }
}