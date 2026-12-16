import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/services/voice_manager.dart';
import '../../core/services/save_manager.dart';
import '../../core/widgets/clay_card.dart';
import '../../core/widgets/clay_button.dart';
import '../../core/theme/app_theme.dart';
import 'arcade_game_screen.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    const _gamePng = <String, String>{
      'Дробный Слайсер':
          'assets/images/figma/d76336e1c5f5419a88ed083549fc1fbe640ced95.png',
      'Алхимик Элементов':
          'assets/images/figma/fa58b801baa971501f34de1fb27dcff37574a5f0.png',
      'Словесный Паркур':
          'assets/images/figma/46c07f9032845d7e0a96da2e7b6565066459eca0.png',
      'Машина Времени':
          'assets/images/figma/9a2cbf6efb06ad19047562c2e8c6c883733ae530.png',
      'Код Робота':
          'assets/images/figma/1c31d8ce71d3800c4a4dc5b1e1e7f7deeb602739.png',
    };
    const _robotHeaderPng =
        'assets/images/figma/b9e4942a4621afff5760910a3fc9e43a582b0ecd.png';
    final games = <(String, String, Color)>[
      ('Дробный Слайсер', 'Разрезай пиццу и собирай доли', Color(0xFF368EE8)),
      (
        'Алхимик Элементов',
        'Смешивай реагенты в лаборатории',
        Color(0xFF48B98A)
      ),
      ('Словесный Паркур', 'Беги и собирай буквы', Color(0xFFFF9B45)),
      ('Машина Времени', 'Собирай события на шкале времени', Color(0xFF9278DE)),
      ('Код Робота', 'Программируй маршрут робота', Color(0xFF36AFC0)),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      ClayCard(
          color: const Color(0xFF287FC4),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                    width: 62,
                    height: 62,
                    child: Image.asset('assets/images/3d/robot_white.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, __, ___) => Image.asset(
                            _robotHeaderPng,
                            fit: BoxFit.contain)))),
            SizedBox(height: 8),
            Text('Большая игровая площадка',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900)),
            Text(
                'Все пять приключений открыты! Играй, экспериментируй и собирай звёзды.',
                style: TextStyle(color: Colors.white)),
          ])),
      const SizedBox(height: 18),
      const Text('ВЫБИРАЙ ПРИКЛЮЧЕНИЕ',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12),
      for (var i = 0; i < games.length; i++)
        Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: ClayCard(
                color: games[i].$3,
                onTap: () {
                  if (i == 0) {
                    Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => const FractionGameScreen()));
                  } else {
                    Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                            builder: (_) => ArcadeGameScreen(gameIndex: i)));
                  }
                },
                child: Row(children: [
                  Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.24),
                          borderRadius: BorderRadius.circular(19),
                          border:
                              Border.all(color: Colors.white70, width: 1.5)),
                      child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Image.asset(_gamePng[games[i].$1]!,
                              fit: BoxFit.contain))),
                  const SizedBox(width: 13),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(games[i].$1,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                fontSize: 17)),
                        Text(games[i].$2,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        const SizedBox(height: 5),
                        const Text('Карта уровней • звёзды • награды',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                                fontWeight: FontWeight.w700)),
                      ])),
                  const Icon(Icons.play_circle_fill_rounded,
                      color: Colors.white, size: 32),
                ]))),
      const SizedBox(height: 6),
      ClayCard(
          color: const Color(0xFFEAF3FF),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(children: [
            const Expanded(
                child: Text('Учись играя!',
                    style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF17345F)))),
            const Icon(Icons.sports_esports_rounded,
                color: Color(0xFF1689F5), size: 28),
            const SizedBox(width: 8),
            Text('⭐ ${SaveManager.instance.stars}',
                style: const TextStyle(fontWeight: FontWeight.w900))
          ])),
    ]);
  }
}

class FractionGameScreen extends StatefulWidget {
  const FractionGameScreen({super.key});
  @override
  State<FractionGameScreen> createState() => _FractionGameScreenState();
}

class _FractionGameScreenState extends State<FractionGameScreen> {
  static const targets = [2, 3, 4, 6];
  int level = 0, score = 0, combo = 0;
  final cuts = <double>[];
  final trail = <Offset>[];
  Offset? start, last;
  bool done = false, wrong = false;
  String message = 'Проведи ножом через центр пиццы от края до края!';
  int get parts => targets[level];
  String get fraction => '1/$parts';
  int get requiredCuts => parts == 2
      ? 1
      : parts == 3
          ? 3
          : parts ~/ 2;

  void finishCut(Size size) {
    if (done || start == null || last == null) return;
    final center = Offset(size.width / 2, size.height / 2),
        radius = size.shortestSide * .43;
    final a = start! - center,
        b = last! - center,
        mid = Offset((start!.dx + last!.dx) / 2, (start!.dy + last!.dy) / 2);
    final radial = parts == 3;
    if (radial) {
      final endpoint = a.distance > b.distance ? a : b;
      final near = a.distance < b.distance ? a : b;
      if (endpoint.distance < radius * .68 || near.distance > radius * .28) {
        setState(() => message = 'Для трёх долек веди нож от центра к краю.');
        return;
      }
    } else if ((mid - center).distance > radius * .2) {
      setState(
          () => message = 'Смотри на пунктир: веди нож через центр пиццы.');
      return;
    } else if (a.distance < radius * .68 || b.distance < radius * .68) {
      setState(() => message = 'Проведи разрез от края до края через центр.');
      return;
    }
    var angle = math.atan2((radial ? (a.distance > b.distance ? a : b) : a).dy,
        (radial ? (a.distance > b.distance ? a : b) : a).dx);
    if (radial) {
      angle = (angle % (math.pi * 2) + math.pi * 2) % (math.pi * 2);
      final expected = [0.0, math.pi * 2 / 3, math.pi * 4 / 3];
      if ((angle - expected[cuts.length.clamp(0, 2).toInt()]).abs() > .42) {
        setState(() => message =
            'Следуй следующей пунктирной линии — так дольки будут равными.');
        return;
      }
    } else {
      angle = (angle % math.pi + math.pi) % math.pi;
      if (parts > 2) {
        final expected =
            List<double>.generate(requiredCuts, (i) => i * math.pi * 2 / parts);
        if ((angle - expected[cuts.length.clamp(0, requiredCuts - 1).toInt()])
                .abs() >
            .38) {
          setState(
              () => message = 'Совмести нож со следующей пунктирной линией.');
          return;
        }
      }
    }
    setState(() {
      cuts.add(angle);
      message = cuts.length >= requiredCuts
          ? 'Готово! Перетащи долю $fraction на тарелку.'
          : 'Отлично! Повтори движение по следующей пунктирной линии.';
    });
    if (cuts.length >= requiredCuts)
      VoiceManager.instance.speak(
          'Отлично! Пицца разделена. Перетащи одну долю на тарелку.',
          character: VoiceCharacter.owl);
  }

  void drop(String value) {
    if (value != fraction || cuts.length < requiredCuts || done) {
      setState(() {
        wrong = true;
        message = 'Почти! Сначала сделай нужные равные части.';
      });
      Future<void>.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => wrong = false);
      });
      return;
    }
    setState(() {
      done = true;
      score += 10 + combo * 5;
      combo++;
      message = 'Молодец! Ты собрал долю $fraction!';
    });
    VoiceManager.instance
        .speak('Молодец! Отличная работа!', character: VoiceCharacter.owl);
  }

  void reset() {
    cuts.clear();
    trail.clear();
    start = null;
    last = null;
    done = false;
    wrong = false;
    message = 'Проведи ножом через центр пиццы от края до края!';
  }

  void next() {
    if (level == targets.length - 1) {
      showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
                  title: const Text('Пицца спасена! 🎉'),
                  content: Text('Ты набрал $score очков. Отличная работа!'),
                  actions: [
                    ClayButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        child: const Text('В игры')),
                    ClayButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          setState(() {
                            level = 0;
                            score = 0;
                            combo = 0;
                            reset();
                          });
                        },
                        child: const Text('Ещё раз')),
                  ]));
      return;
    }
    setState(() {
      level++;
      reset();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const Text('Дробный Слайсер',
                style: TextStyle(fontWeight: FontWeight.w900)),
            actions: [
              Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Center(
                      child: Chip(
                          avatar: const Icon(Icons.star_rounded,
                              color: Colors.amber),
                          label: Text('$score'))))
            ]),
        body: Container(
            decoration: const BoxDecoration(
                gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFEAF5FF), Color(0xFFFFF4E9)])),
            child: SafeArea(child: LayoutBuilder(builder: (context, c) {
              final side = math
                  .min(c.maxWidth - 56, c.maxHeight * .47)
                  .clamp(140.0, 320.0)
                  .toDouble();
              return Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                  child: SingleChildScrollView(
                      child: Column(children: [
                    Row(children: [
                      Expanded(
                          child: Text(
                              'УРОВЕНЬ ' +
                                  (level + 1).toString() +
                                  ' ИЗ ' +
                                  targets.length.toString(),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900))),
                      Text('Комбо x' + (combo + 1).toString(),
                          style: const TextStyle(
                              color: Color(0xFFB36B25),
                              fontWeight: FontWeight.w900))
                    ]),
                    const SizedBox(height: 7),
                    ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                            value: (level + (done ? 1 : 0)) / targets.length,
                            minHeight: 9)),
                    const SizedBox(height: 12),
                    Text('Раздели пиццу на $parts равные части',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 19, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 5),
                    Text(message,
                        key: const ValueKey('fraction-game-message'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 13,
                            color: wrong ? Colors.red : AppTheme.muted,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Center(
                        child: GestureDetector(
                            key: const ValueKey('fraction-slice-surface'),
                            onPanStart: (d) {
                              setState(() {
                                start = d.localPosition;
                                last = d.localPosition;
                                trail
                                  ..clear()
                                  ..add(d.localPosition);
                              });
                            },
                            onPanUpdate: (d) {
                              setState(() {
                                last = d.localPosition;
                                trail.add(d.localPosition);
                                if (trail.length > 28) trail.removeAt(0);
                              });
                            },
                            onPanEnd: (d) {
                              finishCut(Size(side, side));
                              setState(() => trail.clear());
                            },
                            child: SizedBox(
                                width: side,
                                height: side,
                                child: CustomPaint(
                                    painter: PizzaPainter(
                                        cuts: cuts,
                                        done: done,
                                        parts: parts,
                                        trail: trail))))),
                    const SizedBox(height: 8),
                    Row(children: [
                      Expanded(
                          child: Draggable<String>(
                              key: const ValueKey('fraction-token'),
                              data: fraction,
                              maxSimultaneousDrags:
                                  done || cuts.length < requiredCuts ? 0 : 1,
                              feedback: FractionToken(value: fraction),
                              childWhenDragging: Opacity(
                                  opacity: .25,
                                  child: FractionToken(value: fraction)),
                              child: FractionToken(value: fraction))),
                      const SizedBox(width: 14),
                      Expanded(
                          child: DragTarget<String>(
                              key: const ValueKey('fraction-plate-target'),
                              onAcceptWithDetails: (d) => drop(d.data),
                              builder: (context, candidates, rejected) =>
                                  AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 180),
                                      height: 82,
                                      decoration: BoxDecoration(
                                          color: wrong
                                              ? const Color(0xFFFFE1E1)
                                              : const Color(0xFFDCEBFA),
                                          borderRadius:
                                              BorderRadius.circular(24),
                                          border: Border.all(
                                              color: candidates.isNotEmpty
                                                  ? Colors.green
                                                  : Colors.white,
                                              width: 3),
                                          boxShadow: const [
                                            BoxShadow(
                                                color: Color(0x22345A82),
                                                blurRadius: 12,
                                                offset: Offset(0, 6))
                                          ]),
                                      child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                                done
                                                    ? Icons.check_circle_rounded
                                                    : Icons.restaurant_rounded,
                                                size: 29,
                                                color: done
                                                    ? Colors.green
                                                    : AppTheme.blue),
                                            Text(
                                                done
                                                    ? 'На тарелке!'
                                                    : 'Тарелка',
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w900))
                                          ])))),
                    ]),
                    const SizedBox(height: 10),
                    if (done)
                      SizedBox(
                          width: double.infinity,
                          child: ClayButton(
                              key: const ValueKey('fraction-next'),
                              onPressed: next,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.arrow_forward_rounded,
                                        size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                        level == targets.length - 1
                                            ? 'Завершить игру'
                                            : 'Следующий уровень',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w900))
                                  ])))
                    else
                      const Text(
                          'Подсказка: веди нож по пунктирной линии. Дольки будут равными.',
                          style: TextStyle(
                              fontSize: 11, color: Color(0xFF74849B))),
                  ])));
            }))),
      );
}

class FractionToken extends StatelessWidget {
  const FractionToken({super.key, required this.value});
  final String value;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFFFFC45B), Color(0xFFFF963F)]),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [
            BoxShadow(
                color: Color(0x55B66B2E), blurRadius: 13, offset: Offset(0, 7))
          ]),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.touch_app_rounded, color: Colors.white),
        const SizedBox(width: 6),
        Text(value,
            style: const TextStyle(
                fontSize: 25, color: Colors.white, fontWeight: FontWeight.w900))
      ]));
}

class PizzaPainter extends CustomPainter {
  const PizzaPainter(
      {required this.cuts,
      required this.done,
      required this.parts,
      required this.trail});
  final List<double> cuts;
  final bool done;
  final int parts;
  final List<Offset> trail;
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2),
        r = size.shortestSide * .43,
        rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
        c.translate(0, 8),
        r + 5,
        Paint()
          ..color = const Color(0x333C4E68)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));
    canvas.drawCircle(
        c,
        r + 8,
        Paint()
          ..shader = const LinearGradient(
                  colors: [Color(0xFFFFD77A), Color(0xFFB96B30)])
              .createShader(rect.inflate(8)));
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = const RadialGradient(
              center: Alignment(-.3, -.35),
              colors: [
                Color(0xFFFFE8A6),
                Color(0xFFFFC45F),
                Color(0xFFE79A42)
              ]).createShader(rect));
    final guidePaint = Paint()
      ..color = const Color(0xAAFFFFFF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final guideCount = parts == 2
        ? 1
        : parts == 3
            ? 3
            : parts ~/ 2;
    for (var i = cuts.length; i < guideCount; i++) {
      final angle =
          parts == 3 ? i * math.pi * 2 / 3 : i * math.pi / (parts ~/ 2);
      final v = Offset(math.cos(angle), math.sin(angle));
      if (parts == 3) {
        _dashed(canvas, c, c + v * r * .96, guidePaint);
      } else {
        _dashed(canvas, c - v * r * .96, c + v * r * .96, guidePaint);
      }
    }
    for (var i = 0; i < 9; i++) {
      final a = i * math.pi * 2 / 9,
          p = c + Offset(math.cos(a), math.sin(a)) * r * .56;
      canvas.drawCircle(p, r * .065, Paint()..color = const Color(0xFFC94F43));
      canvas.drawCircle(p.translate(-2, -2), r * .018,
          Paint()..color = const Color(0xFFFFD9A2));
    }
    for (final a in cuts) {
      final v = Offset(math.cos(a), math.sin(a));
      final from = parts == 3 ? c : c - v * r;
      final to = c + v * r;
      final cutPaint = Paint()
        ..color = (done ? const Color(0xFF39A96B) : Colors.white)
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(from, to, cutPaint);
      canvas.drawLine(
          from,
          to,
          Paint()
            ..color = const Color(0xFF9A5A2D)
            ..strokeWidth = 1.5);
    }
    if (trail.length > 1) {
      final path = Path()..moveTo(trail.first.dx, trail.first.dy);
      for (final point in trail.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0x66FF8A28)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 13
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFFFFF4C7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 4
            ..strokeCap = StrokeCap.round);
      final tip = trail.last;
      canvas.drawCircle(
          tip,
          7,
          Paint()
            ..color = const Color(0xFFFFB33F)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawCircle(tip, 3, Paint()..color = Colors.white);
    }
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = const Color(0xFFB66D32));
  }

  void _dashed(Canvas canvas, Offset a, Offset b, Paint paint) {
    final delta = b - a;
    final count = (delta.distance / 10).floor();
    for (var i = 0; i < count; i += 2) {
      final p1 = a + delta * (i / count);
      final p2 = a + delta * (math.min(i + 1, count) / count);
      canvas.drawLine(p1, p2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PizzaPainter old) =>
      old.cuts.length != cuts.length ||
      old.done != done ||
      old.parts != parts ||
      old.trail.length != trail.length ||
      (!trail.isEmpty && old.trail.isNotEmpty && old.trail.last != trail.last);
}
