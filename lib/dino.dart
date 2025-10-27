class Dino {
  double x = 60;
  double y = 0; //(0 = on ground)
  double width = 56;
  double height = 56;
  double vy = 0;
  bool onGround = true;
  double groundTop = 700;

  bool isBirdMode = false;

  // trọng lực ground mode
  final double gravity = 2200;
  final double jumpImpulse = -720;

  // trọng lực bird mode
  final double birdGravity = 800;
  final double flapImpulse = -400;

  double get topOffset => groundTop - height + y;

  void reset() {
    y = 0;
    vy = 0;
    onGround = true;
    isBirdMode = false;
  }

  void set groundTopSetter(double g) {
    groundTop = g;
  }

  void update(double dt) {
    if (isBirdMode) {
      // Bird mode: freedom on
      vy += birdGravity * dt;
      y += vy * dt;
      onGround = false;

      // Giới hạn không bay quá cao hoặc quá thấp
      if (y < -groundTop + 100) {
        y = -groundTop + 100;
        vy = 0;
      }
      if (y > -50) {
        y = -50;
        vy = 0;
      }
    } else {
      vy += gravity * dt;
      y += vy * dt;
      if (y >= 0) {
        y = 0;
        vy = 0;
        onGround = true;
      } else {
        onGround = false;
      }
    }
  }

  // Jump cho ground mode
  void jump() {
    if (!isBirdMode && onGround) {
      vy = jumpImpulse;
      onGround = false;
    }
  }

  // Flap cho bird mode
  void flap() {
    if (isBirdMode) {
      vy = flapImpulse;
    }
  }

  // Kích hoạt bird mode
  void activateBirdMode() {
    isBirdMode = true;
    onGround = false;
    y = -groundTop / 2 + 100;
    vy = 0;
  }

  double top() => groundTop - height + y;
}
