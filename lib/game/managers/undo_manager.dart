import 'package:flame/components.dart';
import '../components/block_component.dart';

// ✅ FIXED: Better state snapshot for 8x8 grid
class UndoGameState {
  final List<List<bool>> occupiedGrid;
  final List<List<int>> blockIds;
  final Map<int, List<List<int>>> activeBlockShapes;
  final Map<int, Vector2> activeBlockPositions;
  final int score;
  final int level;
  final int linesCleared;
  final int comboCount;
  final int streakCount;
  final DateTime timestamp;

  UndoGameState({
    required this.occupiedGrid,
    required this.blockIds,
    required this.activeBlockShapes,
    required this.activeBlockPositions,
    required this.score,
    required this.level,
    required this.linesCleared,
    required this.comboCount,
    required this.streakCount,
    required this.timestamp,
  });

  // ✅ Proper deep copy with timestamp preservation
  UndoGameState copy() {
    return UndoGameState(
      occupiedGrid: occupiedGrid.map((row) => List<bool>.from(row)).toList(),
      blockIds: blockIds.map((row) => List<int>.from(row)).toList(),
      activeBlockShapes: Map<int, List<List<int>>>.from(
        activeBlockShapes.map((key, value) => MapEntry(
          key, 
          value.map((row) => List<int>.from(row)).toList()
        ))
      ),
      activeBlockPositions: Map<int, Vector2>.from(
        activeBlockPositions.map((key, value) => MapEntry(key, value.clone()))
      ),
      score: score,
      level: level,
      linesCleared: linesCleared,
      comboCount: comboCount,
      streakCount: streakCount,
      timestamp: timestamp,
    );
  }
}

class UndoManager {
  static const int maxUndoStates = 5;
  static const int gridSize = 8; // ✅ UPDATED: 8x8 grid instead of extended grid
  
  final List<UndoGameState> _undoHistory = [];
  int _undoCount = 0;
  int _maxUndos = 3;
  int _nextBlockId = 1000;
  
  int get undoCount => _undoCount;
  int get remainingUndos => _maxUndos - _undoCount;
  bool get canUndo => _undoHistory.isNotEmpty && remainingUndos > 0;
  bool get hasUndoHistory => _undoHistory.isNotEmpty;
  
  // ✅ Better unique ID generation using timestamp + counter
  int get nextBlockId {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uniqueId = timestamp + _nextBlockId;
    _nextBlockId++;
    return uniqueId;
  }

  // ✅ UPDATED: State saving for 8x8 grid
  void saveState({
    required List<List<bool>> occupiedGrid,
    required List<List<int>> blockIds,
    required List<BlockComponent> activeBlocks,
    required int score,
    required int level,
    required int linesCleared,
    required int comboCount,
    required int streakCount,
  }) {
    // ✅ Validate grid size
    if (occupiedGrid.length != gridSize || occupiedGrid[0].length != gridSize) {
      print('❌ Invalid grid size for undo: ${occupiedGrid.length}x${occupiedGrid[0].length}, expected ${gridSize}x$gridSize');
      return;
    }

    // ✅ Create stable block IDs based on position and shape
    final Map<int, List<List<int>>> activeBlockShapes = {};
    final Map<int, Vector2> activeBlockPositions = {};
    
    for (int i = 0; i < activeBlocks.length; i++) {
      final block = activeBlocks[i];
      final blockId = _generateStableBlockId(block, i);
      activeBlockShapes[blockId] = block.shape.map((row) => List<int>.from(row)).toList();
      activeBlockPositions[blockId] = block.originalPosition.clone();
    }

    final state = UndoGameState(
      occupiedGrid: occupiedGrid.map((row) => List<bool>.from(row)).toList(),
      blockIds: blockIds.map((row) => List<int>.from(row)).toList(),
      activeBlockShapes: activeBlockShapes,
      activeBlockPositions: activeBlockPositions,
      score: score,
      level: level,
      linesCleared: linesCleared,
      comboCount: comboCount,
      streakCount: streakCount,
      timestamp: DateTime.now(),
    );
    
    _undoHistory.add(state.copy());
    
    // Keep only the last N states to prevent memory issues
    if (_undoHistory.length > maxUndoStates) {
      _undoHistory.removeAt(0);
    }
    
    print('💾 Game state saved for 8x8 grid (${_undoHistory.length} states in history)');
    print('📊 State timestamp: ${state.timestamp.millisecondsSinceEpoch}');
  }

  // ✅ Generate stable block IDs based on content and position
  int _generateStableBlockId(BlockComponent block, int index) {
    // Create a hash based on shape, position, and index
    int hash = index * 10000;
    
    // Add shape hash
    for (int row = 0; row < block.shape.length; row++) {
      for (int col = 0; col < block.shape[row].length; col++) {
        if (block.shape[row][col] == 1) {
          hash += (row * 100 + col * 10 + 1);
        }
      }
    }
    
    // Add position hash (rounded to avoid floating point issues)
    hash += (block.originalPosition.x.round() + block.originalPosition.y.round() * 1000);
    
    return hash.abs(); // Ensure positive ID
  }

  UndoGameState? performUndo() {
    if (!canUndo) {
      print('❌ Cannot undo: ${remainingUndos == 0 ? "No undos remaining" : "No history"}');
      return null;
    }

    final previousState = _undoHistory.removeLast();
    _undoCount++;
    
    // ✅ Validate restored state grid size
    if (previousState.occupiedGrid.length != gridSize || 
        previousState.occupiedGrid[0].length != gridSize) {
      print('❌ Invalid restored grid size: ${previousState.occupiedGrid.length}x${previousState.occupiedGrid[0].length}');
      return null;
    }
    
    print('↩️ Undo performed for 8x8 grid! (${remainingUndos} undos remaining)');
    print('📊 Restored state from: ${previousState.timestamp.millisecondsSinceEpoch}');
    return previousState;
  }

  void addUndos(int count) {
    _maxUndos += count;
    print('🎁 Added $count undos! Total available: $remainingUndos');
  }

  void resetForNewGame() {
    _undoHistory.clear();
    _undoCount = 0;
    _maxUndos = 3;
    _nextBlockId = 1000;
    print('🔄 Undo manager reset for new 8x8 game');
  }

  void enableUnlimitedUndos() {
    _maxUndos = 999999;
    print('👑 Unlimited undos enabled!');
  }

  Map<String, dynamic> getUndoStatus() {
    return {
      'canUndo': canUndo,
      'remainingUndos': remainingUndos,
      'totalUsed': _undoCount,
      'hasHistory': hasUndoHistory,
      'maxUndos': _maxUndos == 999999 ? 'Unlimited' : _maxUndos.toString(),
      'historySize': _undoHistory.length,
      'gridSize': '${gridSize}x$gridSize',
    };
  }

  void printStatus() {
    print('🔄 UNDO STATUS (8x8 Grid):');
    print('   History: ${_undoHistory.length} states');
    print('   Used: $_undoCount/$_maxUndos');
    print('   Can Undo: $canUndo');
    print('   Remaining: $remainingUndos');
    print('   Grid Size: ${gridSize}x$gridSize');
    print('   Next Block ID: $_nextBlockId');
    
    if (_undoHistory.isNotEmpty) {
      print('   Last saved: ${_undoHistory.last.timestamp.millisecondsSinceEpoch}');
    }
  }
}