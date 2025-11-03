import 'dart:ui';

enum ParticleState { assemble, scatter, reassemble }

class Particle {
  Particle({
    required this.position,
    required this.velocity,
    required this.target,
    required this.size,
    required this.color,
  });

  Offset position;
  Offset velocity;
  Offset target;
  double size;
  Color color;
  ParticleState state = ParticleState.assemble;

  void update(double dt, Rect bounds) {
    switch (state) {
      case ParticleState.assemble:
      case ParticleState.reassemble:
        final toTarget = (target - position) * 4.0;
        velocity = velocity * 0.88 + toTarget * dt;
        break;
      case ParticleState.scatter:
        velocity *= 0.985;
        break;
    }

    position += velocity * dt * 60.0;

    if (position.dx < bounds.left) {
      position = Offset(bounds.left, position.dy);
      velocity = Offset(velocity.dx.abs(), velocity.dy);
    } else if (position.dx > bounds.right) {
      position = Offset(bounds.right, position.dy);
      velocity = Offset(-velocity.dx.abs(), velocity.dy);
    }
    if (position.dy < bounds.top) {
      position = Offset(position.dx, bounds.top);
      velocity = Offset(velocity.dx, velocity.dy.abs());
    } else if (position.dy > bounds.bottom) {
      position = Offset(position.dx, bounds.bottom);
      velocity = Offset(velocity.dx, -velocity.dy.abs());
    }
  }
}


