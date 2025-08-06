import 'package:flutter/material.dart';
import '../../core/theme.dart';

class EnhancedGameOverOverlay extends StatefulWidget {
  final int finalScore;
  final int level;
  final int linesCleared;
  final double gridFillPercentage;
  final int coinsEarned;
  final List<String> achievementsUnlocked;
  final bool canUndo;
  final int undoCount;
  final VoidCallback onRestart;
  final VoidCallback onMainMenu;
  final VoidCallback onShare;
  final VoidCallback? onUndo;
  final VoidCallback? onWatchAd;
  final VoidCallback? onBuyPowerUps;

  const EnhancedGameOverOverlay({
    super.key,
    required this.finalScore,
    required this.level,
    required this.linesCleared,
    required this.gridFillPercentage,
    required this.coinsEarned,
    required this.achievementsUnlocked,
    required this.canUndo,
    required this.undoCount,
    required this.onRestart,
    required this.onMainMenu,
    required this.onShare,
    this.onUndo,
    this.onWatchAd,
    this.onBuyPowerUps,
  });

  @override
  State<EnhancedGameOverOverlay> createState() => _EnhancedGameOverOverlayState();
}

class _EnhancedGameOverOverlayState extends State<EnhancedGameOverOverlay>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _bounceController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));
    
    _bounceAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));
    
    _slideController.forward();
    _bounceController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Stack(
        children: [
          // ✨ Animated background particles
          ...List.generate(15, (index) => _buildFloatingParticle(index)),
          
          Center(
            child: SlideTransition(
              position: _slideAnimation,
              child: ScaleTransition(
                scale: _bounceAnimation,
                child: Container(
                  margin: const EdgeInsets.all(20),
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.9,
                    maxHeight: MediaQuery.of(context).size.height * 0.8,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(77),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                    border: Border.all(
                      color: Colors.white.withAlpha(51),
                      width: 2,
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(25),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ✨ GAME OVER HEADER WITH CHEERFUL DESIGN
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppTheme.primaryYellow.withAlpha(204),
                                AppTheme.primaryOrange.withAlpha(204),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryYellow.withAlpha(77),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            "🎮 GAME OVER 🎮",
                            style: AppTheme.titleStyle.copyWith(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 20),

                        // ✨ ACHIEVEMENT NOTIFICATION
                        if (widget.achievementsUnlocked.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: AppTheme.cardDecoration(
                              color: AppTheme.primaryGreen.withAlpha(51),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text("🏆", style: TextStyle(fontSize: 24)),
                                    const SizedBox(width: 10),
                                    Text(
                                      "ACHIEVEMENT UNLOCKED!",
                                      style: AppTheme.titleStyle.copyWith(
                                        color: AppTheme.primaryGreen,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ...widget.achievementsUnlocked.take(2).map((achievement) => 
                                  Text(
                                    achievement,
                                    style: AppTheme.buttonStyle.copyWith(fontSize: 12),
                                    textAlign: TextAlign.center,
                                  )
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // ✨ ENHANCED FINAL SCORE DISPLAY
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: AppTheme.cardDecoration(
                            color: Colors.white.withAlpha(26),
                          ),
                          child: Column(
                            children: [
                              Text(
                                "FINAL SCORE",
                                style: AppTheme.titleStyle.copyWith(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.primaryBlue.withAlpha(153),
                                      AppTheme.primaryPurple.withAlpha(153),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Text(
                                  _formatScore(widget.finalScore),
                                  style: AppTheme.titleStyle.copyWith(
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              
                              // ✨ COINS EARNED DISPLAY
                              if (widget.coinsEarned > 0) ...[
                                const SizedBox(height: 15),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.primaryYellow.withAlpha(204),
                                        AppTheme.primaryOrange.withAlpha(204),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text("💰", style: TextStyle(fontSize: 20)),
                                      const SizedBox(width: 8),
                                      Text(
                                        "+${widget.coinsEarned} coins earned",
                                        style: AppTheme.buttonStyle.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),

                        // ✨ ENHANCED GAME STATISTICS
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: AppTheme.cardDecoration(),
                          child: Column(
                            children: [
                              Text(
                                "🎯 GAME STATISTICS",
                                style: AppTheme.titleStyle.copyWith(fontSize: 18),
                              ),
                              const SizedBox(height: 15),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildStatItem("Level", widget.level.toString(), AppTheme.primaryPurple),
                                  _buildStatItem("Lines", widget.linesCleared.toString(), AppTheme.primaryBlue),
                                  _buildStatItem("Grid Fill", "${widget.gridFillPercentage.toStringAsFixed(1)}%", AppTheme.primaryPink),
                                ],
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 25),

                        // ✨ UNDO OPTION (if available)
                        if (widget.canUndo && widget.onUndo != null) ...[
                          _buildEnhancedButton(
                            text: "↩️ UNDO LAST MOVE (${widget.undoCount} left)",
                            onPressed: widget.onUndo!,
                            color: AppTheme.primaryOrange,
                            isSecondary: false,
                          ),
                          const SizedBox(height: 15),
                        ],

                        // ✨ PRIMARY ACTION BUTTONS
                        _buildEnhancedButton(
                          text: "🎮 PLAY AGAIN",
                          onPressed: widget.onRestart,
                          color: AppTheme.primaryGreen,
                          isSecondary: false,
                        ),
                        
                        const SizedBox(height: 15),

                        // ✨ MONETIZATION ROW
                        if (widget.onWatchAd != null || widget.onBuyPowerUps != null) ...[
                          Row(
                            children: [
                              if (widget.onWatchAd != null)
                                Expanded(
                                  child: _buildSmallButton(
                                    text: "📺 AD +50",
                                    onPressed: widget.onWatchAd!,
                                    color: AppTheme.primaryPurple,
                                  ),
                                ),
                              
                              if (widget.onWatchAd != null && widget.onBuyPowerUps != null) 
                                const SizedBox(width: 10),

                              if (widget.onBuyPowerUps != null)
                                Expanded(
                                  child: _buildSmallButton(
                                    text: "🛒 POWER-UPS",
                                    onPressed: widget.onBuyPowerUps!,
                                    color: AppTheme.primaryBlue,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 15),
                        ],

                        // ✨ SECONDARY ACTION BUTTONS
                        Row(
                          children: [
                            Expanded(
                              child: _buildSmallButton(
                                text: "📤 SHARE",
                                onPressed: widget.onShare,
                                color: AppTheme.primaryYellow,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _buildSmallButton(
                                text: "🏠 MENU",
                                onPressed: widget.onMainMenu,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // ✨ RETENTION HOOK
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: AppTheme.cardDecoration(
                            color: AppTheme.primaryBlue.withAlpha(51),
                          ),
                          child: Row(
                            children: [
                              const Text("💡", style: TextStyle(fontSize: 20)),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  "Keep playing to unlock more achievements and earn bonus coins!",
                                  style: AppTheme.buttonStyle.copyWith(
                                    color: AppTheme.primaryBlue,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedButton({
    required String text,
    required VoidCallback onPressed,
    required Color color,
    bool isSecondary = false,
  }) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: AppTheme.cheerfulButtonDecoration(color: color),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: Center(
            child: Text(
              text,
              style: AppTheme.buttonStyle.copyWith(
                fontSize: isSecondary ? 16 : 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallButton({
    required String text,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      height: 45,
      decoration: AppTheme.cheerfulButtonDecoration(color: color),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onPressed,
          child: Center(
            child: Text(
              text,
              style: AppTheme.buttonStyle.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withAlpha(153),
                color.withAlpha(102),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: color.withAlpha(77),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            value,
            style: AppTheme.titleStyle.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTheme.buttonStyle.copyWith(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingParticle(int index) {
    final random = (index * 1337) % 1000 / 1000.0;
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * random,
          top: MediaQuery.of(context).size.height * random + 
               _bounceAnimation.value * 30,
          child: Opacity(
            opacity: 0.6,
            child: Container(
              width: 6 + (index % 4) * 2,
              height: 6 + (index % 4) * 2,
              decoration: BoxDecoration(
                color: AppTheme.blockColors[index % AppTheme.blockColors.length],
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blockColors[index % AppTheme.blockColors.length].withAlpha(128),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatScore(int score) {
    return score.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}