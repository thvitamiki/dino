enum ItemType { heal, shield, bird }

class Item {
  double x;
  double y;
  ItemType type;
  double size;
  double speed;

  Item({
    required this.x,
    required this.y,
    required this.type,
    required this.size,
    required this.speed,
  });

  void update(double dt) {
    x -= speed * dt;
  }
}
