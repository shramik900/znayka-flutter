import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/models/subject_model.dart';
import 'package:znayka/state/app_state.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/theme/znayka_theme.dart';
import 'package:znayka/widgets/arcade_button.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';
import 'package:znayka/widgets/progress_indicator.dart';
import 'package:znayka/widgets/safe_3d_asset.dart';
import 'package:znayka/widgets/znayka_3d_ui.dart';
import 'package:znayka/widgets/znayka_scaffold.dart';

class QuizScreen extends StatefulWidget {
  final Subject subject;
  final Lesson lesson;

  const QuizScreen({
    super.key,
    required this.subject,
    required this.lesson,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int _secondsPerQuestion = 45;

  int _index = 0;
  int _score = 0;
  int _correctCount = 0;
  int _timeLeft = _secondsPerQuestion;
  String? _selected;
  bool _locked = false;
  bool _correctSelected = false;
  bool _wrongGlow = false;
  bool _done = false;
  bool _rewarded = false;
  int _shakeTick = 0;
  Timer? _timer;
  Timer? _advanceTimer;

  List<Question> get _questions => widget.lesson.questions;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _advanceTimer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _locked || _done) return;
      if (_timeLeft > 1) {
        setState(() => _timeLeft--);
      } else {
        setState(() => _timeLeft = 0);
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    if (_locked || _done) return;
    HapticFeedback.heavyImpact();
    setState(() {
      _locked = true;
      _wrongGlow = true;
      _selected = null;
      _shakeTick++;
    });
    _timer?.cancel();
    _advanceTimer?.cancel();
    _advanceTimer = Timer(const Duration(milliseconds: 900), _nextQuestion);
  }

  void _choose(String option) {
    if (_locked || _done) return;
    final question = _questions[_index];
    if (option == question.correctAnswer) {
      HapticFeedback.mediumImpact();
      setState(() {
        _selected = option;
        _locked = true;
        _correctSelected = true;
        _wrongGlow = false;
        _score += 50;
        _correctCount++;
      });
      _timer?.cancel();
      showCelebration(context);
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 1000), _nextQuestion);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _selected = option;
        _correctSelected = false;
        _wrongGlow = true;
        _shakeTick++;
      });
      _advanceTimer?.cancel();
      _advanceTimer = Timer(const Duration(milliseconds: 480), () {
        if (!mounted) return;
        setState(() {
          _wrongGlow = false;
          if (!_correctSelected) _selected = null;
        });
      });
    }
  }

  void _nextQuestion() {
    if (!mounted) return;
    _advanceTimer?.cancel();
    if (_index + 1 >= _questions.length) {
      _timer?.cancel();
      if (!_rewarded) {
        _rewarded = true;
        AppState.instance.recordQuizCompletion(
          correct: _correctCount,
          total: _questions.length,
          subjectId: widget.subject.id,
        );
      }
      setState(() => _done = true);
      if (_correctCount > 0) showCelebration(context);
      return;
    }
    setState(() {
      _index++;
      _selected = null;
      _locked = false;
      _correctSelected = false;
      _wrongGlow = false;
      _timeLeft = _secondsPerQuestion;
    });
    _startTimer();
  }

  void _restart() {
    _advanceTimer?.cancel();
    setState(() {
      _index = 0;
      _score = 0;
      _correctCount = 0;
      _timeLeft = _secondsPerQuestion;
      _selected = null;
      _locked = false;
      _correctSelected = false;
      _wrongGlow = false;
      _done = false;
      _rewarded = false;
    });
    _startTimer();
  }

  @override
  Widget build(BuildContext context) {
    return ZnaykaScaffold(
      body: LayoutBuilder(
        builder: (context, c) {
          if (_done) return _buildResult(context);
          final isLandscape = c.maxWidth > c.maxHeight;
          final content = _buildQuizContent(context, isLandscape);
          if (!isLandscape) return content;
          return Row(
            children: [
              Expanded(flex: 4, child: content),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Safe3DAsset(
                    path: 'assets/images/boy_robot.png',
                    fallbackIcon: Icons.science,
                    size: 80,
                    glowColor: ZnaykaTheme.neonCyan,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuizContent(BuildContext context, bool isLandscape) {
    final question = _questions[_index];
    final total = _questions.length;
    final progress = _timeLeft / _secondsPerQuestion;
    final timerColor = _timeLeft > 15
        ? const Color(0xFF23C16B)
        : (_timeLeft > 7 ? AppTheme.accentOrange : AppTheme.accentRed);

    return Column(
      children: [
        // Комбо-бейдж
        if (_correctCount > 1)
          Container(
            height: 30,
            margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Colors.orange,
                  Colors.deepOrange,
                  Colors.red,
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withValues(alpha: 0.5),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  'Комбо x$_correctCount',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        SizedBox(
          height: isLandscape ? 34 : 40,
          child: Container(
            decoration: BoxDecoration(
              color: ZnaykaTheme.glassFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ZnaykaTheme.glassBorder),
              boxShadow: ZnaykaTheme.glassShadows,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Задание ${_index + 1} из $total',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: ZnaykaTheme.textDark,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 19),
                const SizedBox(width: 2),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Очки: $_score',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: ZnaykaTheme.textDark,
                    ),
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 5),
        Expanded(
          flex: 3,
          child: Container(
            decoration: BoxDecoration(
              color: ZnaykaTheme.glassFill,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: ZnaykaTheme.glassBorder),
              boxShadow: ZnaykaTheme.glassShadows,
            ),
            padding: const EdgeInsets.all(8),
            child: LayoutBuilder(
              builder: (context, qc) {
                final robotSpace = isLandscape ? 14.0 : 72.0;
                final question = Center(
                  child: Text(
                    _questions[_index].text,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: ZnaykaTheme.textDark,
                      height: 1.15,
                    ),
                  ),
                );
                if (isLandscape) return question;
                return Row(
                  children: [
                    Expanded(child: question),
                    const SizedBox(width: 4),
                    Safe3DAsset(
                      path: 'assets/images/boy_robot.png',
                      fallbackIcon: Icons.science,
                      size: 58,
                      glowColor: ZnaykaTheme.neonCyan,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 5),
        Expanded(
          flex: 6,
          child: ShakeEffect(
            trigger: _shakeTick,
            glow: _wrongGlow,
            child: FittedGrid(
              itemCount: question.options.length,
              crossAxisCount: 2,
              spacing: 8,
              itemBuilder: (context, i) {
                final option = question.options[i];
                final isWrong = _selected == option && !_correctSelected;
                final isRight = _correctSelected && option == question.correctAnswer;
                final gradient = isRight
                    ? AppTheme.greenGradient
                    : isWrong
                        ? AppTheme.crimsonGradient
                        : AppTheme.sapphireGradient;
                return Container(
                  key: ValueKey('answer_$i'),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: gradient,
                    boxShadow: [
                      BoxShadow(
                        color: gradient is LinearGradient
                            ? (gradient as LinearGradient).colors.last.withOpacity(0.4)
                            : Colors.black.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _choose(option),
                      child: Center(
                        child: Text(
                          option,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: Color(0x0D1B2A),
                            height: 1.1,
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
        const SizedBox(height: 5),
        SizedBox(
          height: isLandscape ? 32 : 38,
          child: Container(
            decoration: BoxDecoration(
              color: ZnaykaTheme.glassFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: ZnaykaTheme.glassBorder),
              boxShadow: ZnaykaTheme.glassShadows,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            child: Row(
              children: [
                Icon(Icons.timer_outlined, size: 18, color: timerColor),
                const SizedBox(width: 4),
                Text(
                  '00:${_timeLeft.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: timerColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LinearProgress3D(
                    progress: progress,
                    height: 9,
                    progressColor: timerColor,
                    animate: false,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final total = _questions.length;
    final percent = total == 0 ? 0 : (_correctCount / total * 100).round();
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 520,
          child: Container(
            decoration: BoxDecoration(
              color: ZnaykaTheme.glassFill,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: ZnaykaTheme.glassBorder),
              boxShadow: ZnaykaTheme.glassShadows,
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Викторина завершена!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: ZnaykaTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                CircularProgress3D(
                  progress: total == 0 ? 0 : _correctCount / total,
                  size: 104,
                  strokeWidth: 11,
                  progressColor: const Color(0xFF23C16B),
                  text: '$percent%',
                  textStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: ZnaykaTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Правильных ответов: $_correctCount из $total',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: ZnaykaTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Набранные очки: $_score',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFE6A100),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: Arcade3DButton(
                          label: 'Пройти ещё раз',
                          gradient: AppTheme.orangeGradient,
                          height: 44,
                          icon: Icons.refresh_rounded,
                          onTap: _restart,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 44,
                        child: Arcade3DButton(
                          label: 'К урокам',
                          gradient: AppTheme.sapphireGradient,
                          height: 44,
                          icon: Icons.arrow_back_rounded,
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}