import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/progress_indicator.dart';

class _BlitzQuestion {
  final String prompt;
  final List<String> options;
  final String correct;

  const _BlitzQuestion({
    required this.prompt,
    required this.options,
    required this.correct,
  });
}

/// «И многое другое…»: быстрый блиц-турнир на время.
class BlitzGame extends StatefulWidget {
  final String asset;

  const BlitzGame({super.key, required this.asset});

  @override
  State<BlitzGame> createState() => _BlitzGameState();
}

class _BlitzGameState extends State<BlitzGame> {
  static const double _limit = 8.0;
  static const String _readyMessage = 'Успей ответить!';

  static const List<_BlitzQuestion> _questions = [
    _BlitzQuestion(
      prompt: 'Сколько будет 7 × 8?',
      options: ['54', '56', '48', '64'],
      correct: '56',
    ),
    _BlitzQuestion(
      prompt: 'Столица России?',
      options: ['Москва', 'Казань', 'Санкт-Петербург', 'Самара'],
      correct: 'Москва',
    ),
    _BlitzQuestion(
      prompt: 'Сколько планет в Солнечной системе?',
      options: ['7', '8', '9', '10'],
      correct: '8',
    ),
    _BlitzQuestion(
      prompt: 'Какая формула у воды?',
      options: ['H₂O', 'CO₂', 'O₂', 'NaCl'],
      correct: 'H₂O',
    ),
    _BlitzQuestion(
      prompt: 'Кто написал «Туган тел»?',
      options: [
        'Габдулла Тукай',
        'А. С. Пушкин',
        'М. Ю. Лермонтов',
        'Л. Н. Толстой',
      ],
      correct: 'Габдулла Тукай',
    ),
    _BlitzQuestion(
      prompt: 'Сколько букв в татарском алфавите?',
      options: ['33', '36', '39', '42'],
      correct: '39',
    ),
  ];

  int _index = 0;
  int _score = 0;
  int _correctCount = 0;
  double _timeLeft = _limit;
  String? _selected;
  bool _locked = false;
  bool _finished = false;
  bool _wrongGlow = false;
  int _shakeTick = 0;
  String _message = _readyMessage;
  Timer? _tickTimer;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    _startTicking();
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  void _startTicking() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _locked || _finished) return;
      if (_timeLeft <= 0.1) {
        _timeOut();
        return;
      }
      setState(() {
        _timeLeft = (_timeLeft - 0.1).clamp(0.0, _limit);
      });
    });
  }

  void _timeOut() {
    if (_locked || _finished) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _timeLeft = 0;
      _locked = true;
      _selected = null;
      _wrongGlow = true;
      _shakeTick++;
      _message = 'Время вышло!';
    });
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 800), _nextQuestion);
  }

  void _choose(String option) {
    if (_locked || _finished) return;
    final question = _questions[_index];
    _advanceTimer?.cancel();
    if (option == question.correct) {
      HapticFeedback.mediumImpact();
      setState(() {
        _selected = option;
        _locked = true;
        _wrongGlow = false;
        _score += 20;
        _correctCount++;
        _message = 'Верно! +20 очков';
      });
      showCelebration(context, particles: 18);
      _advanceTimer =
          Timer(const Duration(milliseconds: 520), _nextQuestion);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _selected = option;
        _locked = true;
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Неверно! Правильно: ${question.correct}';
      });
      _advanceTimer =
          Timer(const Duration(milliseconds: 750), _nextQuestion);
    }
  }

  void _nextQuestion() {
    if (!mounted) return;
    _advanceTimer?.cancel();
    if (_index + 1 >= _questions.length) {
      _tickTimer?.cancel();
      setState(() {
        _finished = true;
        _locked = false;
        _wrongGlow = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _locked = false;
      _wrongGlow = false;
      _timeLeft = _limit;
      _message = _readyMessage;
    });
  }

  void _restart() {
    _tickTimer?.cancel();
    _advanceTimer?.cancel();
    setState(() {
      _index = 0;
      _score = 0;
      _correctCount = 0;
      _timeLeft = _limit;
      _selected = null;
      _locked = false;
      _finished = false;
      _wrongGlow = false;
      _message = _readyMessage;
    });
    _startTicking();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      final total = _questions.length;
      final percent = (100 * _correctCount / total).round();
      return GameResultView(
        title: 'Блиц завершён!',
        subtitle: 'Правильных ответов: $_correctCount из $total',
        score: _score,
        progress: _correctCount / total,
        progressText: '$percent%',
        progressColor: AppTheme.accentOrange,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    final question = _questions[_index];
    final urgent = _timeLeft < 3;
    return Column(
      children: [
        GameHud(
          label: 'Блиц ${_index + 1} из ${_questions.length}',
          score: _score,
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 2,
          child: Card3D(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            radius: 20,
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 17,
                      color: urgent
                          ? const Color(0xFFFF5252)
                          : const Color(0xFFFF8A1F),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_timeLeft.toStringAsFixed(1)} с',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: urgent
                            ? const Color(0xFFD32F2F)
                            : AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LinearProgress3D(
                        progress: (_timeLeft / _limit).clamp(0.0, 1.0),
                        height: 8,
                        progressColor: urgent
                            ? const Color(0xFFFF5252)
                            : const Color(0xFFFF8A1F),
                        animate: false,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        question.prompt,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                          height: 1.08,
                        ),
                      ),
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _message,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: _correctCount > 0 && _locked && !_wrongGlow
                          ? const Color(0xFF14833B)
                          : _wrongGlow
                              ? const Color(0xFFD32F2F)
                              : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          flex: 5,
          child: ShakeEffect(
            trigger: _shakeTick,
            glow: _wrongGlow,
            child: FittedGrid(
              itemCount: question.options.length,
              crossAxisCount: 2,
              spacing: 6,
              itemBuilder: (context, i) {
                final option = question.options[i];
                final isCorrectTile = _locked && option == question.correct;
                final isWrongTile = _wrongGlow && _selected == option;
                return Card3D(
                  padding: const EdgeInsets.all(5),
                  radius: 16,
                  gradient: isCorrectTile
                      ? AppTheme.greenGradient
                      : isWrongTile
                          ? AppTheme.crimsonGradient
                          : AppTheme.skyButtonGradient,
                  onTap: _locked ? null : () => _choose(option),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: 140,
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.08,
                            shadows: [
                              Shadow(
                                color: Color(0x66000000),
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
