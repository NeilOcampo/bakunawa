import 'dart:async';

import 'package:flame/components.dart';
import 'package:flame_tiled/flame_tiled.dart';
import 'package:pixel_adventure/components/background_tile.dart';
import 'package:pixel_adventure/components/checkpoint.dart';
import 'package:pixel_adventure/components/bunny.dart';
import 'package:pixel_adventure/components/collision_block.dart';
import 'package:pixel_adventure/components/fruit.dart';
import 'package:pixel_adventure/components/player.dart';
import 'package:pixel_adventure/components/spike_head.dart';
import 'package:pixel_adventure/pixel_adventure.dart';

class Level extends World with HasGameReference<PixelAdventure> {
  final String levelName;
  final Player player;
  Level({required this.levelName, required this.player});
  late TiledComponent level;
  List<CollisionBlock> collisionBlocks = [];

  @override
  FutureOr<void> onLoad() async {
    // 1. I-load ang level map
    level = await TiledComponent.load('$levelName.tmx', Vector2.all(16));
    add(level);

    _scrollingBackground();
    _spawningObjects();
    _addCollisions();

    return super.onLoad();
  }

  void _scrollingBackground() {
    final backgroundLayer = level.tileMap.getLayer('Background');
    if (backgroundLayer != null) {
      final backgroundColor = backgroundLayer.properties.getValue('BackgroundColor');
      add(BackgroundTile(
        color: backgroundColor ?? 'Gray',
        position: Vector2(0, 0),
      ));
    }
  }

  void _spawningObjects() {
    final spawnPointsLayer = level.tileMap.getLayer<ObjectGroup>('Spawnpoints');

    if (spawnPointsLayer != null) {
      for (final spawnPoint in spawnPointsLayer.objects) {
        final String name = spawnPoint.name.toLowerCase();
        final String type = spawnPoint.type.toLowerCase();
        final String cls = spawnPoint.class_.toLowerCase();

        // 1. Player Spawning (Ninja Frog)
        if (name == 'player' || type == 'player' || cls == 'player') {
          player.position = Vector2(spawnPoint.x, spawnPoint.y);
          player.scale.x = 1;
          player.startingPosition = Vector2(spawnPoint.x, spawnPoint.y);
          player.velocity = Vector2.zero();
          add(player);
          game.camera.follow(player);
        } 
        // 2. Fruit Spawning
        else if (name == 'fruit' || type == 'fruit' || cls == 'fruit' || spawnPoint.name.isNotEmpty) {
           // Fallback para sa fruits
           if (spawnPoint.name != 'Player' && spawnPoint.name != 'Saw' && spawnPoint.name != 'Chicken' && spawnPoint.name != 'Checkpoint') {
              add(Fruit(
                fruit: spawnPoint.name,
                position: Vector2(spawnPoint.x, spawnPoint.y),
                size: Vector2(spawnPoint.width, spawnPoint.height),
              ));
           }
        }

        // 3. Spike Head Spawning (Replacing Saw)
        if (name == 'saw' || type == 'saw' || cls == 'saw' || name == 'spikehead' || cls == 'spikehead') {
          final isVertical = spawnPoint.properties.getValue('isVertical');
          final offNeg = spawnPoint.properties.getValue('offNeg');
          final offPos = spawnPoint.properties.getValue('offPos');
          add(SpikeHead(
            isVertical: isVertical ?? false,
            offNeg: offNeg?.toDouble() ?? 0,
            offPos: offPos?.toDouble() ?? 0,
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          ));
        } 
        // 4. Bunny Spawning (Replacing Chicken)
        else if (name == 'chicken' || type == 'chicken' || name == 'bunny' || cls == 'bunny') {
          final offNeg = spawnPoint.properties.getValue('offNeg');
          final offPos = spawnPoint.properties.getValue('offPos');
          add(Bunny(
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
            offNeg: offNeg?.toDouble() ?? 0,
            offPos: offPos?.toDouble() ?? 0,
          ));
        } 
        // 5. Checkpoint Spawning
        else if (name == 'checkpoint' || type == 'checkpoint' || cls == 'checkpoint') {
          add(Checkpoint(
            position: Vector2(spawnPoint.x, spawnPoint.y),
            size: Vector2(spawnPoint.width, spawnPoint.height),
          ));
        }
      }
    }
  }

  void _addCollisions() {
    final collisionsLayer = level.tileMap.getLayer<ObjectGroup>('Collisions');
    if (collisionsLayer != null) {
      for (final collision in collisionsLayer.objects) {
        final platform = CollisionBlock(
          position: Vector2(collision.x, collision.y),
          size: Vector2(collision.width, collision.height),
          isPlatform: (collision.name.toLowerCase() == 'platform' || collision.class_.toLowerCase() == 'platform' || collision.type.toLowerCase() == 'platform'),
        );
        collisionBlocks.add(platform);
        add(platform);
      }
    }
    player.collisionBlocks = collisionBlocks;
  }
}
