import 'package:flutter/material.dart';
import '../../core/theme.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onClose;
  final VoidCallback onToggleMusic;
  final VoidCallback onToggleSFX;

  const SettingsScreen({
    super.key,
    required this.onClose,
    required this.onToggleMusic,
    required this.onToggleSFX,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  bool musicEnabled = true;
  bool sfxEnabled = true;
  
  late AnimationController _slideController;
  late AnimationController _iconController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _iconAnimation;

  @override
  void initState() {
    super.initState();
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _iconController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.elasticOut,
    ));
    
    _iconAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(
      parent: _iconController,
      curve: Curves.easeInOut,
    ));
    
    _slideController.forward();
    _iconController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _slideController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black54,
      body: Stack(
        children: [
          // ✨ Animated background particles
          ...List.generate(12, (index) => _buildFloatingParticle(index)),
          
          Center(
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                constraints: const BoxConstraints(maxWidth: 400),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ✨ ENHANCED HEADER
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryPurple.withAlpha(204),
                            AppTheme.primaryBlue.withAlpha(204),
                          ],
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(23),
                          topRight: Radius.circular(23),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              AnimatedBuilder(
                                animation: _iconAnimation,
                                builder: (context, child) {
                                  return Transform.rotate(
                                    angle: _iconAnimation.value * 0.5,
                                    child: const Text(
                                      '⚙️',
                                      style: TextStyle(fontSize: 28),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 15),
                              Text(
                                'SETTINGS',
                                style: AppTheme.titleStyle.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(51),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: widget.onClose,
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // ✨ SETTINGS CONTENT
                    Padding(
                      padding: const EdgeInsets.all(25),
                      child: Column(
                        children: [
                          // ✨ AUDIO SETTINGS SECTION
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: AppTheme.cardDecoration(
                              color: Colors.white.withAlpha(26),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('🎵', style: TextStyle(fontSize: 24)),
                                    const SizedBox(width: 10),
                                    Text(
                                      'AUDIO SETTINGS',
                                      style: AppTheme.titleStyle.copyWith(
                                        fontSize: 18,
                                        color: AppTheme.primaryYellow,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                
                                // Music Toggle
                                EnhancedSettingsTile(
                                  icon: Icons.music_note_rounded,
                                  title: 'Background Music',
                                  subtitle: 'Play cheerful background music',
                                  value: musicEnabled,
                                  onToggle: (value) {
                                    setState(() {
                                      musicEnabled = value;
                                    });
                                    widget.onToggleMusic();
                                  },
                                  color: AppTheme.primaryBlue,
                                ),
                                
                                const SizedBox(height: 15),
                                
                                // SFX Toggle
                                EnhancedSettingsTile(
                                  icon: Icons.volume_up_rounded,
                                  title: 'Sound Effects',
                                  subtitle: 'Play game sound effects',
                                  value: sfxEnabled,
                                  onToggle: (value) {
                                    setState(() {
                                      sfxEnabled = value;
                                    });
                                    widget.onToggleSFX();
                                  },
                                  color: AppTheme.primaryGreen,
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 25),
                          
                          // ✨ GAME INFO SECTION
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: AppTheme.cardDecoration(
                              color: AppTheme.primaryPink.withAlpha(26),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Text('🎮', style: TextStyle(fontSize: 24)),
                                    const SizedBox(width: 10),
                                    Text(
                                      'BOX HOOKS',
                                      style: AppTheme.titleStyle.copyWith(
                                        fontSize: 20,
                                        color: AppTheme.primaryPink,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppTheme.primaryYellow.withAlpha(153),
                                        AppTheme.primaryOrange.withAlpha(153),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Version 1.0.0',
                                    style: AppTheme.buttonStyle.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'A colorful puzzle adventure!',
                                  style: AppTheme.buttonStyle.copyWith(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 25),
                          
                          // ✨ ENHANCED RESET BUTTON
                          Container(
                            width: double.infinity,
                            height: 50,
                            decoration: AppTheme.cheerfulButtonDecoration(
                              color: Colors.red.shade400,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () {
                                  _showResetDialog();
                                },
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.refresh_rounded,
                                        color: Colors.white,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Reset Progress',
                                        style: AppTheme.buttonStyle.copyWith(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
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
        ],
      ),
    );
  }

  Widget _buildFloatingParticle(int index) {
    final random = (index * 1337) % 1000 / 1000.0;
    return AnimatedBuilder(
      animation: _iconAnimation,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * random,
          top: MediaQuery.of(context).size.height * random + 
               _iconAnimation.value * 20,
          child: Opacity(
            opacity: 0.4,
            child: Container(
              width: 4 + (index % 3) * 2,
              height: 4 + (index % 3) * 2,
              decoration: BoxDecoration(
                color: AppTheme.blockColors[index % AppTheme.blockColors.length],
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.blockColors[index % AppTheme.blockColors.length].withAlpha(77),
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

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2A2A2A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Text('⚠️', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Text(
                'Reset Progress',
                style: AppTheme.titleStyle.copyWith(
                  fontSize: 20,
                  color: Colors.red.shade300,
                ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to reset all progress? This action cannot be undone and you will lose all your achievements and coins.',
            style: AppTheme.buttonStyle.copyWith(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: AppTheme.buttonStyle.copyWith(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ),
            Container(
              decoration: AppTheme.cheerfulButtonDecoration(
                color: Colors.red.shade400,
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onClose();
                },
                child: Text(
                  'Reset',
                  style: AppTheme.buttonStyle.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class EnhancedSettingsTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onToggle;
  final Color color;

  const EnhancedSettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onToggle,
    required this.color,
  });

  @override
  State<EnhancedSettingsTile> createState() => _EnhancedSettingsTileState();
}

class _EnhancedSettingsTileState extends State<EnhancedSettingsTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  widget.color.withAlpha(51),
                  widget.color.withAlpha(26),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: widget.color.withAlpha(77),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.color.withAlpha(51),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    widget.icon,
                    color: widget.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: AppTheme.buttonStyle.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle,
                        style: AppTheme.buttonStyle.copyWith(
                          fontSize: 12,
                          color: Colors.white60,
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    _controller.forward().then((_) {
                      _controller.reverse();
                    });
                    widget.onToggle(!widget.value);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 60,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: widget.value
                            ? [widget.color, widget.color.withAlpha(204)]
                            : [Colors.grey.shade600, Colors.grey.shade700],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.value ? widget.color : Colors.grey).withAlpha(77),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: AnimatedAlign(
                      duration: const Duration(milliseconds: 200),
                      alignment: widget.value ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        width: 26,
                        height: 26,
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(13),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(51),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}