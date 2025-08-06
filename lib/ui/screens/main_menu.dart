import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/assets.dart';

class MainMenuScreen extends StatefulWidget {
  final VoidCallback onPlay;
  final VoidCallback onReward;
  final VoidCallback onShop;
  final VoidCallback onSettings;

  const MainMenuScreen({
    super.key,
    required this.onPlay,
    required this.onReward,
    required this.onShop,
    required this.onSettings,
  });

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late AnimationController _buttonsController;
  late Animation<double> _floatingAnimation;
  late Animation<double> _buttonsAnimation;

  @override
  void initState() {
    super.initState();
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _buttonsController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _floatingAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));
    
    _buttonsAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _buttonsController,
      curve: Curves.elasticOut,
    ));
    
    _floatingController.repeat(reverse: true);
    _buttonsController.forward();
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _buttonsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.cheerfulGradient,
        ),
        child: Stack(
          children: [
            // ✨ FLOATING PARTICLES BACKGROUND
            ...List.generate(8, (index) => _buildFloatingParticle(index)),
            
            // ✨ MAIN CONTENT
            SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: AnimatedBuilder(
                          animation: _buttonsAnimation,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _buttonsAnimation.value,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // ✨ LOGO WITH FLOATING ANIMATION
                                  AnimatedBuilder(
                                    animation: _floatingAnimation,
                                    builder: (context, child) {
                                      return Transform.translate(
                                        offset: Offset(0, _floatingAnimation.value * 10),
                                        child: Container(
                                          margin: const EdgeInsets.only(bottom: 40),
                                          padding: const EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            gradient: const LinearGradient(
                                              colors: [
                                                Colors.white24,
                                                Colors.white10,
                                              ],
                                            ),
                                            borderRadius: BorderRadius.circular(30),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withAlpha(26),
                                                blurRadius: 20,
                                                offset: const Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            Assets.logoMain,
                                            width: 280,
                                            height: 120,
                                            fit: BoxFit.contain,
                                            errorBuilder: (context, error, stackTrace) {
                                              return Text(
                                                "BOX HOOKS",
                                                style: AppTheme.titleStyle.copyWith(
                                                  fontSize: 48,
                                                  foreground: Paint()
                                                    ..shader = const LinearGradient(
                                                      colors: [
                                                        Colors.white,
                                                        Color(0xFFFFC947),
                                                      ],
                                                    ).createShader(const Rect.fromLTWH(0, 0, 200, 70)),
                                                ),
                                              );
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  
                                  const SizedBox(height: 20),
                                  
                                  // ✨ GAME BUTTONS WITH STAGGERED ANIMATION
                                  _buildAnimatedButton(
                                    text: "PLAY",
                                    onPressed: widget.onPlay,
                                    color: AppTheme.primaryGreen,
                                    icon: Icons.play_arrow_rounded,
                                    delay: 0,
                                  ),
                                  
                                  _buildAnimatedButton(
                                    text: "DAILY REWARD",
                                    onPressed: widget.onReward,
                                    color: AppTheme.primaryYellow,
                                    icon: Icons.card_giftcard_rounded,
                                    delay: 100,
                                  ),
                                  
                                  _buildAnimatedButton(
                                    text: "SHOP",
                                    onPressed: widget.onShop,
                                    color: AppTheme.primaryPink,
                                    icon: Icons.shopping_bag_rounded,
                                    delay: 200,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // ✨ SETTINGS BUTTON WITH MODERN DESIGN
            Positioned(
              top: MediaQuery.of(context).padding.top + 20,
              right: 20,
              child: Container(
                decoration: AppTheme.cheerfulButtonDecoration(
                  color: Colors.white.withAlpha(51),
                ),
                child: IconButton(
                  onPressed: widget.onSettings,
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  tooltip: 'Settings',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedButton({
    required String text,
    required VoidCallback onPressed,
    required Color color,
    required IconData icon,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 50),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 280,
              child: MenuButton(
                text: text,
                onPressed: onPressed,
                color: color,
                icon: icon,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingParticle(int index) {
    final random = (index * 1337) % 1000 / 1000.0;
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * random,
          top: MediaQuery.of(context).size.height * random + 
               _floatingAnimation.value * 20,
          child: Opacity(
            opacity: 0.3,
            child: Container(
              width: 4 + (index % 3) * 2,
              height: 4 + (index % 3) * 2,
              decoration: BoxDecoration(
                color: AppTheme.blockColors[index % AppTheme.blockColors.length],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        );
      },
    );
  }
}

class MenuButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final IconData icon;

  const MenuButton({
    required this.text,
    required this.onPressed,
    required this.color,
    required this.icon,
    super.key,
  });

  @override
  State<MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<MenuButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _isPressed = true);
        _pressController.forward();
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _pressController.reverse();
        widget.onPressed();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
        _pressController.reverse();
      },
      child: AnimatedBuilder(
        animation: _pressController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 - (_pressController.value * 0.05),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
              decoration: AppTheme.cheerfulButtonDecoration(
                color: widget.color,
                isPressed: _isPressed,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    widget.icon,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 15),
                  Text(
                    widget.text,
                    style: AppTheme.buttonStyle.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}