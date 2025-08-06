import 'package:flutter/material.dart';
import '../../game/box_hooks_game.dart';
import '../../core/theme.dart';

class GameUIOverlay extends StatefulWidget {
  final BoxHooksGame game;

  const GameUIOverlay({
    super.key,
    required this.game,
  });

  @override
  State<GameUIOverlay> createState() => _GameUIOverlayState();
}

class _GameUIOverlayState extends State<GameUIOverlay>
    with TickerProviderStateMixin {
  int currentCoins = 0;
  int currentScore = 0;
  int currentLevel = 1;
  
  late AnimationController _coinController;
  late AnimationController _scoreController;
  late Animation<double> _coinAnimation;
  late Animation<double> _scoreAnimation;

  @override
  void initState() {
    super.initState();
    
    _coinController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _coinAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _coinController,
      curve: Curves.elasticOut,
    ));
    
    _scoreAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _scoreController,
      curve: Curves.elasticOut,
    ));
    
    // ✅ بدء التحديث فوراً
    _updateValues();
    _startPeriodicUpdate();
  }

  @override
  void dispose() {
    _coinController.dispose();
    _scoreController.dispose();
    super.dispose();
  }

  void _startPeriodicUpdate() {
    Stream.periodic(const Duration(milliseconds: 500)).listen((_) {
      if (mounted) {
        _updateValues();
      }
    });
  }

  void _updateValues() {
    final newCoins = widget.game.getCurrentCoins();
    final newScore = widget.game.getFinalScore();
    final newLevel = widget.game.getFinalLevel();
    
    // ✨ Animate coin changes
    if (newCoins != currentCoins && newCoins > currentCoins) {
      _coinController.forward().then((_) {
        _coinController.reverse();
      });
    }
    
    // ✨ Animate score changes
    if (newScore != currentScore && newScore > currentScore) {
      _scoreController.forward().then((_) {
        _scoreController.reverse();
      });
    }
    
    setState(() {
      currentCoins = newCoins;
      currentScore = newScore;
      currentLevel = newLevel;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          height: 80,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // ✅ SCORE و COINS معاً على اليسار
                  Row(
                    children: [
                      // ✅ SCORE DISPLAY  
                      AnimatedBuilder(
                        animation: _scoreAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _scoreAnimation.value,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withAlpha(51),
                                    Colors.white.withAlpha(26),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Colors.white.withAlpha(77),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.emoji_events_rounded,
                                    color: AppTheme.primaryYellow,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _formatScore(currentScore),
                                    style: AppTheme.scoreStyle.copyWith(fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(width: 8), 
                      
                      // ✅ COINS DISPLAY - مرئي وواضح
                      AnimatedBuilder(
                        animation: _coinAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _coinAnimation.value,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.primaryYellow.withAlpha(204),
                                    AppTheme.primaryOrange.withAlpha(179),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppTheme.primaryYellow,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryYellow.withAlpha(77),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // ✅ أيقونة الذهب المتحركة والمرئية بوضوح
                                  Container(
                                    width: 20,
                                    height: 20,
                                    child: TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0.0, end: 1.0),
                                      duration: const Duration(milliseconds: 3000),
                                      builder: (context, value, child) {
                                        return Transform.rotate(
                                          angle: value * 6.28,
                                          child: const Text(
                                            '💰',
                                            style: TextStyle(
                                              fontSize: 16,
                                              shadows: [
                                                Shadow(
                                                  color: Colors.black,
                                                  blurRadius: 2,
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  // ✅ نص العملات بخط واضح وكبير
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withAlpha(77),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$currentCoins',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        shadows: [
                                          Shadow(
                                            color: Colors.black,
                                            blurRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                
                // ✨ LEVEL DISPLAY
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.primaryPurple.withOpacity(0.8),
                        AppTheme.primaryBlue.withOpacity(0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.primaryPurple.withOpacity(0.6),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.trending_up_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Lv.$currentLevel',
                        style: AppTheme.scoreStyle.copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),);
  }

  String _formatScore(int score) {
    if (score >= 1000000) {
      return '${(score / 1000000).toStringAsFixed(1)}M';
    } else if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    return score.toString();
  }
}