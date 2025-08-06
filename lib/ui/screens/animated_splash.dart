import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../../core/assets.dart';

class AnimatedSplashScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const AnimatedSplashScreen({super.key, required this.onFinish});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _particleController;
  late final AnimationController _pulseController;
  
  late final Animation<double> _logoAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _particleAnimation;
  late final Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // ✨ Logo animation controller
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    
    // ✨ Particle animation controller
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    
    // ✨ Pulse animation controller
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // ✨ Logo entrance animation
    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.elasticOut,
    );
    
    // ✨ Fade in animation
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));
    
    // ✨ Scale animation
    _scaleAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.2, 0.8, curve: Curves.elasticOut),
    ));
    
    // ✨ Particle animation
    _particleAnimation = CurvedAnimation(
      parent: _particleController,
      curve: Curves.easeInOut,
    );
    
    // ✨ Pulse animation
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _startAnimations();
  }

  void _startAnimations() async {
    // ✨ Start particle animation immediately
    _particleController.repeat(reverse: true);
    
    // ✨ Delay before logo animation
    await Future.delayed(const Duration(milliseconds: 300));
    
    // ✨ Start logo animation
    _logoController.forward();
    
    // ✨ Start pulse animation after logo appears
    await Future.delayed(const Duration(milliseconds: 800));
    _pulseController.repeat(reverse: true);
    
    // ✨ Wait for logo animation to complete
    await _logoController.forward();
    
    // ✨ Wait a bit more for visual effect
    await Future.delayed(const Duration(milliseconds: 500));
    
    print("🧪 Animation complete");
    await Future.delayed(const Duration(milliseconds: 100));
    print("🔥 Triggering onFinish...");
    widget.onFinish();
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
            // ✨ Animated background particles
            ...List.generate(20, (index) => _buildAnimatedParticle(index)),
            
            // ✨ Main splash content
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_logoAnimation, _pulseAnimation]),
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Transform.scale(
                        scale: _pulseAnimation.value,
                        child: Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withAlpha(51),
                                Colors.white.withAlpha(26),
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
                            border: Border.all(
                              color: Colors.white.withAlpha(77),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // ✨ Logo with enhanced styling
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withAlpha(77),
                                      Colors.white.withAlpha(26),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withAlpha(51),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Image.asset(
                                  Assets.logoMain,
                                  width: 220,
                                  height: 100,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Column(
                                      children: [
                                        // ✨ Fallback with colorful text
                                        ShaderMask(
                                          shaderCallback: (bounds) => LinearGradient(
                                            colors: [
                                              AppTheme.primaryYellow,
                                              AppTheme.primaryOrange,
                                              AppTheme.primaryPink,
                                            ],
                                          ).createShader(bounds),
                                          child: Text(
                                            "BOX HOOKS",
                                            style: AppTheme.titleStyle.copyWith(
                                              fontSize: 42,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        // ✨ Colorful puzzle pieces
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            _buildPuzzlePiece(AppTheme.primaryBlue),
                                            const SizedBox(width: 5),
                                            _buildPuzzlePiece(AppTheme.primaryPink),
                                            const SizedBox(width: 5),
                                            _buildPuzzlePiece(AppTheme.primaryGreen),
                                            const SizedBox(width: 5),
                                            _buildPuzzlePiece(AppTheme.primaryYellow),
                                          ],
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // ✨ Animated loading text
                              AnimatedBuilder(
                                animation: _particleController,
                                builder: (context, child) {
                                  return Opacity(
                                    opacity: 0.5 + (_particleAnimation.value * 0.5),
                                    child: Text(
                                      "Loading your colorful adventure...",
                                      style: AppTheme.buttonStyle.copyWith(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  );
                                },
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // ✨ Animated loading indicator
                              AnimatedBuilder(
                                animation: _particleController,
                                builder: (context, child) {
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(4, (index) {
                                      final delay = index * 0.2;
                                      final animationValue = (_particleAnimation.value + delay) % 1.0;
                                      return AnimatedContainer(
                                        duration: const Duration(milliseconds: 100),
                                        margin: const EdgeInsets.symmetric(horizontal: 3),
                                        width: 8,
                                        height: 8 + (animationValue * 8),
                                        decoration: BoxDecoration(
                                          color: AppTheme.blockColors[index].withAlpha(204),
                                          borderRadius: BorderRadius.circular(4),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.blockColors[index].withAlpha(128),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedParticle(int index) {
    final random = (index * 1337) % 1000 / 1000.0;
    final size = 4.0 + (index % 4) * 2;
    final color = AppTheme.blockColors[index % AppTheme.blockColors.length];
    
    return AnimatedBuilder(
      animation: _particleAnimation,
      builder: (context, child) {
        final offset = _particleAnimation.value * 50;
        return Positioned(
          left: MediaQuery.of(context).size.width * random + 
                (index.isEven ? offset : -offset),
          top: MediaQuery.of(context).size.height * random + 
               _particleAnimation.value * 30,
          child: Opacity(
            opacity: 0.6,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    color,
                    color.withAlpha(128),
                  ],
                ),
                borderRadius: BorderRadius.circular(size / 2),
                boxShadow: [
                  BoxShadow(
                    color: color.withAlpha(77),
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

  Widget _buildPuzzlePiece(Color color) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (_pulseAnimation.value - 1.0) * 0.5,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color,
                  color.withAlpha(179),
                ],
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: color.withAlpha(102),
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _particleController.dispose();
    _pulseController.dispose();
    super.dispose();
  }
}