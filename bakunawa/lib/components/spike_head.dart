import 'dart:async';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:pixel_adventure/pixel_adventure.dart';

enum SpikeHeadState { idle, blink, hit }

class SpikeHead extends SpriteAnimationGroupComponent
    with HasGameReference<PixelAdventure> {
  final bool isVertical;
  final double offNeg;
  final double offPos;

  SpikeHead({
    this.isVertical = false,
    this.offNeg = 0,
    this.offPos = 0,
    super.position,
    super.size,
  });

  static const double speed = 50;
  static const tileSize = 16;
  double moveDirection = 1;
  double rangeNeg = 0;
  double rangePos = 0;

  @override
  FutureOr<void> onLoad() {
    priority = -1;
    add(RectangleHitbox(
      position: Vector2(5, 5),
      size: Vector2(44, 42),
    ));

    if (isVertical) {
      rangeNeg = position.y - offNeg * tileSize;
      rangePos = position.y + offPos * tileSize;
    } else {
      rangeNeg = position.x - offNeg * tileSize;
      rangePos = position.x + offPos * tileSize;
    }

    _loadAllAnimations();
    return super.onLoad();
  }

  @override
  void update(double dt) {
    if (isVertical) {
      _moveVertically(dt);
    } else {
      _moveHorizontally(dt);
    }
    super.update(dt);
  }

  void _loadAllAnimations() {
    final idleAnimation = SpriteAnimation.fromFrameData(
      game.images.fromCache('Traps/Spike Head/Idle.png'),
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 1,
        textureSize: Vector2(54, 52),
      ),
    );

    final blinkAnimation = SpriteAnimation.fromFrameData(
      game.images.fromCache('Traps/Spike Head/Blink (54x52).png'),
      SpriteAnimationData.sequenced(
        amount: 4,
        stepTime: 0.05,
        textureSize: Vector2(54, 52),
      ),
    );

    animations = {
      SpikeHeadState.idle: idleAnimation,
      SpikeHeadState.blink: blinkAnimation,
    };

    current = SpikeHeadState.idle;
  }

  void _moveVertically(double dt) {
    if (position.y >= rangePos) {
      moveDirection = -1;
    } else if (position.y <= rangeNeg) {
      moveDirection = 1;
    }
    position.y += moveDirection * speed * dt;
  }

  void _moveHorizontally(double dt) {
    if (position.x >= rangePos) {
      moveDirection = -1;
    } else if (position.x <= rangeNeg) {
      moveDirection = 1;
    }
    position.x += moveDirection * speed * dt;
  }
}
