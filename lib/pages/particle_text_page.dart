import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/particle.dart';
import '../painters/particle_painter.dart';
import '../utils/text_points.dart';
import '../config/particle_config.dart';
import '../models/ant.dart';
import '../painters/ant_painter.dart';

class ParticleTextPage extends StatefulWidget {
  const ParticleTextPage({super.key});

  @override
  State<ParticleTextPage> createState() => _ParticleTextPageState();
}

class _ParticleTextPageState extends State<ParticleTextPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<Particle> _particles = [];
  List<Offset> _pointsA = const [];
  DateTime? _scatterAt;
  Size? _lastSize;
  ui.Path? _lastAntHillPath; // for hit test

  // Ants state
  final List<Ant> _ants = [];
  final List<Offset> _antPositions = [];
  double _antFrameTimer = 0;
  // spawning one per second
  bool _antSpawning = false;
  double _antSpawnTimer = 0;
  int _antSpawned = 0;
  int _antSpawnMax = 20;
  double? _antHillCenterX; // for border spawn alignment

  static const _bgColor = Colors.black;
  static const _fgColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(days: 365))
      ..addListener(_tick)
      ..forward();
  }

  Future<void> _prepare(Size size) async {
    final firstInit = _pointsA.isEmpty;
    final resized = _lastSize == null || (_lastSize!.width - size.width).abs() > 1 || (_lastSize!.height - size.height).abs() > 1;
    if (!firstInit && !resized) return;
    _lastSize = size;

    final targetWidth = size.width * 0.8;
    final baseStyle = const TextStyle(color: _fgColor, fontWeight: FontWeight.w800, letterSpacing: 2);
    double fontSize = math.max(24, targetWidth / 9.5);
    final styleA = baseStyle.copyWith(fontSize: fontSize);
    final styleB = baseStyle.copyWith(fontSize: fontSize * 0.7);

    final isSmall = size.width < 600;
    final isMedium = !isSmall && size.width < 900;
    final step = isSmall
        ? ParticleConfig.smallStep
        : (isMedium ? ParticleConfig.mediumStep : ParticleConfig.largeStep);
    final oversample = isSmall
        ? ParticleConfig.smallOversample
        : (isMedium ? ParticleConfig.mediumOversample : ParticleConfig.largeOversample);

    _pointsA = await rasterizeTextToPoints(
        text: ParticleConfig.textA, style: styleA, sampleStep: step, oversample: oversample);

    void centerize(List<Offset> pts) {
      if (pts.isEmpty) return;
      double minX = pts.first.dx, maxX = pts.first.dx, minY = pts.first.dy, maxY = pts.first.dy;
      for (final p in pts) {
        if (p.dx < minX) minX = p.dx;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dy > maxY) maxY = p.dy;
      }
      final w = maxX - minX;
      final h = maxY - minY;
      final dx = size.width / 2 - (minX + w / 2);
      final dy = size.height / 2 - (minY + h / 2);
      for (int i = 0; i < pts.length; i++) {
        pts[i] = pts[i] + Offset(dx, dy);
      }
    }

    _pointsA = List.of(_pointsA);
    centerize(_pointsA);

    if (firstInit) {
      final rand = math.Random();
      _particles.clear();
      for (int i = 0; i < _pointsA.length; i++) {
        final start = Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height);
        _particles.add(Particle(
          position: start,
          velocity: Offset.zero,
          target: _pointsA[i],
          size: step * ParticleConfig.sizeFactor,
          color: _fgColor,
        ));
      }
    } else {
      for (int i = 0; i < _particles.length; i++) {
        _particles[i].target = _pointsA[i % _pointsA.length];
        _particles[i].state = ParticleState.reassemble;
        _particles[i].size = step * ParticleConfig.sizeFactor;
      }
    }
  }

  void _tick() {
    if (!mounted) return;
    final box = context.size;
    if (box == null) return;
    final bounds = Offset.zero & box;


    const dt = 1 / 60.0;
    for (final p in _particles) {
      p.update(dt, bounds);
    }
    // update ants
    _updateAnts(1 / 60.0, bounds.size);
    setState(() {});
  }

  void _onTapDown(TapDownDetails details) {
    final pos = details.localPosition;
    final rand = math.Random();
    for (final p in _particles) {
      final dir = (p.position - pos);
      final len = dir.distance + 0.001;
      final n = dir / len;
      final speed = 4.0 + rand.nextDouble() * 6.0;
      p.velocity = n * speed;
      p.state = ParticleState.scatter;
    }
    _scatterAt = DateTime.now();

    // 멀티 타겟 재조립: 3초 후 3개 형태로 분산 재조립
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      final size = context.size;
      if (size == null || _particles.isEmpty) return;

      // 그룹 분배 비율: 테두리 80%, 개미굴 15% (랜덤 위치), 깃발 5%
      final total = _particles.length;
      final borderCount = (total * 0.8).round();
      final antCount = (total * 0.15).round();
      final flagCount = total - borderCount - antCount;

      final antTargets = _generateAntHillTargets(size, antCount);
      final flagTargets = _generateFlagTargets(size, flagCount);
      final borderTargets = _generateBorderTargets(size, borderCount);

      int idx = 0;
      for (; idx < antCount && idx < _particles.length; idx++) {
        final t = antTargets[idx % antTargets.length];
        final p = _particles[idx];
        p.target = t;
        p.color = const Color(0xFF8D6E63); // brown-like
        p.state = ParticleState.reassemble;
      }
      for (int j = 0; j < flagCount && idx < _particles.length; j++, idx++) {
        final t = flagTargets[j % flagTargets.length];
        final p = _particles[idx];
        p.target = t;
        p.color = const Color(0xFFE53935); // red
        p.state = ParticleState.reassemble;
      }
      for (int k = 0; k < borderCount && idx < _particles.length; k++, idx++) {
        final t = borderTargets[k % borderTargets.length];
        final p = _particles[idx];
        p.target = t;
        p.color = Colors.white;
        p.state = ParticleState.reassemble;
      }

      setState(() {});
    });

    // 개미굴 터치 시 개미 산란 트리거(언덕 Path 기준)
    if (_lastAntHillPath != null && _lastAntHillPath!.contains(pos)) {
      _startAntSpawning();
    }
  }

  // ---------- Target generators ----------
  List<Offset> _generateAntHillTargets(Size size, int count) {
    final path = ui.Path();
    final rnd = math.Random();
    // 랜덤 위치: 화면 하단 40% 영역 안에서 언덕 중심을 결정
    final centerX = size.width * (0.2 + rnd.nextDouble() * 0.6);
    final apexY = size.height * (0.55 + rnd.nextDouble() * 0.2);
    final baseY = size.height * 0.92;
    final leftX = centerX - size.width * 0.22;
    final rightX = centerX + size.width * 0.22;
    final apex = Offset(centerX, apexY);

    path.moveTo(leftX, baseY);
    path.quadraticBezierTo(centerX - size.width * 0.1, (baseY + apexY) / 1.8, apex.dx, apex.dy);
    path.quadraticBezierTo(centerX + size.width * 0.1, (baseY + apexY) / 1.8, rightX, baseY);
    path.close();
    _lastAntHillPath = path;
    _antHillCenterX = centerX;

    final bounds = path.getBounds();
    final targets = <Offset>[];
    int tries = 0;
    while (targets.length < count && tries < count * 50) {
      tries++;
      final x = bounds.left + rnd.nextDouble() * bounds.width;
      final y = bounds.top + rnd.nextDouble() * bounds.height;
      final o = Offset(x, y);
      if (path.contains(o)) targets.add(o);
    }
    if (targets.isEmpty) targets.add(Offset(size.width / 2, baseY - 10));
    return targets;
  }

  List<Offset> _generateFlagTargets(Size size, int count) {
    final poleWidth = size.width * 0.01;
    final poleHeight = size.height * 0.35;
    final poleX = size.width * 0.78;
    final poleY = size.height * 0.15;

    final flagWidth = size.width * 0.12;
    final flagHeight = size.height * 0.10;

    final path = ui.Path()
      ..addRect(Rect.fromLTWH(poleX, poleY, poleWidth, poleHeight))
      ..addRect(Rect.fromLTWH(poleX + poleWidth, poleY + 8, flagWidth, flagHeight));

    final rnd = math.Random();
    final bounds = path.getBounds();
    final targets = <Offset>[];
    int tries = 0;
    while (targets.length < count && tries < count * 50) {
      tries++;
      final x = bounds.left + rnd.nextDouble() * bounds.width;
      final y = bounds.top + rnd.nextDouble() * bounds.height;
      final o = Offset(x, y);
      if (path.contains(o)) targets.add(o);
    }
    if (targets.isEmpty) targets.add(Offset(poleX + poleWidth / 2, poleY + poleHeight / 2));
    return targets;
  }

  List<Offset> _generateBorderTargets(Size size, int count) {
    final rnd = math.Random();
    final targets = <Offset>[];
    final margin = size.shortestSide * 0.02; // 화면과의 간격
    for (int i = 0; i < count; i++) {
      final edge = rnd.nextInt(4);
      switch (edge) {
        case 0: // top
          targets.add(Offset(margin + rnd.nextDouble() * (size.width - 2 * margin), margin));
          break;
        case 1: // bottom
          targets.add(Offset(margin + rnd.nextDouble() * (size.width - 2 * margin), size.height - margin));
          break;
        case 2: // left
          targets.add(Offset(margin, margin + rnd.nextDouble() * (size.height - 2 * margin)));
          break;
        default: // right
          targets.add(Offset(size.width - margin, margin + rnd.nextDouble() * (size.height - 2 * margin)));
      }
    }
    return targets;
  }

  // ---------- Ants movement along border ----------
  void _startAntSpawning() {
    // reset and start 1 ant per second spawn
    _ants.clear();
    _antPositions.clear();
    _antSpawning = true;
    _antSpawnTimer = 0;
    _antSpawned = 0;
    _antSpawnMax = 20; // reasonable default
  }

  void _updateAnts(double dt, Size size) {
    if (_antSpawning) {
      _antSpawnTimer += dt;
      while (_antSpawnTimer >= 1.0 && _antSpawned < _antSpawnMax) {
        _antSpawnTimer -= 1.0;
        _spawnOneAnt(size);
        _antSpawned++;
      }
      if (_antSpawned >= _antSpawnMax) _antSpawning = false;
    }

    if (_ants.isEmpty) return;
    _antFrameTimer += dt;
    final perimeter = (size.width + size.height) * 2;
    for (int i = 0; i < _ants.length; i++) {
      final ant = _ants[i];
      ant.t = (ant.t + ant.speedPerimeter * dt) % 1.0; // normalize 0..1
      final p = _posOnBorder(size, ant.t);
      _antPositions[i] = p;
      if (_antFrameTimer >= 0.12) {
        ant.frameUp = !ant.frameUp;
      }
    }
    if (_antFrameTimer >= 0.12) _antFrameTimer = 0;
  }

  void _spawnOneAnt(Size size) {
    final rand = math.Random();
    final x = (_antHillCenterX ?? size.width * 0.5).clamp(size.width * 0.1, size.width * 0.9);
    final t = _tOnBottomAtX(size, x.toDouble());
    // medium speed: one lap around border in about 10s
    final speed = 0.1 + rand.nextDouble() * 0.02; // slight variance
    _ants.add(Ant(t: t, speedPerimeter: speed, color: const Color(0xFFE0E0E0)));
    _antPositions.add(_posOnBorder(size, t));
  }

  Offset _posOnBorder(Size size, double t) {
    final margin = size.shortestSide * 0.02;
    final w = size.width - 2 * margin;
    final h = size.height - 2 * margin;
    final per = 2 * (w + h);
    double d = t * per; // distance
    // top edge (left->right)
    if (d <= w) return Offset(margin + d, margin);
    d -= w;
    // right edge (top->bottom)
    if (d <= h) return Offset(size.width - margin, margin + d);
    d -= h;
    // bottom edge (right->left)
    if (d <= w) return Offset(size.width - margin - d, size.height - margin);
    d -= w;
    // left edge (bottom->top)
    return Offset(margin, size.height - margin - d);
  }

  double _tOnBottomAtX(Size size, double x) {
    final margin = size.shortestSide * 0.02;
    final w = size.width - 2 * margin;
    final h = size.height - 2 * margin;
    final per = 2 * (w + h);
    final dOnBottom = (size.width - margin) - x; // distance from bottom start (right) along bottom
    final d = w + h + dOnBottom.clamp(0, w);
    return (d % per) / per;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        _prepare(size);
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _onTapDown,
          child: ColoredBox(
            color: _bgColor,
            child: Stack(children: [
              CustomPaint(
                painter: ParticlePainter(_particles),
                size: size,
              ),
              CustomPaint(
                painter: AntPainter(ants: _ants, positions: _antPositions),
                size: size,
              ),
            ]),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}


