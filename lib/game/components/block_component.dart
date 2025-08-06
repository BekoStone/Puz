import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../box_hooks_game.dart';
import '../../services/asset_manager.dart';
import '../../core/theme.dart';
import 'game_scene.dart';

class BlockComponent extends PositionComponent
    with HasGameRef<BoxHooksGame>, DragCallbacks {
  // ✨ ENHANCED: Larger cells for better visibility
  static const double cellSize = 40.0; // Increased from 27
  static const double spacing = 3.0; // Increased spacing
  static const double borderRadius = 6.0; // Rounded corners

  final List<List<int>> shape;
  bool isLocked = false;
  late Vector2 originalPosition;
  bool _isDragging = false;
  late Color _blockColor;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  static const double _collisionTolerance = 2.0;

  BlockComponent({required this.shape}) {
    final width = shape[0].length;
    final height = shape.length;

    // ✨ Calculate size with larger cells
    size = Vector2(
      width * (cellSize + spacing) - spacing,
      height * (cellSize + spacing) - spacing,
    );

    // ✨ Assign random cheerful color
    _blockColor = AppTheme.blockColors[
        (shape.hashCode % AppTheme.blockColors.length).abs()
    ];

    priority = 1;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    originalPosition = position.clone();

    // ✨ Create animated cells with modern design
    for (int row = 0; row < shape.length; row++) {
      for (int col = 0; col < shape[row].length; col++) {
        if (shape[row][col] == 1) {
          final cellComponent = _createEnhancedCell(row, col);
          add(cellComponent);
        }
      }
    }

    // ✨ Add subtle entrance animation
    add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.3, curve: Curves.elasticOut),
      onComplete: () {},
    ));
  }

  RectangleComponent _createEnhancedCell(int row, int col) {
    final cellPosition = Vector2(
      col * (cellSize + spacing),
      row * (cellSize + spacing),
    );

    // ✅ مكعب بسيط بلون واحد صافي - بدون أي تأثيرات
    final mainCell = RectangleComponent(
      position: cellPosition,
      size: Vector2(cellSize, cellSize),
      paint: Paint()
        ..color = _blockColor, // لون صافي فقط - بدون gradient
    );

    // ✅ حدود بسيطة جداً (اختيارية)
    final border = RectangleComponent(
      position: cellPosition,
      size: Vector2(cellSize, cellSize),
      paint: Paint()
        ..color = Colors.white.withAlpha(77)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    add(border);
    
    return mainCell;
  }

  @override
  void onDragStart(DragStartEvent event) {
    if (isLocked) return;
    
    _isDragging = true;
    priority = 15;
    
    // ✅ تأثير بسيط جداً - scale فقط بدون glow
    add(ScaleEffect.to(
      Vector2.all(1.05), // تكبير صغير فقط
      EffectController(duration: 0.15, curve: Curves.easeOut),
    ));
    
    AssetManager.playSfx('sfx_click');
    super.onDragStart(event);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (isLocked) return;
    position += event.localDelta;
    super.onDragUpdate(event);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    if (isLocked) return;
    
    _isDragging = false;
    priority = 1;
    
    // ✅ إرجاع الحجم الطبيعي بدون تأثيرات زائدة
    add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.2, curve: Curves.easeOut),
    ));
    
    final scenes = gameRef.children.whereType<GameScene>();
    if (scenes.isEmpty) {
      _snapBackWithAnimation();
      AssetManager.playSfx('sfx_error');
      return;
    }
    
    final scene = scenes.first;
    final snapPosition = scene.getSnapPosition(absolutePosition);

    if (_hasCollisionWithActiveBlocks(scene, snapPosition)) {
      _snapBackWithAnimation();
      AssetManager.playSfx('sfx_error');
      return;
    }

    if (!scene.canPlaceBlock(this, snapPosition)) {
      _snapBackWithAnimation();
      AssetManager.playSfx('sfx_error');
      return;
    }

    // ✅ حركة بسيطة للوضع
    final targetPosition = snapPosition - scene.position;
    add(MoveEffect.to(
      targetPosition,
      EffectController(duration: 0.25, curve: Curves.easeOut),
      onComplete: () {
        position = targetPosition;
        isLocked = true;
        originalPosition = position.clone();
        
        scene.markBlockOccupied(this, snapPosition);
        scene.activeBlocks.remove(this);

        if (scene.activeBlocks.isEmpty) {
          scene.spawnThreeBlocks();
        }
      },
    ));

    AssetManager.playSfx('sfx_drop');
    super.onDragEnd(event);
  }

  void _snapBackWithAnimation() {
    add(MoveEffect.to(
      originalPosition,
      EffectController(duration: 0.3, curve: Curves.elasticOut),
      onComplete: () {
        position = originalPosition.clone();
      },
    ));
  }

  void _addGlowEffect() {
    // ✅ إزالة تأثير الـ glow تماماً - لا نريد أي تأثيرات خارجية
    // لن نضيف أي glow effect
  }

  void _removeGlowEffect() {
    // ✅ إزالة أي تأثيرات موجودة
    children.whereType<RectangleComponent>()
        .where((comp) => comp.position.x < 0 || comp.position.y < 0)
        .forEach((comp) => comp.removeFromParent());
  }

  bool _hasCollisionWithActiveBlocks(GameScene scene, Vector2 snapPosition) {
    final futureRect = _getRectAtPosition(snapPosition);
    
    for (final other in scene.activeBlocks) {
      if (other != this && !other.isLocked) {
        final otherRect = other.toRect();
        if (_rectsOverlapWithTolerance(futureRect, otherRect)) {
          return true;
        }
      }
    }
    return false;
  }

  bool _rectsOverlapWithTolerance(Rect rect1, Rect rect2) {
    return rect1.left < rect2.right - _collisionTolerance &&
           rect2.left < rect1.right - _collisionTolerance &&
           rect1.top < rect2.bottom - _collisionTolerance &&
           rect2.top < rect1.bottom - _collisionTolerance;
  }

  Rect _getRectAtPosition(Vector2 pos) {
    return Rect.fromLTWH(pos.x, pos.y, size.x, size.y);
  }

  @override
  void onDragCancel(DragCancelEvent event) {
    if (isLocked) return;
    
    _isDragging = false;
    priority = 1;
    
    // ✅ إرجاع بسيط بدون تأثيرات زائدة
    _snapBackWithAnimation();
    AssetManager.playSfx('sfx_error');
    
    super.onDragCancel(event);
  }

  void resetToOriginal() {
    position = originalPosition.clone();
    isLocked = false;
    _isDragging = false;
    priority = 1;
    scale = Vector2.all(1.0);
  }

  void updateOriginalPosition(Vector2 newPosition) {
    originalPosition = newPosition.clone();
    position = newPosition.clone();
  }

  Rect toRect() {
    return Rect.fromLTWH(
      absolutePosition.x,
      absolutePosition.y,
      size.x,
      size.y,
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // ✅ بدون أي تأثيرات إضافية - المكعب بسيط ونظيف
    // لا glow, لا shadows, لا تأثيرات خارجية
  }

  bool canBePlacedAnywhere(GameScene scene) {
    const int gridSize = GameScene.gridSize;
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final testPosition = scene.gridPositions[row][col];
        if (scene.canPlaceBlock(this, testPosition) && 
            !_hasCollisionWithActiveBlocks(scene, testPosition)) {
          return true;
        }
      }
    }
    return false;
  }

  int get cellCount {
    int count = 0;
    for (final row in shape) {
      for (final cell in row) {
        if (cell == 1) count++;
      }
    }
    return count;
  }

  Vector2 get shapeDimensions {
    return Vector2(shape[0].length.toDouble(), shape.length.toDouble());
  }

  Color get blockColor => _blockColor;
}