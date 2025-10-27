import 'dart:math';
import 'dart:ui';
import 'dino.dart';
import 'obstacle.dart';
import 'item.dart';
import 'sound_manager.dart';

//mssv:24103089 le thuan
class GameController {
  double screenW = 400;
  double screenH = 800;
  double groundH = 96;

  final Dino dino = Dino();
  final List<Obstacle> obstacles = [];
  final List<Item> items = [];

  bool running = false;
  bool gameOver = false;
  int hp = 5;
  bool shieldActive = false;
  double shieldTimer = 0.0;

  bool birdModeActive = false;
  double birdModeTimer = 0.0;
  double birdModeDuration = 20.0;

  double spawnObstacleTimer = 0.0;
  double spawnItemTimer = 0.0;
  final Random rng = Random();

  double elapsed = 0.0;
  double obstacleScale = 1.0;

  final SoundManager sound = SoundManager();

  GameController() {
    sound.init();
  }

  void setScreen(double w, double h) {
    screenW = w;
    screenH = h;
    dino.groundTop = screenH - groundH;
  }

  void start() {
    obstacles.clear();
    items.clear();
    running = true;
    gameOver = false;
    hp = 5;
    shieldActive = false;
    shieldTimer = 0;
    birdModeActive = false;
    birdModeTimer = 0;
    spawnObstacleTimer = 2;
    spawnItemTimer = 5;
    elapsed = 0;
    obstacleScale = 1.0;
    dino.reset();
  }

  void update(double dt) {
    if (!running || gameOver) return;

    elapsed += dt;
    dino.update(dt);

    // Bird mode control
    if (birdModeActive) {
      birdModeTimer -= dt;
      if (birdModeTimer <= 0) {
        birdModeActive = false;
        dino.isBirdMode = false;
        dino.y = 0;
        dino.vy = 0;
        dino.onGround = true;
        obstacles.removeWhere((o) => o.type == ObstacleType.flying);
      }
    }

    // Shield handling
    if (shieldActive) {
      shieldTimer -= dt;
      if (shieldTimer <= 0) shieldActive = false;
    }

    // Obstacles spawn
    spawnObstacleTimer -= dt;
    if (spawnObstacleTimer <= 0) {
      if (birdModeActive) {
        _spawnFlyingObstacle();
      } else {
        _spawnObstacle();
      }
      spawnObstacleTimer = 1.2 + rng.nextDouble() * 0.8;
    }

    // Items spawn
    spawnItemTimer -= dt;
    if (spawnItemTimer <= 0) {
      _spawnItem();
      spawnItemTimer = 6.0 + rng.nextDouble() * 6.0;
    }

    // Update obstacles
    for (final o in obstacles) {
      o.update(dt);
    }
    obstacles.removeWhere((o) => o.x + o.width < -50);

    // Update items
    for (final it in items) {
      it.update(dt);
    }
    items.removeWhere((it) => it.x + it.size < -50);

    // Collisions: dino vs obstacles
    final dinoRect = Rect.fromLTWH(dino.x, dino.top(), dino.width, dino.height);

    for (final o in List<Obstacle>.from(obstacles)) {
      final obsRect = Rect.fromLTWH(o.x, o.y, o.width, o.height);

      final margin = 15.0; // Cho phép sai số
      final dinoRectShrink = Rect.fromLTWH(
        dino.x + margin,
        dino.top() + margin,
        dino.width - margin * 2,
        dino.height - margin * 2,
      );

      if (dinoRectShrink.overlaps(obsRect)) {
        if (shieldActive) {
          shieldActive = false;
          sound.play('hit');
        } else {
          hp -= 1;
          sound.play('hit');
        }

        // remove obstacle là ground type
        // Flying obstacles không remove (để tránh xóa cả cặp pipe)
        if (o.type == ObstacleType.ground) {
          obstacles.remove(o);
        }

        if (hp <= 0) {
          gameOver = true;
          running = false;
          sound.play('gameover');
        }
        break;
      }
    }

    // va chạm dino vs items
    for (final it in List<Item>.from(items)) {
      final itRect = Rect.fromLTWH(it.x, it.y, it.size, it.size);
      if (dinoRect.overlaps(itRect)) {
        _applyItem(it);
        items.remove(it);
      }
    }
  }

  void _spawnObstacle() {
    final baseW = 28 + rng.nextDouble() * 40;
    final baseH = 20 + rng.nextDouble() * 80;
    final w = baseW * obstacleScale;
    final h = baseH * obstacleScale;
    final x = screenW + 20;
    final y = screenH - groundH - h;
    final o = Obstacle(
      x: x,
      y: y,
      width: w,
      height: h,
      speed: 240,
      type: ObstacleType.ground,
    );
    obstacles.add(o);
  }

  void _spawnFlyingObstacle() {
    final gapSize = 200.0;
    final pipeWidth = 50.0;
    final x = screenW + 20;

    // Đảm bảo gap ở giữa màn hình
    final playableHeight = screenH - groundH;
    final minGapY = 150.0;
    final maxGapY = playableHeight - gapSize - 150.0;
    final gapY = minGapY + rng.nextDouble() * (maxGapY - minGapY);

    final speed = 200.0;

    final topPipe = Obstacle(
      x: x,
      y: 0,
      width: pipeWidth,
      height: gapY,
      speed: speed,
      type: ObstacleType.flying,
    );

    final bottomPipe = Obstacle(
      x: x,
      y: gapY + gapSize,
      width: pipeWidth,
      height: screenH - groundH - (gapY + gapSize),
      speed: speed,
      type: ObstacleType.flying,
    );

    obstacles.add(topPipe);
    obstacles.add(bottomPipe);
  }

  void _spawnItem() {
    final types = ItemType.values;
    ItemType type = types[rng.nextInt(types.length)];
    final size = 28.0;
    final x = screenW + 20;

    double y;
    if (birdModeActive) {
      y = 200 + rng.nextDouble() * (screenH - groundH - 400);
    } else {
      y = screenH - groundH - 40 - rng.nextDouble() * 60;
    }

    final it = Item(
      x: x,
      y: y,
      type: type,
      size: size,
      speed: 160 + rng.nextDouble() * 80,
    );
    items.add(it);
  }

  void _applyItem(Item it) {
    sound.play('collect');

    switch (it.type) {
      case ItemType.heal:
        hp = (hp + 1).clamp(0, 5);
        break;
      case ItemType.shield:
        shieldActive = true;
        shieldTimer = 6.0;
        break;
      case ItemType.bird:
        if (!birdModeActive) {
          birdModeActive = true;
          birdModeTimer = birdModeDuration;
          dino.activateBirdMode();
          obstacles.removeWhere((o) => o.type == ObstacleType.ground);
        } else {
          birdModeTimer += 5.0;
        }
        break;
    }
  }

  void onTap() {
    if (!running || gameOver) return;

    if (birdModeActive) {
      dino.flap();
      sound.play('jump');
    } else {
      dino.jump();
      sound.play('jump');
    }
  }

  int get scoreSeconds => elapsed.floor();
}
