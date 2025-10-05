import 'package:flutter/material.dart';
import '../domain/models.dart';

typedef DirectionCallback = void Function(Direction dir);

class Controls extends StatelessWidget {
  final DirectionCallback onDirection;

  const Controls({super.key, required this.onDirection});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          children: [
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_up),
              onPressed: () => onDirection(Direction.up),
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_left),
                  onPressed: () => onDirection(Direction.left),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.keyboard_arrow_right),
                  onPressed: () => onDirection(Direction.right),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.keyboard_arrow_down),
              onPressed: () => onDirection(Direction.down),
            ),
          ],
        ),
      ],
    );
  }
}
