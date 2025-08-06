import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/box_hooks_game.dart';
import '../ui/screens/main_menu.dart';
import '../ui/screens/animated_splash.dart';
import '../ui/screens/settings_screen.dart';
import '../ui/overlays/enhanced_game_over_overlay.dart';
import '../ui/overlays/game_ui_overlay.dart';
import '../ui/overlays/power_up_store_overlay.dart';
import '../core/theme.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> with WidgetsBindingObserver {
  late final BoxHooksGame game;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeGame();
    _setPreferredOrientations();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _initializeGame() {
    game = BoxHooksGame();
    setState(() {
      _isInitialized = true;
    });
  }

  void _setPreferredOrientations() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    // ✨ Enhanced status bar styling
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.black,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (!_isInitialized) return;
    
    switch (state) {
      case AppLifecycleState.paused:
        game.pauseGame();
        break;
      case AppLifecycleState.resumed:
        game.resumeGame();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'Box Hooks',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Fredoka', // ✨ Enhanced font
        visualDensity: VisualDensity.adaptivePlatformDensity,
        
        // ✨ Enhanced theme configuration
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        
        // ✨ Enhanced dialog theme
        dialogTheme: DialogThemeData(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 10,
        ),
        
        // ✨ Enhanced button themes
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 6,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      ),
      home: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF667eea), // ✅ لون مبهج أساسي
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF667eea), // أزرق لطيف
                  Color(0xFF764ba2), // بنفسجي جميل
                  Color(0xFF8e44ad), // بنفسجي داكن
                ],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
            child: Stack(
              children: [
                // ✅ Main game widget
                GameWidget<BoxHooksGame>.controlled(
                  gameFactory: () => game,
                  overlayBuilderMap: _buildOverlayMap(),
                  initialActiveOverlays: const ['AnimatedSplash'],
                ),
                
                // ✅ Ad banner placeholder at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: _buildAdBannerPlaceholder(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Map<String, Widget Function(BuildContext, BoxHooksGame)> _buildOverlayMap() {
    return {
      // ✨ Enhanced splash screen
      'AnimatedSplash': (context, game) => AnimatedSplashScreen(
        onFinish: () {
          game.showMainMenu();
        },
      ),
      
      // ✨ Enhanced main menu
      'MainMenu': (context, game) => MainMenuScreen(
        onPlay: () {
          game.startGame();
        },
        onReward: game.claimDailyReward,
        onShop: game.openShop,
        onSettings: () => _showSettings(context),
      ),
      
      // ✨ Enhanced game UI overlay
      'GameUI': (context, game) => GameUIOverlay(
        game: game,
      ),
      
      // ✨ Enhanced game over overlay
      'GameOver': (context, game) => EnhancedGameOverOverlay(
        finalScore: game.getFinalScore(),
        level: game.getFinalLevel(),
        linesCleared: game.getFinalLinesCleared(),
        gridFillPercentage: game.getGridFillPercentage(),
        coinsEarned: game.getCoinsEarned(),
        achievementsUnlocked: game.getUnlockedAchievements(),
        canUndo: game.canUndoFromGameOver(),
        undoCount: game.getRemainingUndos(),
        onRestart: game.restartGame,
        onMainMenu: game.returnToMainMenu,
        onShare: game.shareScore,
        onUndo: game.canUndoFromGameOver() ? game.undoFromGameOver : null,
        onWatchAd: game.watchAdForCoins,
        onBuyPowerUps: () => _showPowerUpStore(context),
      ),
      
      // ✨ Power-up store overlay
      'PowerUpStore': (context, game) => PowerUpStoreOverlay(
        currentCoins: game.getCurrentCoins(),
        inventory: game.getPowerUpInventory(),
        onPurchase: (powerUpType) {
          game.purchasePowerUpWithCoins(powerUpType);
        },
        onClose: () {
          game.overlays.remove('PowerUpStore');
        },
      ),
    };
  }

  // ✨ تحسين تصميم الـ ad banner
  Widget _buildAdBannerPlaceholder() {
    return Container(
      height: 60,
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryPurple.withOpacity(0.3),
            AppTheme.primaryBlue.withOpacity(0.2),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: AppTheme.primaryBlue.withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.ads_click_rounded,
              color: AppTheme.primaryBlue.withOpacity(0.7),
              size: 24,
            ),
            const SizedBox(width: 10),
            Text(
              'مساحة إعلانية • Ad Space',
              style: AppTheme.buttonStyle.copyWith(
                color: AppTheme.primaryBlue.withOpacity(0.8),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✨ Enhanced settings dialog
  void _showSettings(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return SettingsScreen(
          onClose: () {
            Navigator.of(context).pop();
          },
          onToggleMusic: () {
            game.toggleMusic();
          },
          onToggleSFX: () {
            game.toggleSoundEffects();
          },
        );
      },
    );
  }

  // ✨ Enhanced power-up store dialog
  void _showPowerUpStore(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      builder: (BuildContext context) {
        return PowerUpStoreOverlay(
          currentCoins: game.getCurrentCoins(),
          inventory: game.getPowerUpInventory(),
          onPurchase: (powerUpType) {
            game.purchasePowerUpWithCoins(powerUpType);
            Navigator.of(context).pop(); // Close after purchase
          },
          onClose: () {
            Navigator.of(context).pop();
          },
        );
      },
    );
  }
}