import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/game_controller.dart';
import '../domain/models.dart';
import 'controls.dart';
import 'snake_painter.dart';

class SnakePage extends StatefulWidget {
  const SnakePage({super.key});

  @override
  State<SnakePage> createState() => _SnakePageState();
}

class _SnakePageState extends State<SnakePage> {
  final GameController _controller = GameController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool _onKey(RawKeyEvent e) {
    if (e is RawKeyDownEvent) {
      final k = e.logicalKey;
      if (k == LogicalKeyboardKey.arrowUp || k == LogicalKeyboardKey.keyW) {
        _controller.changeDirection(Direction.up);
        return true;
      }
      if (k == LogicalKeyboardKey.arrowDown || k == LogicalKeyboardKey.keyS) {
        _controller.changeDirection(Direction.down);
        return true;
      }
      if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
        _controller.changeDirection(Direction.left);
        return true;
      }
      if (k == LogicalKeyboardKey.arrowRight || k == LogicalKeyboardKey.keyD) {
        _controller.changeDirection(Direction.right);
        return true;
      }
      if (k == LogicalKeyboardKey.space && _controller.isGameOver) {
        _controller.start();
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final rows = GameController.rows;
    final cols = GameController.cols;

    return Scaffold(
      appBar: AppBar(title: const Text('Snake'), centerTitle: true),
      body: RawKeyboardListener(
        focusNode: _focusNode,
        autofocus: true,
        onKey: _onKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = min(constraints.maxWidth, constraints.maxHeight - 120);
            final cellSize = size / max(rows, cols);

            return Column(
              children: [
                const SizedBox(height: 8),
                Visibility(
                  visible:
                      kIsWeb ||
                      Theme.of(context).platform == TargetPlatform.windows ||
                      Theme.of(context).platform == TargetPlatform.linux ||
                      Theme.of(context).platform == TargetPlatform.macOS,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'Use arrow keys (or WASD) to move. Press Space to restart when game over.',
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SizedBox(
                      width: cellSize * cols,
                      height: cellSize * rows,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          color: Colors.grey[900],
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size(cellSize * cols, cellSize * rows),
                                painter: SnakePainter(
                                  controller: _controller,
                                  cellSize: cellSize,
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _controller,
                                builder: (context, _) {
                                  if (!_controller.isGameOver)
                                    return const SizedBox.shrink();
                                  return Positioned.fill(
                                    child: Container(
                                      color: Colors.black.withOpacity(0.6),
                                      child: Center(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'Game Over',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineMedium
                                                  ?.copyWith(
                                                    color: Colors.white,
                                                  ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Score: ${_controller.snake.length - 2}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 12),
                                            ElevatedButton(
                                              onPressed: _controller.start,
                                              child: const Text('Restart'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) =>
                      Controls(onDirection: _controller.changeDirection),
                ),
                const SizedBox(height: 8),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) =>
                      Text('Score: ${_controller.snake.length - 2}'),
                ),
                const SizedBox(height: 8),
                Visibility(
                  visible:
                      kIsWeb ||
                      Theme.of(context).platform == TargetPlatform.windows ||
                      Theme.of(context).platform == TargetPlatform.linux ||
                      Theme.of(context).platform == TargetPlatform.macOS,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.0),
                    child: Text(
                      'Use arrow keys (or WASD) to move. Press Space to restart when game over.',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    );
  }
}
