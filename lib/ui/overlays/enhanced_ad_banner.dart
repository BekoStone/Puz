import 'package:flutter/material.dart';
import '../../core/theme.dart';

class EnhancedAdBanner extends StatefulWidget {
  final bool isGameScreen;
  final VoidCallback? onAdClicked;

  const EnhancedAdBanner({
    super.key,
    this.isGameScreen = false,
    this.onAdClicked,
  });

  @override
  State<EnhancedAdBanner> createState() => _EnhancedAdBannerState();
}

class _EnhancedAdBannerState extends State<EnhancedAdBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _simulateAdLoading();
  }

  void _simulateAdLoading() async {
    // ✨ Simulate ad loading delay
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() {
        _isLoaded = true;
      });
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: EdgeInsets.only(
        left: 8,
        right: 8,
        bottom: widget.isGameScreen ? 8 : MediaQuery.of(context).padding.bottom + 8,
        top: 4,
      ),
      child: _isLoaded ? _buildLoadedAd() : _buildLoadingAd(),
    );
  }

  Widget _buildLoadedAd() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: GestureDetector(
            onTap: () {
              widget.onAdClicked?.call();
              _showAdClickedFeedback();
            },
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryYellow.withAlpha(204),
                    AppTheme.primaryOrange.withAlpha(204),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryYellow,
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryYellow.withAlpha(77),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // ✨ Main ad content
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ✨ Animated coin icon
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(seconds: 3),
                          builder: (context, value, child) {
                            return Transform.rotate(
                              angle: value * 6.28, // Full rotation
                              child: const Text(
                                '💰',
                                style: TextStyle(fontSize: 24),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        
                        // ✨ Ad text
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tap for FREE Coins!',
                              style: AppTheme.buttonStyle.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Watch ad • Earn 50+ coins',
                              style: AppTheme.buttonStyle.copyWith(
                                fontSize: 11,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(width: 12),
                        
                        // ✨ Call to action arrow
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 1500),
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(value * 5, 0),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  
                  // ✨ Ad label (required for compliance)
                  Positioned(
                    top: 2,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(77),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'AD',
                        style: AppTheme.buttonStyle.copyWith(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingAd() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.grey.withAlpha(51),
            Colors.grey.withAlpha(26),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withAlpha(26),
          width: 1,
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // ✨ Loading indicator
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withAlpha(128),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading ad...',
              style: AppTheme.buttonStyle.copyWith(
                color: Colors.white.withAlpha(128),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdClickedFeedback() {
    // ✨ Visual feedback when ad is clicked
    _pulseController.stop();
    _pulseController.reset();
    _pulseController.forward().then((_) {
      _pulseController.reverse().then((_) {
        if (mounted) {
          _pulseController.repeat(reverse: true);
        }
      });
    });

    // ✨ Show snackbar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.video_library, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Text(
              'Loading ad... Earn coins when finished!',
              style: AppTheme.buttonStyle.copyWith(fontSize: 14),
            ),
          ],
        ),
        backgroundColor: AppTheme.primaryGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

// ✨ Alternative: Simple static ad banner
class SimpleAdBanner extends StatelessWidget {
  final bool isGameScreen;
  
  const SimpleAdBanner({
    super.key,
    this.isGameScreen = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: EdgeInsets.only(
        left: 8,
        right: 8,
        bottom: isGameScreen ? 8 : MediaQuery.of(context).padding.bottom + 8,
        top: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade800,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.white.withAlpha(26),
          width: 1,
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.ads_click,
              color: Colors.white.withAlpha(77),
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Advertisement',
              style: AppTheme.buttonStyle.copyWith(
                color: Colors.white.withAlpha(77),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}