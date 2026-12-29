import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:znayka/games/game_ui.dart';
import 'package:znayka/theme/app_theme.dart';
import 'package:znayka/widgets/3d_card.dart';
import 'package:znayka/widgets/feedback_effects.dart';
import 'package:znayka/widgets/fitted_grid.dart';

class _HistoryEvent {
  final String year;
  final String title;
  final IconData icon;

  const _HistoryEvent({
    required this.year,
    required this.title,
    required this.icon,
  });
}

class _HistoryRound {
  final List<_HistoryEvent> ordered;
  final List<int> displayOrder;

  const _HistoryRound({required this.ordered, required this.displayOrder});
}

/// «История по порядку»: нажимаем на карточки событий в хронологическом порядке.
class HistoryOrderGame extends StatefulWidget {
  final String asset;

  const HistoryOrderGame({super.key, required this.asset});

  @override
  State<HistoryOrderGame> createState() => _HistoryOrderGameState();
}

class _HistoryOrderGameState extends State<HistoryOrderGame> {
  static const List<_HistoryRound> _rounds = [
    _HistoryRound(
      ordered: [
        _HistoryEvent(
          year: '988',
          title: 'Крещение Руси',
          icon: Icons.church_rounded,
        ),
        _HistoryEvent(
          year: '1147',
          title: 'Первое упоминание Москвы',
          icon: Icons.location_city_rounded,
        ),
        _HistoryEvent(
          year: '1380',
          title: 'Куликовская битва',
          icon: Icons.shield_rounded,
        ),
        _HistoryEvent(
          year: '1703',
          title: 'Основание Санкт-Петербурга',
          icon: Icons.directions_boat_rounded,
        ),
      ],
      displayOrder: [2, 0, 3, 1],
    ),
    _HistoryRound(
      ordered: [
        _HistoryEvent(
          year: '1812',
          title: 'Бородинское сражение',
          icon: Icons.flag_rounded,
        ),
        _HistoryEvent(
          year: '1945',
          title: 'Победа в Великой Отечественной войне',
          icon: Icons.celebration_rounded,
        ),
        _HistoryEvent(
          year: '1961',
          title: 'Полёт Юрия Гагарина',
          icon: Icons.rocket_launch_rounded,
        ),
        _HistoryEvent(
          year: '1980',
          title: 'Олимпиада в Москве',
          icon: Icons.emoji_events_rounded,
        ),
      ],
      displayOrder: [2, 0, 3, 1],
    ),
  ];

  static const _palette = [
    LinearGradient(
      colors: [Color(0xFF47A6FF), Color(0xFF0F63E8)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    AppTheme.purpleGradient,
    AppTheme.orangeGradient,
    AppTheme.greenGradient,
  ];

  static const _defaultHint = 'Нажимай на события в хронологическом порядке';

  int _round = 0;
  int _nextExpected = 0;
  final Map<int, int> _placed = {};
  int _score = 0;
  bool _locked = false;
  bool _finished = false;
  bool _wrongGlow = false;
  int _shakeTick = 0;
  String _message = _defaultHint;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tapEvent(int displayIndex) {
    if (_locked || _finished || _placed.containsKey(displayIndex)) return;
    final round = _rounds[_round];
    final chronologicalIndex = round.displayOrder[displayIndex];
    _timer?.cancel();
    if (chronologicalIndex == _nextExpected) {
      HapticFeedback.mediumImpact();
      final event = round.ordered[chronologicalIndex];
      setState(() {
        _placed[displayIndex] = _nextExpected + 1;
        _nextExpected++;
        _wrongGlow = false;
        if (_nextExpected >= round.ordered.length) {
          _locked = true;
          _score += 60;
          _message = 'Хронология восстановлена! +60 очков';
        } else {
          _message = 'Верно: ${event.year} год — ${event.title}';
        }
      });
      if (_locked) {
        showCelebration(context, particles: 30);
        _timer = Timer(const Duration(milliseconds: 1250), _nextRound);
      }
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _wrongGlow = true;
        _shakeTick++;
        _message = 'Пока не по порядку. Вспомни, что было раньше';
      });
      _timer = Timer(const Duration(milliseconds: 780), () {
        if (!mounted) return;
        setState(() => _wrongGlow = false);
      });
    }
  }

  void _resetRound() {
    if (_locked || _finished) return;
    _timer?.cancel();
    setState(() {
      _placed.clear();
      _nextExpected = 0;
      _wrongGlow = false;
      _message = _defaultHint;
    });
  }

  void _nextRound() {
    if (!mounted) return;
    if (_round + 1 >= _rounds.length) {
      setState(() {
        _finished = true;
        _locked = false;
      });
      showCelebration(context, particles: 40);
      return;
    }
    setState(() {
      _round++;
      _placed.clear();
      _nextExpected = 0;
      _locked = false;
      _wrongGlow = false;
      _message = _defaultHint;
    });
  }

  void _restart() {
    _timer?.cancel();
    setState(() {
      _round = 0;
      _score = 0;
      _finished = false;
      _locked = false;
      _wrongGlow = false;
      _placed.clear();
      _nextExpected = 0;
      _message = _defaultHint;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return GameResultView(
        title: 'Хронология восстановлена!',
        subtitle: 'Ты отлично знаешь историю',
        score: _score,
        asset: widget.asset,
        onRestart: _restart,
      );
    }
    return Column(
      children: [
        GameHud(
          label: 'Порядок ${_round + 1} из ${_rounds.length}',
          score: _score,
          trailing: HudIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Сбросить порядок',
            onTap: _resetRound,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: LayoutBuilder(
            builder: (context, c) {
              final landscape = c.maxWidth > c.maxHeight;
              final grid = ShakeEffect(
                trigger: _shakeTick,
                glow: _wrongGlow,
                child: FittedGrid(
                  itemCount: 4,
                  crossAxisCount: 2,
                  spacing: 6,
                  itemBuilder: (context, displayIndex) =>
                      _buildEventCard(displayIndex),
                ),
              );
              if (landscape) {
                return Row(
                  children: [
                    Expanded(flex: 4, child: _buildInfo(compact: false)),
                    const SizedBox(width: 8),
                    Expanded(flex: 6, child: grid),
                  ],
                );
              }
              return Column(
                children: [
                  Expanded(flex: 3, child: _buildInfo(compact: true)),
                  const SizedBox(height: 6),
                  Expanded(flex: 7, child: grid),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildInfo({required bool compact}) {
    final progressText = 'Отмечено: ${_placed.length} из 4';
    final message = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        _message,
        maxLines: 2,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: _locked
              ? const Color(0xFF14833B)
              : _wrongGlow
                  ? const Color(0xFFD32F2F)
                  : AppTheme.textMuted,
        ),
      ),
    );
    const title = Text(
      'Расставь события по порядку',
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: AppTheme.textDark,
        height: 1.1,
      ),
    );
    final progress = Text(
      progressText,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: AppTheme.accentOrange,
      ),
    );

    if (compact) {
      return Card3D(
        padding: const EdgeInsets.all(8),
        radius: 20,
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF7EC), Color(0xFFFFE2BF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 104,
              height: 84,
              child: GameImage(
                asset: widget.asset,
                radius: 14,
                tint: AppTheme.accentOrange,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FittedBox(fit: BoxFit.scaleDown, child: title),
                  const SizedBox(height: 2),
                  message,
                  const SizedBox(height: 2),
                  progress,
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Card3D(
      padding: const EdgeInsets.all(8),
      radius: 22,
      gradient: const LinearGradient(
        colors: [Color(0xFFFFF7EC), Color(0xFFFFE2BF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      child: Column(
        children: [
          Expanded(
            child: GameImage(
              asset: widget.asset,
              radius: 14,
              tint: AppTheme.accentOrange,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                title,
                const SizedBox(height: 2),
                SizedBox(width: 250, child: message),
                const SizedBox(height: 2),
                progress,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(int displayIndex) {
    final round = _rounds[_round];
    final eventIndex = round.displayOrder[displayIndex];
    final event = round.ordered[eventIndex];
    final order = _placed[displayIndex];
    final placed = order != null;
    return Card3D(
      padding: const EdgeInsets.all(6),
      radius: 18,
      gradient: placed ? AppTheme.greenGradient : _palette[eventIndex % 4],
      onTap: placed || _locked ? null : () => _tapEvent(displayIndex),
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: 156,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(event.icon, color: Colors.white, size: 40),
                      const SizedBox(height: 3),
                      Text(
                        event.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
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
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.24),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.55),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          placed ? '${event.year} год' : 'Нажми по порядку',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (placed)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFF1FC96B), width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '$order',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF14833B),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
