import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/events.dart';
import 'package:flutter/material.dart';
import '../box_hooks_game.dart';
import '../factory/shape_factory.dart';
import '../managers/scoring_manager.dart';
import '../managers/game_over_manager.dart';
import '../managers/undo_manager.dart';
import '../managers/power_up_manager.dart';
import '../managers/coin_manager.dart';
import '../managers/achievement_manager.dart';
import '../game_state.dart';
import '../../services/asset_manager.dart';
import '../../core/theme.dart';
import 'block_component.dart';
import 'block_slot_component.dart' as slot;
import 'power_up_panel_component.dart';

class GameScene extends PositionComponent with HasGameRef<BoxHooksGame>, TapCallbacks {
  static const int gridSize = 8;
  static const double spacing = 3;
  static const double _precisionTolerance = 0.1;

  // ✨ ENHANCED: Better spacing and layout
  late double cellSize;
  late double _cellStep;

  // ✨ Layout constants for responsive design
  static const double appBarHeight = 100.0;
  static const double adBannerHeight = 60.0; // Space for ad banner
  static const double powerUpPanelHeight = 70.0;
  static const double slotsHeight = 100.0;
  static const double margin = 15.0;

  late List<List<Vector2>> gridPositions;
  late List<List<bool>> occupiedGrid;
  late List<List<Component?>> visualGrid;
  late List<List<BlockComponent?>> placedBlocks;
  
  late double _gridStartX;
  late double _gridStartY;
  late double _gridWidth;
  late double _gridHeight;

  final ScoringManager scoring = ScoringManager();
  final UndoManager undoManager = UndoManager();
  final PowerUpManager powerUpManager = PowerUpManager();
  final CoinManager coinManager = CoinManager();
  final AchievementManager achievementManager = AchievementManager();
  
  bool _usedUndoThisGame = false;
  int _blocksPlacedThisGame = 0;
  int _coinsEarnedThisGame = 0;
  DateTime? _gameStartTime;

  late TextComponent scoreDisplay;
  late TextComponent levelDisplay;
  late TextComponent comboDisplay;
  late PowerUpPanelComponent powerUpPanel;
  
  bool _gameOver = false;
  bool _gameOverProcessed = false;

  final List<BlockComponent> activeBlocks = [];
  final List<slot.BlockSlotComponent> slots = [];
  
  List<BlockComponent> get activeBlocksList => activeBlocks;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    await coinManager.initialize();
    await achievementManager.initialize();
    
    _gameStartTime = DateTime.now();
    _coinsEarnedThisGame = 0;
    
    // ✨ إضافة خلفية جميلة للعبة
    _createGameBackground();
    
    _calculateResponsiveLayout();
    _initializeGrids();
    _createGridVisuals();
    _createUI();
    _createEnhancedSlots();
    spawnThreeBlocks();
  }

  // ✅ إنشاء خلفية مبهجة وجميلة
  void _createGameBackground() {
    final screenSize = gameRef.size;
    
    // ✅ خلفية متدرجة مبهجة وملونة
    final backgroundGradient = RectangleComponent(
      position: Vector2.zero(),
      size: screenSize,
      paint: Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFF667eea), // أزرق لطيف
            const Color(0xFF764ba2), // بنفسجي جميل
            const Color(0xFF8e44ad), // بنفسجي داكن أنيق
            const Color(0xFF2c3e50), // رمادي أزرق للأسفل
          ],
          stops: const [0.0, 0.3, 0.7, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, screenSize.x, screenSize.y)),
    );
    add(backgroundGradient);
    
    // ✅ إضافة نجوم وأشكال جميلة متحركة
    for (int i = 0; i < 30; i++) {
      final random1 = (i * 1337) % 1000 / 1000.0;
      final random2 = ((i + 1) * 2341) % 1000 / 1000.0;
      final size = 3.0 + (i % 4);
      
      // نجوم ملونة
      final coloredStar = RectangleComponent(
        position: Vector2(
          screenSize.x * random1,
          screenSize.y * random2,
        ),
        size: Vector2.all(size),
        paint: Paint()
          ..color = AppTheme.blockColors[i % AppTheme.blockColors.length].withAlpha(102),
      );
      add(coloredStar);
      
      // دوائر صغيرة متلألئة
      if (i % 3 == 0) {
        final circle = CircleComponent(
          radius: 2 + (i % 3),
          position: Vector2(
            screenSize.x * ((i * 4567) % 1000 / 1000.0),
            screenSize.y * ((i * 7891) % 1000 / 1000.0),
          ),
          paint: Paint()
            ..color = Colors.white.withAlpha(77),
        );
        add(circle);
      }
    }
  }

  // ✨ ENHANCED: Responsive layout calculation with ad banner space
  void _calculateResponsiveLayout() {
    final screenSize = gameRef.size;
    
    // ✨ Calculate available space (screen - UI elements - ad banner)
    final totalUIHeight = appBarHeight + powerUpPanelHeight + slotsHeight + adBannerHeight + (margin * 4);
    final availableHeight = screenSize.y - totalUIHeight;
    
    // ✨ Grid takes most of available height
    _gridHeight = availableHeight * 0.85;
    _gridWidth = screenSize.x - (margin * 2);
    
    // ✨ Ensure grid is square and fits properly
    final maxGridSize = _gridWidth.clamp(0.0, _gridHeight);
    _gridWidth = maxGridSize;
    _gridHeight = maxGridSize;
    
    // ✨ Calculate cell size to fit perfectly
    cellSize = ((_gridWidth - (spacing * (gridSize - 1))) / gridSize).floorToDouble();
    _cellStep = cellSize + spacing;
    
    // ✨ Center grid horizontally
    _gridStartX = (screenSize.x - (cellSize * gridSize + spacing * (gridSize - 1))) / 2;
    _gridStartY = appBarHeight + margin;
    
    print('📐 Enhanced grid: ${cellSize}x$cellSize cells, total: ${_gridWidth}x$_gridHeight');
    print('📱 Ad banner space reserved: ${adBannerHeight}px at bottom');
  }

  void _initializeGrids() {
    gridPositions = List.generate(gridSize, (_) => List.filled(gridSize, Vector2.zero()));
    occupiedGrid = List.generate(gridSize, (_) => List.filled(gridSize, false));
    placedBlocks = List.generate(gridSize, (_) => List.filled(gridSize, null));
    visualGrid = List.generate(gridSize, (_) => List.filled(gridSize, null));

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        gridPositions[row][col] = Vector2(
          (_gridStartX + col * _cellStep).roundToDouble(),
          (_gridStartY + row * _cellStep).roundToDouble(),
        );
      }
    }
  }

  void _createGridVisuals() {
    // ✨ شبكة محسّنة مع التصميم الجديد
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final isEdge = row == 0 || row == gridSize - 1 || col == 0 || col == gridSize - 1;
        
        final cell = RectangleComponent(
          position: gridPositions[row][col],
          size: Vector2(cellSize, cellSize),
          paint: Paint()
            ..color = isEdge 
                ? Colors.white.withOpacity(0.08)
                : Colors.white.withOpacity(0.04)
            ..style = PaintingStyle.fill,
        );
        
        final border = RectangleComponent(
          position: gridPositions[row][col],
          size: Vector2(cellSize, cellSize),
          paint: Paint()
            ..color = AppTheme.primaryBlue.withOpacity(0.15)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        
        add(cell);
        add(border);
      }
    }
    
    // ✅ إطار الشبكة محسّن
    final gridFrame = RectangleComponent(
      position: Vector2(_gridStartX - 3, _gridStartY - 3),
      size: Vector2(_gridWidth + 6, _gridHeight + 6),
      paint: Paint()
        ..color = Colors.transparent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..shader = LinearGradient(
          colors: [
            AppTheme.primaryBlue.withOpacity(0.8),
            AppTheme.primaryPurple.withOpacity(0.6),
            AppTheme.primaryPink.withOpacity(0.4),
          ],
        ).createShader(Rect.fromLTWH(_gridStartX - 3, _gridStartY - 3, _gridWidth + 6, _gridHeight + 6)),
    );
    add(gridFrame);
  }

  void _createUI() {
    final screenSize = gameRef.size;
    
    // ✨ Enhanced score display with background
    final scoreBackground = RectangleComponent(
      position: Vector2(margin, 45),
      size: Vector2(140, 35),
      paint: Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.fill,
    );
    add(scoreBackground);
    
    scoreDisplay = TextComponent(
      text: 'Score: 0',
      position: Vector2(margin + 10, 50),
      textRenderer: TextPaint(style: AppTheme.scoreStyle),
    );
    add(scoreDisplay);
    
    // ✨ Enhanced level display
    final levelBackground = RectangleComponent(
      position: Vector2(screenSize.x - 155, 45),
      size: Vector2(140, 35),
      paint: Paint()
        ..color = Colors.black.withOpacity(0.3)
        ..style = PaintingStyle.fill,
    );
    add(levelBackground);
    
    levelDisplay = TextComponent(
      text: 'Level: 1',
      position: Vector2(screenSize.x - 145, 50),
      textRenderer: TextPaint(style: AppTheme.scoreStyle),
    );
    add(levelDisplay);
    
    // ✨ Enhanced combo display with animations
    comboDisplay = TextComponent(
      text: '',
      position: Vector2(screenSize.x / 2, 70),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: AppTheme.scoreStyle.copyWith(
          color: AppTheme.primaryYellow,
          fontSize: 16,
        ),
      ),
    );
    add(comboDisplay);

    // ✨ Power-up panel positioned above slots
    powerUpPanel = PowerUpPanelComponent();
    add(powerUpPanel);
  }

  void _updateUI() {
    final data = scoring.getScoreData();
    scoreDisplay.text = 'Score: ${data['formattedScore']}';
    levelDisplay.text = 'Level: ${data['level']}';
    
    // ✨ Enhanced combo display with effects
    if (data['combo'] > 0) {
      comboDisplay.text = '🔥 Combo x${data['combo']}';
      if (data['streak'] > 0) {
        comboDisplay.text += ' ⚡ Streak x${data['streak']}';
      }
      comboDisplay.textRenderer = TextPaint(
        style: AppTheme.scoreStyle.copyWith(
          color: AppTheme.primaryYellow,
          fontSize: 18,
          shadows: [
            Shadow(
              color: AppTheme.primaryOrange.withOpacity(0.5),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      );
    } else {
      comboDisplay.text = '';
    }

    powerUpPanel.updateDisplay();
  }

  Vector2 worldToGrid(Vector2 worldPos) {
    final relativeX = worldPos.x - _gridStartX;
    final relativeY = worldPos.y - _gridStartY;
    final col = (relativeX / _cellStep + 0.5).floor();
    final row = (relativeY / _cellStep + 0.5).floor();
    return Vector2(col.toDouble(), row.toDouble());
  }

  bool isValidGridPos(int row, int col) {
    return row >= 0 && col >= 0 && row < gridSize && col < gridSize;
  }

  Vector2 getSnapPosition(Vector2 worldPos) {
    final gridCoord = worldToGrid(worldPos);
    final row = gridCoord.y.toInt().clamp(0, gridSize - 1);
    final col = gridCoord.x.toInt().clamp(0, gridSize - 1);
    return gridPositions[row][col];
  }

  void _createEnhancedSlots() {
    // ✨ ENHANCED: Larger, more colorful slots positioned above ad banner
    const slotSize = 95.0; // Increased from 67.5
    const slotSpacing = 35.0; // Increased spacing
    
    final screenWidth = gameRef.size.x;
    final screenHeight = gameRef.size.y;
    
    // ✅ رفع القطع أكثر لإعطاء مساحة أوضح للـ ad banner
    final slotY = screenHeight - adBannerHeight - slotsHeight - 35; // ✅ 35px بدلاً من 25px
    
    final totalWidth = 3 * slotSize + 2 * slotSpacing;
    final startX = (screenWidth - totalWidth) / 2;

    for (int i = 0; i < 3; i++) {
      final x = startX + i * (slotSize + slotSpacing);
      final slotComponent = slot.BlockSlotComponent(index: i)
        ..position = Vector2(x, slotY)
        ..size = Vector2(slotSize, slotSize);
      slots.add(slotComponent);
      add(slotComponent);
    }
    
    print('🎯 Enhanced slots positioned at y: $slotY (${adBannerHeight}px reserved for ad)');
  }

  void spawnThreeBlocks() {
    activeBlocks.clear();

    for (int i = 0; i < 3; i++) {
      final shape = ShapeFactory.generateRandomShape().shape;
      final block = BlockComponent(shape: shape);
      final slotComponent = slots[i];

      // ✨ Better centering in larger slots
      block.position = slotComponent.position.clone() +
          Vector2(
            (slotComponent.size.x - block.size.x) / 2,
            (slotComponent.size.y - block.size.y) / 2,
          );

      activeBlocks.add(block);
      add(block);
    }
    
    Future.microtask(() => _checkGameOver());
  }

  bool canPlaceBlock(BlockComponent block, Vector2 snapPosition) {
    final gridCoord = worldToGrid(snapPosition);
    final baseRow = gridCoord.y.toInt();
    final baseCol = gridCoord.x.toInt();

    for (int shapeRow = 0; shapeRow < block.shape.length; shapeRow++) {
      for (int shapeCol = 0; shapeCol < block.shape[shapeRow].length; shapeCol++) {
        if (block.shape[shapeRow][shapeCol] == 0) continue;

        final gridRow = baseRow + shapeRow;
        final gridCol = baseCol + shapeCol;

        if (!isValidGridPos(gridRow, gridCol)) return false;
        if (occupiedGrid[gridRow][gridCol]) return false;
      }
    }
    return true;
  }

  void markBlockOccupied(BlockComponent block, Vector2 snapPosition) {
    if (_gameOver) return;
    
    _saveCurrentState();
    
    final gridCoord = worldToGrid(snapPosition);
    final baseRow = gridCoord.y.toInt();
    final baseCol = gridCoord.x.toInt();
    
    int cellsPlaced = 0;

    for (int shapeRow = 0; shapeRow < block.shape.length; shapeRow++) {
      for (int shapeCol = 0; shapeCol < block.shape[shapeRow].length; shapeCol++) {
        if (block.shape[shapeRow][shapeCol] == 0) continue;

        final gridRow = baseRow + shapeRow;
        final gridCol = baseCol + shapeCol;

        if (isValidGridPos(gridRow, gridCol)) {
          occupiedGrid[gridRow][gridCol] = true;
          placedBlocks[gridRow][gridCol] = block;
          
          // ✅ إنشاء خلية بسيطة بدون أي إشعاع أو تأثيرات زائدة
          final visualCell = RectangleComponent(
            position: gridPositions[gridRow][gridCol],
            size: Vector2(cellSize, cellSize),
            paint: Paint()
              ..color = block.blockColor, // لون صافي بدون شفافية
          );
          
          // ✅ حدود بسيطة ونظيفة فقط
          final cellBorder = RectangleComponent(
            position: gridPositions[gridRow][gridCol],
            size: Vector2(cellSize, cellSize),
            paint: Paint()
              ..color = Colors.white.withAlpha(51) // حدود خفيفة جداً
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
          
          add(visualCell);
          add(cellBorder);
          visualGrid[gridRow][gridCol] = visualCell;
          
          cellsPlaced++;
        }
      }
    }

    // ✨ Award coins and achievements
    _blocksPlacedThisGame++;
    final blockCoins = cellsPlaced;
    coinManager.awardCoins('block_placed', customAmount: blockCoins);
    _coinsEarnedThisGame += blockCoins;
    achievementManager.onBlockPlaced();

    scoring.awardBlockPlacement(cellsPlaced);
    _updateUI();

    checkForCompletedLines();
    Future.microtask(() => _checkGameOver());
  }

  // ✅ حذف هذه الدالة لأنها لا تُستخدم بعد الآن
  // كان بها gradients - الآن نستخدم ألوان بسيطة مباشرة

  void checkForCompletedLines() {
    List<int> completedRows = [];
    List<int> completedCols = [];

    for (int row = 0; row < gridSize; row++) {
      bool isRowComplete = true;
      for (int col = 0; col < gridSize; col++) {
        if (!occupiedGrid[row][col]) {
          isRowComplete = false;
          break;
        }
      }
      if (isRowComplete) completedRows.add(row);
    }

    for (int col = 0; col < gridSize; col++) {
      bool isColComplete = true;
      for (int row = 0; row < gridSize; row++) {
        if (!occupiedGrid[row][col]) {
          isColComplete = false;
          break;
        }
      }
      if (isColComplete) completedCols.add(col);
    }

    if (completedRows.isNotEmpty || completedCols.isNotEmpty) {
      clearLines(completedRows, completedCols);
    } else {
      scoring.resetCombo();
      _updateUI();
    }
  }

  void clearLines(List<int> rows, List<int> cols) {
    if (rows.isEmpty && cols.isEmpty) {
      scoring.resetCombo();
      _updateUI();
      return;
    }

    // ✨ Enhanced coin rewards
    final totalLines = rows.length + cols.length;
    final lineCoins = totalLines * 15; // Increased from 10
    coinManager.awardCoins('line_cleared', customAmount: lineCoins);
    _coinsEarnedThisGame += lineCoins;
    
    if (scoring.comboCount > 1) {
      final comboCoins = scoring.comboCount * 15; // Increased from 10
      coinManager.awardCoins('combo_bonus', customAmount: comboCoins);
      _coinsEarnedThisGame += comboCoins;
    }
    
    achievementManager.onLineCleared(totalLines);
    achievementManager.onComboAchieved(scoring.comboCount);
    achievementManager.onScoreAchieved(scoring.currentScore);
    
    final isPerfectClear = _checkPerfectClear();
    if (isPerfectClear) {
      final perfectCoins = 150; // Increased from 100
      coinManager.awardCoins('perfect_clear', customAmount: perfectCoins);
      _coinsEarnedThisGame += perfectCoins;
      achievementManager.onPerfectClear();
    }

    _performLineClear(rows, cols);
  }

  void _performLineClear(List<int> rows, List<int> cols) {
    Set<Vector2> cellsToRemove = {};
    Map<BlockComponent, Set<Vector2>> affectedBlocks = {};

    for (int row in rows) {
      for (int col = 0; col < gridSize; col++) {
        cellsToRemove.add(Vector2(col.toDouble(), row.toDouble()));
      }
    }

    for (int col in cols) {
      for (int row = 0; row < gridSize; row++) {
        cellsToRemove.add(Vector2(col.toDouble(), row.toDouble()));
      }
    }

    // ✨ Remove visual cells with animation
    for (final cell in cellsToRemove) {
      final row = cell.y.toInt();
      final col = cell.x.toInt();
      
      // Remove visual component
      final visualComp = visualGrid[row][col];
      if (visualComp != null) {
        visualComp.removeFromParent();
        visualGrid[row][col] = null;
      }
      
      if (placedBlocks[row][col] != null) {
        final block = placedBlocks[row][col]!;
        
        if (!affectedBlocks.containsKey(block)) {
          affectedBlocks[block] = {};
        }
        affectedBlocks[block]!.add(cell);
        
        occupiedGrid[row][col] = false;
        placedBlocks[row][col] = null;
      }
    }

    for (final entry in affectedBlocks.entries) {
      final block = entry.key;
      final clearedCells = entry.value;
      
      final remainingCells = _findRemainingCells(block, clearedCells);
      
      if (remainingCells.isNotEmpty) {
        _createBlockFromCells(remainingCells);
      }
      
      remove(block);
    }

    final totalCellsCleared = cellsToRemove.length;
    final isPerfectClear = _checkPerfectClear();
    
    scoring.awardLineClear(
      linesCleared: rows.length,
      columnsCleared: cols.length,
      totalCellsCleared: totalCellsCleared,
      isPerfectClear: isPerfectClear,
    );
    
    _updateUI();
  }

  bool _checkPerfectClear() {
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (occupiedGrid[row][col]) return false;
      }
    }
    return true;
  }

  Set<Vector2> _findRemainingCells(BlockComponent block, Set<Vector2> clearedCells) {
    Set<Vector2> remainingCells = {};
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (placedBlocks[row][col] == block) {
          final cellPos = Vector2(col.toDouble(), row.toDouble());
          if (!clearedCells.contains(cellPos)) {
            remainingCells.add(cellPos);
          }
        }
      }
    }
    
    return remainingCells;
  }

  void _createBlockFromCells(Set<Vector2> cells) {
    for (final cell in cells) {
      final row = cell.y.toInt();
      final col = cell.x.toInt();
      
      final newBlock = BlockComponent(shape: [[1]]);
      newBlock.position = gridPositions[row][col];
      newBlock.isLocked = true;
      
      add(newBlock);
      
      occupiedGrid[row][col] = true;
      placedBlocks[row][col] = newBlock;
    }
  }

  void _checkGameOver() {
    if (_gameOver || _gameOverProcessed) return;
    
    print('🔍 Checking game over state...');
    
    if (activeBlocks.isEmpty) {
      print('✅ No active blocks - game continues');
      return;
    }
    
    bool canPlaceAnyBlock = false;
    
    for (int blockIndex = 0; blockIndex < activeBlocks.length; blockIndex++) {
      final block = activeBlocks[blockIndex];
      
      for (int testRow = 0; testRow < gridSize; testRow++) {
        for (int testCol = 0; testCol < gridSize; testCol++) {
          final testPosition = gridPositions[testRow][testCol];
          
          if (canPlaceBlock(block, testPosition)) {
            canPlaceAnyBlock = true;
            break;
          }
        }
        if (canPlaceAnyBlock) break;
      }
      if (canPlaceAnyBlock) break;
    }
    
    if (!canPlaceAnyBlock) {
      print('💀 GAME OVER - No valid moves remaining');
      _gameOver = true;
      _handleGameOver();
    }
  }
  
  void _handleGameOver() {
    if (_gameOverProcessed) return;
    _gameOverProcessed = true;
    
    print('🎮 GAME OVER!');
    
    final gameDuration = _gameStartTime != null 
        ? DateTime.now().difference(_gameStartTime!).inSeconds 
        : 0;
    
    final completionCoins = 25;
    coinManager.awardCoins('game_complete', customAmount: completionCoins);
    _coinsEarnedThisGame += completionCoins;
    
    achievementManager.onGameCompleted(!_usedUndoThisGame);
    achievementManager.onLevelReached(scoring.level);
    achievementManager.onGameDuration(gameDuration);
    achievementManager.onScoreAchieved(scoring.currentScore);
    
    for (final block in activeBlocks) {
      block.isLocked = true;
    }
    
    _showGameOverScreen();
  }
  
  void _showGameOverScreen() {
    print('💀 Showing game over screen...');
    
    final unlockedAchievements = achievementManager.getRecentlyUnlocked();
    
    for (final achievementId in unlockedAchievements) {
      achievementManager.grantRewards(achievementId, coinManager, powerUpManager);
    }
    
    gameRef.overlays.removeAll(['MainMenu', 'AnimatedSplash']);
    gameRef.overlays.add('GameOver');
    gameRef.currentState = GameState.gameOver;
    
    print('✅ Game over overlay visible');
    print('💰 Coins earned this game: $_coinsEarnedThisGame');
  }
  
  void restartGame() {
    print('🔄 Restarting game...');
    
    _gameOver = false;
    _gameOverProcessed = false;
    _usedUndoThisGame = false;
    _blocksPlacedThisGame = 0;
    _coinsEarnedThisGame = 0;
    _gameStartTime = DateTime.now();
    
    undoManager.resetForNewGame();
    
    final componentsToRemove = <Component>[];
    
    for (final child in children) {
      if (child is BlockComponent) {
        componentsToRemove.add(child);
      }
    }
    
    for (final component in componentsToRemove) {
      remove(component);
    }
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        occupiedGrid[row][col] = false;
        placedBlocks[row][col] = null;
        visualGrid[row][col] = null;
      }
    }
    
    activeBlocks.clear();
    scoring.reset();
    _updateUI();
    spawnThreeBlocks();
  }
  
  void _saveCurrentState() {
    final List<List<int>> blockIds = List.generate(
      gridSize,
      (row) => List.generate(gridSize, (col) {
        final block = placedBlocks[row][col];
        return block?.hashCode ?? -1;
      }),
    );
    
    undoManager.saveState(
      occupiedGrid: occupiedGrid,
      blockIds: blockIds,
      activeBlocks: activeBlocks,
      score: scoring.currentScore,
      level: scoring.level,
      linesCleared: scoring.linesCleared,
      comboCount: scoring.comboCount,
      streakCount: scoring.streakCount,
    );
  }
  
  bool performUndo() {
    final previousState = undoManager.performUndo();
    if (previousState == null) return false;
    
    _usedUndoThisGame = true;
    
    _gameOver = false;
    _gameOverProcessed = false;
    
    final componentsToRemove = <Component>[];
    for (final child in children) {
      if (child is BlockComponent) {
        componentsToRemove.add(child);
      }
    }
    
    for (final component in componentsToRemove) {
      remove(component);
    }
    
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        occupiedGrid[row][col] = previousState.occupiedGrid[row][col];
        placedBlocks[row][col] = null;
        visualGrid[row][col] = null;
      }
    }
    
    activeBlocks.clear();
    
    for (final entry in previousState.activeBlockShapes.entries) {
      final blockId = entry.key;
      final shape = entry.value;
      final position = previousState.activeBlockPositions[blockId];
      
      if (position != null) {
        final block = BlockComponent(shape: shape);
        block.updateOriginalPosition(position);
        block.isLocked = false;
        
        activeBlocks.add(block);
        add(block);
      }
    }
    
    scoring.restoreState(
      previousState.score,
      previousState.level,
      previousState.linesCleared,
      previousState.comboCount,
      previousState.streakCount,
    );
    
    _recreatePlacedBlockVisuals();
    _updateUI();
    
    return true;
  }
  
  void _recreatePlacedBlockVisuals() {
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        if (occupiedGrid[row][col]) {
          // ✅ إنشاء خلية بسيطة بدون إشعاع للـ undo أيضاً
          final visualBlock = RectangleComponent(
            position: gridPositions[row][col],
            size: Vector2(cellSize, cellSize),
            paint: Paint()
              ..color = AppTheme.blockColors[((row + col) % AppTheme.blockColors.length)],
          );
          
          // حدود خفيفة
          final blockBorder = RectangleComponent(
            position: gridPositions[row][col],
            size: Vector2(cellSize, cellSize),
            paint: Paint()
              ..color = Colors.white.withAlpha(51)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
          
          add(visualBlock);
          add(blockBorder);
          visualGrid[row][col] = visualBlock;
        }
      }
    }
  }
  
  bool get isGameOver => _gameOver;
  double get gridFillPercentage => GameOverManager.getGridFillPercentage(this);
  
  @override
  bool onTapUp(TapUpEvent event) {
    return false;
  }

  void activatePowerUp(PowerUpType type) {
    powerUpManager.activatePowerUp(type, this);
  }

  void cancelPowerUp() {
    powerUpManager.cancelActivePowerUp();
  }

  bool hasPowerUp(PowerUpType type) {
    return powerUpManager.hasPowerUp(type);
  }

  int getCurrentCoins() {
    return coinManager.currentCoins;
  }

  bool purchasePowerUp(PowerUpType type) {
    return coinManager.purchasePowerUp(type, powerUpManager);
  }

  int getCoinsEarnedThisGame() {
    return _coinsEarnedThisGame;
  }

  List<Achievement> getUnlockedAchievements() {
    return achievementManager.getUnlockedAchievements();
  }

  double getAchievementProgress() {
    return achievementManager.getCompletionPercentage();
  }

  List<String> getRecentlyUnlockedAchievements() {
    return achievementManager.getRecentlyUnlocked();
  }

  Map<PowerUpType, int> getPowerUpInventory() {
    return powerUpManager.inventory;
  }

  void hidePowerUpMenu() {
    gameRef.overlays.remove('PowerUpMenu');
  }
}