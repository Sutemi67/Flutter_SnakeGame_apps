import 'dart:async';
import 'dart:math';

import 'models.dart';
import 'package:flutter/foundation.dart';

/// Simple game controller: manages snake, food, direction, ticks and game state.
class GameController extends ChangeNotifier {
  static const int rows = 20;
  static const int cols = 20;
  static const Duration tickDuration = Duration(milliseconds: 150);

  final Random _rnd = Random();

  List<Cell> snake = [];
  late Cell food;
  Direction direction = Direction.right;
  bool isRunning = false;
  bool isGameOver = false;

  Timer? _timer;

  void start() {
    _timer?.cancel();
    isGameOver = false;
    isRunning = true;
    direction = Direction.right;
    snake = [Cell(cols ~/ 2 - 1, rows ~/ 2), Cell(cols ~/ 2, rows ~/ 2)];
    _placeFood();
    _timer = Timer.periodic(tickDuration, (_) => tick());
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    isRunning = false;
    notifyListeners();
  }

  void dispose() {
    _timer?.cancel();
    // also notify listeners in case UI wants to cleanup
    // but do not call super.dispose() as ChangeNotifier has no override here
    super.dispose();
  }

  void _placeFood() {
    while (true) {
      final f = Cell(_rnd.nextInt(cols), _rnd.nextInt(rows));
      if (!snake.contains(f)) {
        food = f;
        return;
      }
    }
  }

  void tick() {
    if (!isRunning || isGameOver) return;
    final head = snake.last;
    Cell newHead;
    switch (direction) {
      case Direction.up:
        newHead = Cell(head.x, head.y - 1);
        break;
      case Direction.down:
        newHead = Cell(head.x, head.y + 1);
        break;
      case Direction.left:
        newHead = Cell(head.x - 1, head.y);
        break;
      case Direction.right:
        newHead = Cell(head.x + 1, head.y);
        break;
    }

    // wall collision
    if (newHead.x < 0 ||
        newHead.x >= cols ||
        newHead.y < 0 ||
        newHead.y >= rows) {
      _gameOver();
      return;
    }
    // self collision
    if (snake.contains(newHead)) {
      _gameOver();
      return;
    }

    snake.add(newHead);
    if (newHead == food) {
      _placeFood();
    } else {
      snake.removeAt(0);
    }
    notifyListeners();
  }

  void _gameOver() {
    _timer?.cancel();
    isGameOver = true;
    isRunning = false;
    notifyListeners();
  }

  void changeDirection(Direction newDir) {
    // prevent reversal
    if ((direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left) ||
        (direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up)) {
      return;
    }
    direction = newDir;
    // changing direction is immediate input; notify UI if needed
    notifyListeners();
  }
}
