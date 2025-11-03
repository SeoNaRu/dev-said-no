import 'dart:ui';

enum AntState { emerging, border }

class Ant {
  Ant({required this.t, required this.speedPerimeter, required this.color});

  // Parameter along border perimeter [0..1)
  double t;
  // Speed as fraction of perimeter per second (e.g., 0.1 => one lap in 10s)
  double speedPerimeter;
  Color color;
  bool frameUp = true; // toggles between two ascii frames

  // Emerging from anthill to border
  AntState state = AntState.emerging;
  Offset position = Offset.zero; // current pixel position when emerging
  double emergeProgress = 0.0; // 0..1
}


