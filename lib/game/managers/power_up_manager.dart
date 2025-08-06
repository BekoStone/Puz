import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../components/game_scene.dart';
import '../../services/asset_manager.dart';

enum PowerUpType {
  shuffle,   // Replace current blocks
  undo,      // Undo last move
}

class PowerUpData {
  final PowerUpType type;
  final String name;
  final String description;
  final int cost;
  final String icon;
  final Color color;

  const PowerUpData({
    required this.type,
    required this.name,
    required this.description,
    required this.cost,
    required this.icon,
    required this.color,
  });
}

class PowerUpManager {
  // ✅ Power-up definitions - only shuffle and undo
  static const Map<PowerUpType, PowerUpData> powerUps = {
    PowerUpType.shuffle: PowerUpData(
      type: PowerUpType.shuffle,
      name: 'Shuffle',
      description: 'Replace current blocks with new ones',
      cost: 75,
      icon: '🔄',
      color: Colors.blue,
    ),
    PowerUpType.undo: PowerUpData(
      type: PowerUpType.undo,
      name: 'Undo',
      description: 'Undo your last move',
      cost: 50,
      icon: '↩️',
      color: Colors.orange,
    ),
  };

  // ✅ Player inventory - only shuffle and undo
  final Map<PowerUpType, int> _inventory = {
    PowerUpType.shuffle: 2,   // Start with 2 shuffles
    PowerUpType.undo: 3,      // Start with 3 undos
  };

  // ✅ Active power-up state (removed - not needed for immediate effects)
  // PowerUpType? _activePowerUp;
  // bool _waitingForTarget = false;

  // Getters
  Map<PowerUpType, int> get inventory => Map.unmodifiable(_inventory);
  bool get isWaitingForTarget => false; // Always false for immediate effects

  // ✅ Check if player has power-up
  bool hasPowerUp(PowerUpType type) {
    return (_inventory[type] ?? 0) > 0;
  }

  // ✅ Get power-up count
  int getPowerUpCount(PowerUpType type) {
    return _inventory[type] ?? 0;
  }

  // ✅ Add power-ups (from purchases/rewards)
  void addPowerUp(PowerUpType type, int count) {
    _inventory[type] = (_inventory[type] ?? 0) + count;
    print('🎁 Added $count ${powerUps[type]!.name} power-ups');
  }

  // ✅ FIXED: Activate power-up with direct execution
  bool activatePowerUp(PowerUpType type, [GameScene? scene]) {
    if (!hasPowerUp(type)) {
      print('❌ No ${powerUps[type]!.name} power-ups available');
      return false;
    }

    print('🔥 Activating ${powerUps[type]!.name}...');

    // Execute the power-up immediately
    bool success = false;
    switch (type) {
      case PowerUpType.shuffle:
        success = _executeShuffle(scene);
        break;
      case PowerUpType.undo:
        success = _executeUndo(scene);
        break;
    }

    if (success) {
      // Consume the power-up
      _inventory[type] = (_inventory[type]! - 1).clamp(0, 999);
      print('✅ Used ${powerUps[type]!.name} (${_inventory[type]} remaining)');
      AssetManager.playSfx('sfx_click');
    } else {
      print('❌ Failed to use ${powerUps[type]!.name}');
      AssetManager.playSfx('sfx_error');
    }

    return success;
  }

  // ✅ SHUFFLE: Replace current blocks
  bool _executeShuffle(GameScene? scene) {
    if (scene == null) {
      print('❌ No game scene for shuffle');
      return false;
    }

    try {
      // Remove current active blocks
      for (final block in scene.activeBlocks.toList()) {
        scene.remove(block);
      }
      scene.activeBlocks.clear();

      // Spawn new blocks
      scene.spawnThreeBlocks();

      print('🔄 Shuffled blocks successfully');
      return true;
    } catch (e) {
      print('❌ Shuffle failed: $e');
      return false;
    }
  }

  // ✅ UNDO: Undo last move
  bool _executeUndo(GameScene? scene) {
    if (scene == null) {
      print('❌ No game scene for undo');
      return false;
    }

    try {
      final success = scene.performUndo();
      if (success) {
        print('↩️ Undo performed successfully');
      } else {
        print('❌ Cannot undo - no history or no moves to undo');
      }
      return success;
    } catch (e) {
      print('❌ Undo failed: $e');
      return false;
    }
  }

  // ✅ COMPATIBILITY: Keep old methods for backward compatibility
  void cancelActivePowerUp() {
    // Not needed for immediate effects, but keep for compatibility
    print('❌ Power-up cancelled (immediate effects don\'t need cancellation)');
  }

  bool usePowerUpAt(GameScene scene, Vector2 targetPosition) {
    // Not needed for immediate effects, but keep for compatibility
    print('⚠️ usePowerUpAt called but not needed for immediate effects');
    return false;
  }

  // ✅ Debug print inventory
  void printInventory() {
    print('🎒 POWER-UP INVENTORY:');
    for (final entry in _inventory.entries) {
      final data = powerUps[entry.key]!;
      print('   ${data.icon} ${data.name}: ${entry.value}');
    }
  }
}