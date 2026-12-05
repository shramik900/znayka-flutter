import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Perspective-projected 3D teaching models. Drag to rotate around X and Y.
class Interactive3DLabScreen extends StatefulWidget {
  const Interactive3DLabScreen({super.key});
  @override
  State<Interactive3DLabScreen> createState() => _Interactive3DLabScreenState();
}
class _Interactive3DLabScreenState extends State<Interactive3DLabScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this, duration: const Duration(seconds: 18),
  )..repeat();
  double _yaw = .55, _pitch = -.25;
  int _model = 0;
  @override
  void dispose() { _spin.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('3D-лаборатория', style: TextStyle(fontWeight: FontWeight.w900))),
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFFEAF5FF), Color(0xFFF3EEFF), Color(0xFFFFF5E9)])),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Вращай модель пальцем', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF173B70))),
        const SizedBox(height: 5),
        const Text('Потяни влево, вправо, вверх или вниз — модель поворачивается в пространстве.'),
        const SizedBox(height: 12),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Атом'), icon: Icon(Icons.blur_circular)),
            ButtonSegment(value: 1, label: Text('Вода'), icon: Icon(Icons.water_drop)),
            ButtonSegment(value: 2, label: Text('Земля'), icon: Icon(Icons.public)),
          ],
          selected: {_model}, onSelectionChanged: (v) => setState(() => _model = v.first)),
        const SizedBox(height: 12),
        AnimatedBuilder(animation: _spin, builder: (context, _) => GestureDetector(
          key: const ValueKey('interactive-3d-model'),
          onPanUpdate: (d) => setState(() {
            _yaw += d.delta.dx * .012;
            _pitch = (_pitch + d.delta.dy * .012).clamp(-1.35, 1.35).toDouble();
          }),
          child: Container(height: 330,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: const RadialGradient(center: Alignment(-.35, -.45), radius: 1.1,
                colors: [Color(0xFF315F9A), Color(0xFF142B55), Color(0xFF09172F)]),
              boxShadow: const [BoxShadow(color: Color(0x55345B91), blurRadius: 22, offset: Offset(0, 10))],
              border: Border.all(color: Colors.white, width: 2)),
            child: CustomPaint(painter: _Model3DPainter(
              model: _model, yaw: _yaw + _spin.value * math.pi * 2, pitch: _pitch)),
          ),
        )),
        const SizedBox(height: 10),
        Text(['Атом', 'Молекула воды H₂O', 'Глобус Земли'][_model],
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF173B70))),
        const SizedBox(height: 6),
        const Text('Объёмные точки, связи, перспектива и затенение. Можно вращать модель пальцем.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF60758F))),
        FilledButton.tonalIcon(onPressed: () => setState(() { _yaw = .55; _pitch = -.25; }),
          icon: const Icon(Icons.center_focus_strong), label: const Text('Сбросить поворот')),
      ]),
    ),
  );
}
class _V3 {
  const _V3(this.x, this.y, this.z);
  final double x, y, z;
}
class _Dot3 {
  const _Dot3(this.p, this.color, this.radius);
  final _V3 p;
  final Color color;
  final double radius;
}
class _Model3DPainter extends CustomPainter {
  const _Model3DPainter({required this.model, required this.yaw, required this.pitch});
  final int model;
  final double yaw, pitch;
  _V3 _rotate(_V3 p) {
    final cy = math.cos(yaw), sy = math.sin(yaw), cp = math.cos(pitch), sp = math.sin(pitch);
    final x = p.x * cy + p.z * sy, z = -p.x * sy + p.z * cy;
    return _V3(x, p.y * cp - z * sp, p.y * sp + z * cp);
  }
  Offset _project(_V3 p, Offset c, double scale) {
    final q = _rotate(p), perspective = 3.2 / (3.2 - q.z * .65);
    return c + Offset(q.x * scale * perspective, q.y * scale * perspective);
  }
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2), scale = size.shortestSide * .30;
    canvas.drawCircle(c.translate(0, scale * .8), scale * .62,
      Paint()..color = const Color(0x332D9BEF)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24));
    final dots = <_Dot3>[];
    if (model == 0) {
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi * 2 / 16;
        dots.add(_Dot3(_V3(math.cos(a), math.sin(a), 0), const Color(0xFF65C8FF), 5));
      }
      for (var i = 0; i < 10; i++) {
        final a = i * math.pi * 2 / 10;
        dots.add(_Dot3(_V3(math.cos(a) * .34, math.sin(a) * .34, i.isEven ? .18 : -.18), const Color(0xFFFF6D79), 9));
      }
      dots.add(const _Dot3(_V3(0, 0, 0), Color(0xFFFFB45C), 13));
    } else if (model == 1) {
      dots.add(const _Dot3(_V3(0, 0, 0), Color(0xFFFF5F78), 22));
      dots.add(const _Dot3(_V3(-.72, -.55, .08), Color(0xFF77C8FF), 13));
      dots.add(const _Dot3(_V3(.72, -.55, -.08), Color(0xFF77C8FF), 13));
    } else {
      for (var lat = -5; lat <= 5; lat++) {
        final phi = lat * math.pi / 12;
        for (var lon = 0; lon < 24; lon++) {
          final theta = lon * math.pi / 12;
          final x = math.cos(phi) * math.cos(theta), y = math.sin(phi), z = math.cos(phi) * math.sin(theta);
          final land = (math.sin(theta * 2.3) + math.cos(phi * 4 + theta)) > .85;
          dots.add(_Dot3(_V3(x, y, z), land ? const Color(0xFF78D69B) : const Color(0xFF55B7F5), 2.7));
        }
      }
    }
    if (model != 2) {
      final bonds = model == 0
        ? <(int,int)>[for (var i=0;i<16;i++) (i,(i+1)%16)]
        : <(int,int)>[(0,1),(0,2)];
      for (final bond in bonds) {
        canvas.drawLine(_project(dots[bond.$1].p, c, scale), _project(dots[bond.$2].p, c, scale),
          Paint()..color = const Color(0xAA9BDFFF)..strokeWidth = 2.2);
      }
    }
    final sorted = [...dots]..sort((a,b) => _rotate(a.p).z.compareTo(_rotate(b.p).z));
    for (final dot in sorted) {
      final q = _rotate(dot.p), pos = _project(dot.p, c, scale);
      final depth = ((q.z + 1.5) / 3).clamp(.45, 1.0).toDouble(), r = dot.radius * depth;
      canvas.drawCircle(pos.translate(1.5, 2.5), r, Paint()..color = const Color(0x66000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
      canvas.drawCircle(pos, r, Paint()..shader = RadialGradient(
        center: const Alignment(-.38, -.42),
        colors: [Colors.white, dot.color, Color.lerp(dot.color, Colors.black, .32)!],
      ).createShader(Rect.fromCircle(center: pos, radius: r)));
    }
    final label = ['3D ATOM', 'H₂O', 'EARTH'][model];
    final tp = TextPainter(text: TextSpan(text: label, style: const TextStyle(
      color: Color(0xCCFFFFFF), fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w900)),
      textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, Offset(c.dx - tp.width / 2, size.height - 28));
  }
  @override
  bool shouldRepaint(covariant _Model3DPainter old) => old.model != model || old.yaw != yaw || old.pitch != pitch;
}

/// Adjustable pendulum experiment with a live swing and calculated period.
class PhysicsLabScreen extends StatefulWidget {
  const PhysicsLabScreen({super.key});
  @override
  State<PhysicsLabScreen> createState() => _PhysicsLabScreenState();
}
class _PhysicsLabScreenState extends State<PhysicsLabScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat();
  double _length = .8, _gravity = 9.81;
  bool _running = true;
  double get _period => 2 * math.pi * math.sqrt(_length / _gravity);
  @override
  void dispose() { _clock.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Физическая лаборатория', style: TextStyle(fontWeight: FontWeight.w900))),
    body: Container(
      decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFEAF5FF), Color(0xFFF7F0FF)])),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Опыт: математический маятник', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF173B70))),
        const Text('Измени длину нити и ускорение свободного падения. Посмотри, как меняется период колебаний.'),
        const SizedBox(height: 14),
        AnimatedBuilder(animation: _clock, builder: (context, _) {
          final angle = _running ? .62 * math.sin(_clock.value * math.pi * 2) : 0.0;
          return Container(height: 270, decoration: BoxDecoration(color: const Color(0xFF142B50),
            borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x33345B91), blurRadius: 18, offset: Offset(0, 8))]),
            child: CustomPaint(painter: _PendulumPainter(length: _length, angle: angle)));
        }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Text('Длина нити: ' + _length.toStringAsFixed(1) + ' м', style: const TextStyle(fontWeight: FontWeight.w900))),
          Text('Период: ' + _period.toStringAsFixed(2) + ' с', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF246DC0))),
        ]),
        Slider(value: _length, min: .3, max: 1.5, divisions: 12, onChanged: (v) => setState(() => _length = v)),
        Text('Ускорение свободного падения: ' + _gravity.toStringAsFixed(2) + ' м/с²', style: const TextStyle(fontWeight: FontWeight.w800)),
        Slider(value: _gravity, min: 1.6, max: 24, divisions: 22, onChanged: (v) => setState(() => _gravity = v)),
        FilledButton.icon(onPressed: () => setState(() => _running = !_running),
          icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
          label: Text(_running ? 'Остановить маятник' : 'Запустить маятник')),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: const Text('Формула периода: T = 2π√(l/g). При увеличении длины нити маятник колеблется медленнее. При увеличении g — быстрее.',
            style: TextStyle(fontSize: 13, height: 1.4))),
      ]),
    ),
  );
}
class _PendulumPainter extends CustomPainter {
  const _PendulumPainter({required this.length, required this.angle});
  final double length, angle;
  @override
  void paint(Canvas canvas, Size size) {
    final pivot = Offset(size.width / 2, 34), ropeLength = size.height * (.48 + length * .28);
    final bob = pivot + Offset(math.sin(angle) * ropeLength, math.cos(angle) * ropeLength);
    canvas.drawLine(Offset(20, pivot.dy), Offset(size.width - 20, pivot.dy),
      Paint()..color = const Color(0xFF8BA9CB)..strokeWidth = 5..strokeCap = StrokeCap.round);
    canvas.drawCircle(pivot, 7, Paint()..color = Colors.white);
    canvas.drawLine(pivot, bob, Paint()..color = const Color(0xFFE6F2FF)..strokeWidth = 3);
    canvas.drawCircle(bob.translate(0, 7), 24, Paint()..color = const Color(0x5539A7F5)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 13));
    canvas.drawCircle(bob, 21, Paint()..shader = const RadialGradient(center: Alignment(-.4,-.4),
      colors: [Colors.white, Color(0xFF63C4FF), Color(0xFF1768B9)]).createShader(Rect.fromCircle(center: bob, radius: 21)));
    canvas.drawArc(Rect.fromCircle(center: pivot, radius: ropeLength * .32), math.pi/2, math.pi,
      false, Paint()..color = const Color(0x5577BDF4)..style = PaintingStyle.stroke..strokeWidth = 1.5);
  }
  @override
  bool shouldRepaint(covariant _PendulumPainter old) => old.length != length || old.angle != angle;
}
