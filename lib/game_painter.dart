import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'game_controller.dart';
import 'item.dart';
import 'obstacle.dart';

//mssv:24103089 le thuan
class GamePainter extends CustomPainter {
  final GameController controller;
  final Map<String, ui.Image?> images;

  GamePainter(this.controller, this.images);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();

    // Background - đổi màu khi bird mode
    if (controller.birdModeActive) {
      paint.color = const Color(0xFFE0F7FF);
    } else {
      paint.color = const Color(0xFFCEF0FF);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    // Ground
    final groundTop = size.height - controller.groundH;
    if (images['ground'] != null) {
      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(0, groundTop, size.width, controller.groundH),
        image: images['ground']!,
        fit: BoxFit.cover,
      );
    } else {
      paint.color = const Color(0xFF6B6B6B);
      canvas.drawRect(
        Rect.fromLTWH(0, groundTop, size.width, controller.groundH),
        paint,
      );
    }

    // Clouds
    if (images['cloud'] != null) {
      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(
          99 + (controller.elapsed % 200) * 0.6,
          99,
          99,
          99,
        ),
        image: images['cloud']!,
      );
    } else {
      paint.color = Colors.white.withOpacity(0.9);
      canvas.drawOval(
        Rect.fromLTWH(40 + (controller.elapsed % 200) * 0.6, 60, 100, 36),
        paint,
      );
      canvas.drawOval(
        Rect.fromLTWH(180 - (controller.elapsed % 150) * 0.5, 120, 80, 28),
        paint,
      );
    }

    // Obstacles - phân biệt ground và flying
    for (final o in controller.obstacles) {
      if (o.type == ObstacleType.flying) {
        String pipeImage = 'pipe';
        if (o.pipePosition == PipePosition.top) {
          pipeImage = 'pipe2';
        } else if (o.pipePosition == PipePosition.bottom) {
          pipeImage = 'pipe';
        }

        if (images[pipeImage] != null) {
          paintImage(
            canvas: canvas,
            rect: Rect.fromLTWH(o.x, o.y, o.width, o.height),
            image: images[pipeImage]!,
            fit: BoxFit.fill,
          );
        } else {
          paint.color = Colors.green.shade700;
          paint.style = PaintingStyle.fill;
          canvas.drawRect(
            Rect.fromLTWH(o.x, o.y, o.width, o.height),
            paint,
          );
          paint.color = Colors.green.shade900;
          paint.style = PaintingStyle.stroke;
          paint.strokeWidth = 3;
          canvas.drawRect(
            Rect.fromLTWH(o.x, o.y, o.width, o.height),
            paint,
          );
          paint.style = PaintingStyle.fill;
        }
      } else {
        if (images['obstacle'] != null) {
          paintImage(
            canvas: canvas,
            rect: Rect.fromLTWH(o.x, o.y, o.width, o.height),
            image: images['obstacle']!,
          );
        } else {
          paint.color = Colors.brown.shade700;
          canvas.drawRect(Rect.fromLTWH(o.x, o.y, o.width, o.height), paint);
        }
      }

      // DEBUG check hitbox khi image nhỏ
      paint.color = Colors.red.withOpacity(0.3);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 2;
      canvas.drawRect(Rect.fromLTWH(o.x, o.y, o.width, o.height), paint);
      paint.style = PaintingStyle.fill;
    }

    // Items
    for (final it in controller.items) {
      String imgKey = 'item_${it.type.name}';
      if (images[imgKey] != null) {
        paintImage(
          canvas: canvas,
          rect: Rect.fromLTWH(it.x, it.y, it.size, it.size),
          image: images[imgKey]!,
        );
      } else {
        switch (it.type) {
          case ItemType.heal:
            paint.color = Colors.pink.shade300;
            break;
          case ItemType.shield:
            paint.color = Colors.blue.shade300;
            break;
          case ItemType.bird:
            paint.color = Colors.yellow.shade600;
            break;
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(it.x, it.y, it.size, it.size),
            const Radius.circular(6),
          ),
          paint,
        );
      }
    }

    // Dino/Bird
    final dinoTop = controller.dino.top();

    String imageKey = controller.birdModeActive ? 'bird' : 'dino';

    if (images[imageKey] != null) {
      paintImage(
        canvas: canvas,
        rect: Rect.fromLTWH(
          controller.dino.x,
          dinoTop,
          controller.dino.width,
          controller.dino.height,
        ),
        image: images[imageKey]!,
      );
    } else {
      if (controller.birdModeActive) {
        paint.color = Colors.yellow.shade700;
      } else {
        paint.color = Colors.green.shade700;
      }

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            controller.dino.x,
            dinoTop,
            controller.dino.width,
            controller.dino.height,
          ),
          const Radius.circular(8),
        ),
        paint,
      );
      if (controller.birdModeActive) {
        paint.color = Colors.orange.shade300;
        canvas.drawOval(
          Rect.fromLTWH(
            controller.dino.x + controller.dino.width * 0.3,
            dinoTop + controller.dino.height * 0.4,
            20,
            8,
          ),
          paint,
        );
      }

      // DEBUG: Vẽ hitbox của dino
      // final margin = 8.0;
      // paint.color = Colors.yellow.withOpacity(0.5);
      // paint.style = PaintingStyle.stroke;
      // paint.strokeWidth = 2;
      // canvas.drawRect(
      //   Rect.fromLTWH(
      //     controller.dino.x + margin,
      //     dinoTop + margin,
      //     controller.dino.width - margin * 2,
      //     controller.dino.height - margin * 2,
      //   ),
      //   paint,
      // );
      // paint.style = PaintingStyle.fill;
    }

    // HUD: HP
    final hpX = 12.0;
    final hpY = 12.0;
    final maxHp = 5;
    final barW = 140.0;
    final unitW = barW / maxHp;
    for (int i = 0; i < maxHp; i++) {
      paint.color = i < controller.hp
          ? const ui.Color.fromARGB(255, 0, 248, 58)
          : const ui.Color.fromARGB(255, 0, 0, 0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(hpX + i * (unitW + 6), hpY, unitW, 14),
          const Radius.circular(4),
        ),
        paint,
      );
    }

    // HUD: Status
    final statusX = hpX;
    final statusY = hpY + 24;
    if (controller.shieldActive) {
      final tp = _textPainter('Shield', 14, Colors.blue.shade700);
      tp.paint(canvas, Offset(statusX, statusY));
    }
    if (controller.birdModeActive) {
      final remaining = controller.birdModeTimer.ceil();
      final tp2 = _textPainter(
        'Bird Mode: ${remaining}s',
        14,
        Colors.yellow.shade700,
      );
      tp2.paint(canvas, Offset(statusX + 80, statusY));
    }

    // Score
    final scoreTp = _textPainter(
      'Score: ${controller.scoreSeconds}',
      20,
      Colors.black,
    );
    scoreTp.paint(canvas, Offset(size.width - 140, 12));

    // Start hint
    if (!controller.running && !controller.gameOver) {
      final t = _textPainter('TAP TO START', 28, Colors.black);
      t.paint(
        canvas,
        Offset(size.width / 2 - t.width / 2, size.height / 2 - 40),
      );
    }

    // Game over overlay
    if (controller.gameOver) {
      paint.color = Colors.black.withOpacity(0.5);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
      final t1 = _textPainter('GAME OVER', 36, Colors.white);
      t1.paint(
        canvas,
        Offset(size.width / 2 - t1.width / 2, size.height / 2 - 60),
      );
      final t2 = _textPainter(
        'Score: ${controller.scoreSeconds}',
        22,
        Colors.white,
      );
      t2.paint(
        canvas,
        Offset(size.width / 2 - t2.width / 2, size.height / 2 - 10),
      );
      final t3 = _textPainter('Tap to restart', 18, Colors.white);
      t3.paint(
        canvas,
        Offset(size.width / 2 - t3.width / 2, size.height / 2 + 30),
      );
    }
  }

  TextPainter _textPainter(String text, double size, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    return tp;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
