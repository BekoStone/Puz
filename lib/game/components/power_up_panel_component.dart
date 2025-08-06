import 'package:box_shot/game/components/game_scene.dart';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../box_hooks_game.dart';
import '../managers/power_up_manager.dart';
import '../../services/asset_manager.dart';
import '../../core/theme.dart';

class PowerUpPanelComponent extends PositionComponent with HasGameRef<BoxHooksGame>, TapCallbacks {
  // ✨ ENHANCED: Larger, more accessible design
  static const double panelHeight = 70;
  static const double buttonWidth = 100;
  static const double buttonHeight = 60;
  static const double buttonSpacing = 20;
  
  final Map<PowerUpType, PowerUpButtonComponent> _powerUpButtons = {};
  late RectangleComponent _panelBackground;
  late RectangleComponent _panelBorder;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // ✨ Calculate panel dimensions
    final totalButtonsWidth = (PowerUpManager.powerUps.length * buttonWidth) + 
                             ((PowerUpManager.powerUps.length - 1) * buttonSpacing);
    final panelWidth = totalButtonsWidth + 40; // 20px padding on each side
    
    // ✅ إلتصاق مباشر بالجدول بدون أي مسافة
    final screenHeight = gameRef.size.y;
    final gridBottomY = GameScene.appBarHeight + GameScene.margin + 
                       (screenHeight - GameScene.appBarHeight - GameScene.adBannerHeight - 
                        GameScene.slotsHeight - GameScene.powerUpPanelHeight - (GameScene.margin * 4)) * 0.85;
    final panelY = gridBottomY - 5; // ✅ إلتصاق مباشر - حتى تداخل بسيط
    
    size = Vector2(panelWidth, panelHeight);
    position = Vector2((gameRef.size.x - panelWidth) / 2, panelY);
    
    _createEnhancedPanelBackground();
    _createPowerUpButtons();
    
    print('🔥 Enhanced power-up panel loaded at: $position');
  }

  void clearInstructions() {
    children.whereType<TextComponent>().forEach((text) {
      if (text.text.contains('Tap grid to use')) {
        text.removeFromParent();
      }
    });
  }
  
  void _createEnhancedPanelBackground() {
    // ✨ Modern gradient background
    _panelBackground = RectangleComponent(
      size: size,
      paint: Paint()
        ..shader = AppTheme.primaryGradient.createShader(
          Rect.fromLTWH(0, 0, size.x, size.y),
        ),
    );
    
    // ✨ Glowing border effect
    _panelBorder = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = Colors.white.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    
    // ✨ Inner highlight
    final innerHighlight = RectangleComponent(
      position: Vector2(1, 1),
      size: size - Vector2(2, 2),
      paint: Paint()
        ..color = Colors.white.withOpacity(0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    
    add(_panelBackground);
    add(_panelBorder);
    add(innerHighlight);
    
    // ✨ Add subtle pulse animation
    _panelBorder.add(
      OpacityEffect.fadeIn(
        EffectController(
          duration: 2,
          infinite: true,
          alternate: true,
        ),
      ),
    );
  }

  void _createPowerUpButtons() {
    // ✨ Horizontal layout with better spacing
    double xPosition = 20; // Start with padding
    const yPosition = panelHeight / 2;
    
    for (final entry in PowerUpManager.powerUps.entries) {
      final type = entry.key;
      final data = entry.value;
      
      final button = PowerUpButtonComponent(
        type: type,
        data: data,
        position: Vector2(xPosition + buttonWidth / 2, yPosition),
        onPressed: () => _onPowerUpPressed(type),
        getCount: () => _getPowerUpCount(type),
        isEnabled: () => _isPowerUpEnabled(type),
      );
      
      _powerUpButtons[type] = button;
      add(button);
      
      xPosition += buttonWidth + buttonSpacing;
    }
    
    print('🔥 Created ${_powerUpButtons.length} enhanced power-up buttons');
  }

  void _onPowerUpPressed(PowerUpType type) {
    print('🔥 Power-up button pressed: ${PowerUpManager.powerUps[type]!.name}');
    
    final gameScene = gameRef.children.whereType<GameScene>().firstOrNull;
    if (gameScene != null) {
      print('✅ Found game scene, activating power-up...');
      
      // ✨ Add button feedback animation
      final button = _powerUpButtons[type];
      if (button != null) {
        button.addPressAnimation();
      }
      
      gameScene.activatePowerUp(type);
      _updateDisplay();
    } else {
      print('❌ No game scene found!');
      AssetManager.playSfx('sfx_error');
    }
  }

  int _getPowerUpCount(PowerUpType type) {
    final gameScene = gameRef.children.whereType<GameScene>().firstOrNull;
    return gameScene?.powerUpManager.getPowerUpCount(type) ?? 0;
  }

  bool _isPowerUpEnabled(PowerUpType type) {
    return _getPowerUpCount(type) > 0;
  }

  void updateDisplay() {
    _updateDisplay();
  }

  void _updateDisplay() {
    for (final button in _powerUpButtons.values) {
      button.updateAppearance();
    }
  }
}

class PowerUpButtonComponent extends PositionComponent with TapCallbacks {
  final PowerUpType type;
  final PowerUpData data;
  final VoidCallback onPressed;
  final int Function() getCount;
  final bool Function() isEnabled;
  
  late RectangleComponent _background;
  late RectangleComponent _border;
  late RectangleComponent _highlight;
  late TextComponent _iconText;
  late TextComponent _countText;
  late TextComponent _nameText;
  bool _isPressed = false;

  PowerUpButtonComponent({
    required this.type,
    required this.data,
    required this.onPressed,
    required this.getCount,
    required this.isEnabled,
    required Vector2 position,
  }) {
    this.position = position;
    size = Vector2(PowerUpPanelComponent.buttonWidth, PowerUpPanelComponent.buttonHeight);
    anchor = Anchor.center;
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // ✨ Enhanced background with gradient
    _background = RectangleComponent(
      size: size,
      paint: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            data.color.withOpacity(0.8),
            data.color.withOpacity(0.6),
          ],
        ).createShader(Rect.fromLTWH(0, 0, size.x, size.y)),
    );
    
    // ✨ Glowing border
    _border = RectangleComponent(
      size: size,
      paint: Paint()
        ..color = data.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    
    // ✨ Inner highlight for depth
    _highlight = RectangleComponent(
      position: Vector2(2, 2),
      size: size - Vector2(4, 4),
      paint: Paint()
        ..color = Colors.white.withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    
    // ✨ Larger, more prominent icon
    _iconText = TextComponent(
      text: data.icon,
      position: Vector2(size.x / 2, 16),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          fontSize: 24, // Increased from 16
        ),
      ),
    );
    
    // ✨ Bold, readable name
    _nameText = TextComponent(
      text: data.name.toUpperCase(),
      position: Vector2(size.x / 2, 32),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: AppTheme.buttonStyle.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    
    // ✨ Prominent count display
    _countText = TextComponent(
      text: '0',
      position: Vector2(size.x / 2, 48),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: AppTheme.scoreStyle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
    
    add(_background);
    add(_border);
    add(_highlight);
    add(_iconText);
    add(_nameText);
    add(_countText);
    
    updateAppearance();
  }

  void updateAppearance() {
    final count = getCount();
    final enabled = isEnabled();
    
    _countText.text = count.toString();
    
    if (_isPressed && enabled) {
      // ✨ Pressed state
      _background.paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          data.color,
          data.color.withOpacity(0.9),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
      _border.paint.color = Colors.white;
    } else if (enabled) {
      // ✨ Enabled state
      _background.paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          data.color.withOpacity(0.8),
          data.color.withOpacity(0.6),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
      _border.paint.color = data.color;
    } else {
      // ✨ Disabled state
      _background.paint.shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.grey.withOpacity(0.4),
          Colors.grey.withOpacity(0.2),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
      _border.paint.color = Colors.grey;
    }
    
    // ✨ Update text colors
    final textColor = enabled ? Colors.white : Colors.grey.shade400;
    _nameText.textRenderer = TextPaint(
      style: AppTheme.buttonStyle.copyWith(
        color: textColor,
        fontSize: 11,
        fontWeight: FontWeight.bold,
      ),
    );
    
    _countText.textRenderer = TextPaint(
      style: AppTheme.scoreStyle.copyWith(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  void addPressAnimation() {
    // ✨ Success pulse animation
    add(ScaleEffect.by(
      Vector2.all(0.2),
      EffectController(duration: 0.1),
      onComplete: () {
        add(ScaleEffect.to(
          Vector2.all(1.0),
          EffectController(duration: 0.1),
        ));
      },
    ));
    
    // ✨ Glow effect
    _border.add(
      ColorEffect(
        Colors.white,
        EffectController(duration: 0.2),
        onComplete: () {
          _border.add(
            ColorEffect(
              data.color,
              EffectController(duration: 0.2),
            ),
          );
        },
      ),
    );
  }

  @override
  bool onTapDown(TapDownEvent event) {
    if (!isEnabled()) {
      print('❌ Power-up disabled: ${data.name}');
      return false;
    }
    
    print('👆 Power-up tap down: ${data.name}');
    _isPressed = true;
    updateAppearance();
    
    // ✨ Immediate visual feedback
    add(ScaleEffect.to(
      Vector2.all(0.95),
      EffectController(duration: 0.1),
    ));
    
    return true;
  }

  @override
  bool onTapUp(TapUpEvent event) {
    if (!isEnabled()) {
      print('❌ Power-up disabled on tap up: ${data.name}');
      return false;
    }
    
    print('👆 Power-up tap up: ${data.name}');
    _isPressed = false;
    updateAppearance();
    
    // ✨ Release animation
    add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.1),
    ));
    
    onPressed();
    return true;
  }

  @override
  bool onTapCancel(TapCancelEvent event) {
    print('👆 Power-up tap cancel: ${data.name}');
    _isPressed = false;
    updateAppearance();
    
    // ✨ Cancel animation
    add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.1),
    ));
    
    return true;
  }
}