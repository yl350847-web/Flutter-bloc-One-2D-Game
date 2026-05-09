import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../core/assets/game_assets.dart';
import '../star_core_game.dart';

class BackgroundGridComponent extends PositionComponent
    with HasGameReference<StarCoreGame> {
  BackgroundGridComponent() : super(anchor: Anchor.topLeft);

  Sprite? _primaryTile;
  Sprite? _secondaryTile;
  Sprite? _structureSprite;
  Sprite? _crystalSprite;
  final List<_BackdropDecoration> _decorations = <_BackdropDecoration>[];

  @override
  Future<void> onLoad() async {
    _primaryTile = await Sprite.load(GameAssets.bgTilePrimary);
    _secondaryTile = await Sprite.load(GameAssets.bgTileSecondary);
    _structureSprite = await Sprite.load(GameAssets.bgStructure);
    _crystalSprite = await Sprite.load(GameAssets.bgCrystal);
    _rebuildDecorations();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _rebuildDecorations();
  }

  @override
  void render(Canvas canvas) {
    final rect = size.toRect();
    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF07101C), Color(0xFF0E1D2D), Color(0xFF08111F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect);
    final linePaint = Paint()
      ..color = const Color(0x161E7AAA)
      ..strokeWidth = 1;

    canvas.drawRect(rect, backgroundPaint);

    final primaryTile = _primaryTile;
    final secondaryTile = _secondaryTile;
    const tileSize = 48.0;
    if (primaryTile != null && secondaryTile != null) {
      for (double x = 0; x <= size.x + tileSize; x += tileSize) {
        for (double y = 0; y <= size.y + tileSize; y += tileSize) {
          final sprite =
              ((x / tileSize).round() + (y / tileSize).round()).isEven
              ? primaryTile
              : secondaryTile;
          sprite.render(
            canvas,
            position: Vector2(x, y),
            size: Vector2.all(tileSize),
            anchor: Anchor.topLeft,
          );
        }
      }
    }

    const step = 96.0;
    for (double x = 0; x <= size.x; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.y), linePaint);
    }
    for (double y = 0; y <= size.y; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.x, y), linePaint);
    }

    for (final decoration in _decorations) {
      final sprite = decoration.kind == _BackdropDecorationKind.structure
          ? _structureSprite
          : _crystalSprite;
      sprite?.render(
        canvas,
        position: decoration.position,
        size: decoration.size,
        anchor: Anchor.center,
        overridePaint: Paint()
          ..color = Colors.white.withValues(alpha: decoration.opacity),
      );
    }
  }

  void _rebuildDecorations() {
    _decorations
      ..clear()
      ..addAll(_buildDecorations());
  }

  List<_BackdropDecoration> _buildDecorations() {
    if (size.x <= 0 || size.y <= 0) {
      return const <_BackdropDecoration>[];
    }

    final random = math.Random(size.x.round() + size.y.round());
    final result = <_BackdropDecoration>[];
    final count = math.max(8, ((size.x * size.y) / 85000).round());

    for (int i = 0; i < count; i++) {
      final isStructure = i.isEven;
      result.add(
        _BackdropDecoration(
          kind: isStructure
              ? _BackdropDecorationKind.structure
              : _BackdropDecorationKind.crystal,
          position: Vector2(
            40 + random.nextDouble() * math.max(1, size.x - 80),
            40 + random.nextDouble() * math.max(1, size.y - 80),
          ),
          size: isStructure
              ? Vector2.all(26 + random.nextDouble() * 14)
              : Vector2.all(18 + random.nextDouble() * 8),
          opacity: isStructure ? 0.22 : 0.34,
        ),
      );
    }

    return result;
  }
}

enum _BackdropDecorationKind { structure, crystal }

class _BackdropDecoration {
  const _BackdropDecoration({
    required this.kind,
    required this.position,
    required this.size,
    required this.opacity,
  });

  final _BackdropDecorationKind kind;
  final Vector2 position;
  final Vector2 size;
  final double opacity;
}
