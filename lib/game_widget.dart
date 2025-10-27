import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'game_controller.dart';
import 'game_painter.dart';

class GameWidget extends StatefulWidget {
  const GameWidget({super.key});

  @override
  State<GameWidget> createState() => _GameWidgetState();
}

class _GameWidgetState extends State<GameWidget>
    with SingleTickerProviderStateMixin {
  late final GameController controller;
  late final AnimationController _ticker;
  int _lastMs = 0;

  final Map<String, ui.Image?> _images = {};
  bool _imagesLoaded = false;

  @override
  void initState() {
    super.initState();
    controller = GameController();

    _loadImages();

    _ticker =
        AnimationController(vsync: this, duration: const Duration(days: 365))
          ..addListener(_onTick)
          ..repeat();

    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

//ham load anh
  Future<void> _loadImages() async {
    final imageNames = [
      'dino',
      'bird',
      'obstacle',
      'pipe',
      'pipe2',
      'item_heal',
      'item_shield',
      'item_bird',
      'cloud',
      'ground',
    ];

    for (final name in imageNames) {
      try {
        _images[name] = await _loadImage('assets/images/$name.png');
        print('Loaded: $name');
      } catch (e) {
        print('Failed to load $name: $e');
        _images[name] = null;
      }
    }

    setState(() {
      _imagesLoaded = true;
    });
  }

  Future<ui.Image> _loadImage(String path) async {
    final data = await rootBundle.load(path);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  void _onTick() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastMs == 0) {
      _lastMs = now;
      return;
    }
    var dt = (now - _lastMs) / 1000.0;
    if (dt > 0.05) dt = 0.05;
    _lastMs = now;

    final size = MediaQuery.maybeOf(context)?.size;
    if (size == null) return;
    controller.setScreen(size.width, size.height);

    controller.update(dt);
    setState(() {});
  }

  @override
  void dispose() {
    _ticker.stop();
    _ticker.dispose();
    super.dispose();
  }

  void _onTap() {
    if (!controller.running && controller.gameOver) {
      controller.start();
      return;
    }

    if (!controller.running) {
      controller.start();
      return;
    }

    controller.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      behavior: HitTestBehavior.opaque,
      child: _imagesLoaded
          ? CustomPaint(
              size: MediaQuery.of(context).size,
              painter: GamePainter(controller, _images),
            )
          : Container(
              color: const Color(0xFFCEF0FF),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Loading assets...',
                      style: TextStyle(fontSize: 18, color: Colors.black54),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
