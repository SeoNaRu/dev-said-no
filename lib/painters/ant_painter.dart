import 'package:flutter/material.dart';
import '../models/ant.dart';

class AntPainter extends CustomPainter {
  AntPainter({required this.ants, required this.positions});
  final List<Ant> ants;
  // positions[i] gives current pixel position for ant i
  final List<Offset> positions;

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < ants.length && i < positions.length; i++) {
      final ant = ants[i];
      final pos = positions[i];
      final text = ant.frameUp ? '~oO' : '-oO';
      final tp = TextPainter(
        text: TextSpan(text: text, style: TextStyle(color: ant.color, fontSize: 12, fontFamily: 'monospace')),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant AntPainter oldDelegate) => true;
}


