import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../core/theme.dart';

class BlockSlotComponent extends PositionComponent {
  // ✨ ENHANCED: Larger, more visible slots
  static const double slotWidth = 95.0; // Increased from 67.5
  static const double slotHeight = 95.0; // Increased from 67.5

  final int index;
  late RectangleComponent _background;
  late RectangleComponent _border;
  late RectangleComponent _innerHighlight;
  late RectangleComponent _glow;

  BlockSlotComponent({required this.index}) {
    size = Vector2(slotWidth, slotHeight);
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // ✨ Gradient background with unique colors per slot
    final slotColors = [
      AppTheme.primaryPurple,
      AppTheme.primaryBlue,
      AppTheme.primaryPink,
    ];
    final slotColor = slotColors[index % slotColors.length];
    
    // ✨ Subtle glow effect
    _glow = RectangleComponent(
      position: Vector2(-3, -3),
      size: size + Vector2(6, 6),
      paint: Paint()
        ..color = slotColor.withAlpha(51)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    add(_glow);
    
    // ✨ Main background with gradient
    _background = RectangleComponent(
      size: size,
      paint: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            slotColor.withAlpha(38),
            slotColor.withAlpha(13),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.x, size.y)),
    );
    add(_background);
    
    // ✨ Animated border
    _border = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = slotColor.withAlpha(153)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    add(_border);
    
    // ✨ Inner highlight for depth
    _innerHighlight = RectangleComponent(
      position: Vector2(2, 2),
      size: size - Vector2(4, 4),
      paint: Paint()
        ..color = Colors.white.withAlpha(26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    add(_innerHighlight);
    
    // ✨ Add slot number indicator
    final slotNumber = TextComponent(
      text: '${index + 1}',
      position: Vector2(size.x - 8, 8),
      anchor: Anchor.topRight,
      textRenderer: TextPaint(
        style: TextStyle(
          color: slotColor.withAlpha(179),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    add(slotNumber);
    
    // ✨ Add subtle pulsing animation
    _addPulseAnimation();
  }

  void _addPulseAnimation() {
    _border.add(
      OpacityEffect.fadeOut(
        EffectController(
          duration: 2.0,
          infinite: true,
          alternate: true,
        ),
      ),
    );
    
    _glow.add(
      OpacityEffect.fadeIn(
        EffectController(
          duration: 3.0,
          infinite: true,
          alternate: true,
        ),
      ),
    );
  }

  // ✨ Highlight when block is being dragged over
  void highlightSlot(bool highlight) {
    if (highlight) {
      _background.paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppTheme.primaryYellow.withAlpha(77),
          AppTheme.primaryYellow.withAlpha(26),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
      
      _border.paint.color = AppTheme.primaryYellow;
      
      // Add glow effect
      add(ScaleEffect.by(
        Vector2.all(0.05),
        EffectController(duration: 0.2),
        onComplete: () {
          add(ScaleEffect.to(
            Vector2.all(1.0),
            EffectController(duration: 0.2),
          ));
        },
      ));
    } else {
      // Reset to original colors
      final slotColors = [
        AppTheme.primaryPurple,
        AppTheme.primaryBlue,
        AppTheme.primaryPink,
      ];
      final slotColor = slotColors[index % slotColors.length];
      
      _background.paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          slotColor.withAlpha(38),
          slotColor.withAlpha(13),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
      
      _border.paint.color = slotColor.withAlpha(153);
    }
  }

  // ✨ Animation when block is placed
  void animateBlockPlaced() {
    add(ScaleEffect.by(
      Vector2.all(0.1),
      EffectController(duration: 0.1),
      onComplete: () {
        add(ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.1),
        ));
      },
    ));
    
    // Flash effect
    final flash = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = Colors.white.withAlpha(128),
    );
    add(flash);
    
    flash.add(
      OpacityEffect.fadeOut(
        EffectController(duration: 0.3),
        onComplete: () {
          flash.removeFromParent();
        },
      ),
    );
  }
}