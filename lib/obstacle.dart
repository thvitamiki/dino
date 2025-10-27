enum ObstacleType {
  ground, //vạt cản pase 1
  flying, //vạt cản pase 2
}

enum PipePosition {
  none,
  top,
  bottom,
}

class Obstacle {
  double x;
  double y;
  double width;
  double height;
  double speed;
  ObstacleType type;
  PipePosition pipePosition;

  Obstacle({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.speed,
    this.type = ObstacleType.ground,
    this.pipePosition = PipePosition.none,
  });

  void update(double dt) {
    x -= speed * dt;
  }
}
