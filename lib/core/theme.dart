import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ✨ CHEERFUL COLOR PALETTE
  static const Color primaryPurple = Color(0xFF6C63FF);
  static const Color primaryBlue = Color(0xFF00D4FF);
  static const Color primaryPink = Color(0xFFFF6B9D);
  static const Color primaryYellow = Color(0xFFFFC947);
  static const Color primaryGreen = Color(0xFF00E676);
  static const Color primaryOrange = Color(0xFFFF9500);
  
  // ✨ BACKGROUND GRADIENTS
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF667eea),
      Color(0xFF764ba2),
    ],
  );
  
  static const LinearGradient cheerfulGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFB75A),
      Color(0xFFED8F03),
    ],
  );
  
  static const LinearGradient gameBackgroundGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF4A90E2),
      Color(0xFF5CB3F5),
      Color(0xFF7ED4FD),
    ],
  );
  
  // ✨ BLOCK COLORS
  static const List<Color> blockColors = [
    Color(0xFF6C63FF), // Purple
    Color(0xFF00D4FF), // Blue
    Color(0xFFFF6B9D), // Pink
    Color(0xFFFFC947), // Yellow
    Color(0xFF00E676), // Green
    Color(0xFFFF9500), // Orange
    Color(0xFF9C27B0), // Deep Purple
    Color(0xFF2196F3), // Material Blue
  ];
  
  // ✨ POWER-UP COLORS
  static const Map<String, Color> powerUpColors = {
    'shuffle': Color(0xFF00E676),
    'undo': Color(0xFFFF9500),
    'hammer': Color(0xFFFF6B9D),
    'bomb': Color(0xFF6C63FF),
    'hint': Color(0xFFFFC947),
  };

  static final titleStyle = GoogleFonts.fredoka(
    textStyle: const TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.white,
      shadows: [
        Shadow(
          offset: Offset(2, 2),
          blurRadius: 4,
          color: Colors.black26,
        ),
      ],
    ),
  );
  
  static final buttonStyle = GoogleFonts.fredoka(
    textStyle: const TextStyle(
      fontWeight: FontWeight.w600,
      color: Colors.white,
      shadows: [
        Shadow(
          offset: Offset(1, 1),
          blurRadius: 2,
          color: Colors.black26,
        ),
      ],
    ),
  );
  
  static final scoreStyle = GoogleFonts.fredoka(
    textStyle: const TextStyle(
      fontWeight: FontWeight.bold,
      color: Colors.white,
      fontSize: 18,
      shadows: [
        Shadow(
          offset: Offset(1, 1),
          blurRadius: 3,
          color: Colors.black38,
        ),
      ],
    ),
  );

  // ✨ ANIMATED BUTTON STYLE
  static BoxDecoration cheerfulButtonDecoration({
    required Color color,
    bool isPressed = false,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isPressed
            ? [color.withAlpha(204), color]
            : [color, color.withAlpha(179)],
      ),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: color.withAlpha(77),
          blurRadius: isPressed ? 4 : 8,
          offset: isPressed ? const Offset(1, 2) : const Offset(2, 4),
        ),
        if (!isPressed)
          BoxShadow(
            color: Colors.white.withAlpha(51),
            blurRadius: 1,
            offset: const Offset(-1, -1),
          ),
      ],
    );
  }

  // ✨ CARD DECORATION
  static BoxDecoration cardDecoration({
    Color? color,
    double borderRadius = 15,
  }) {
    return BoxDecoration(
      color: color ?? Colors.white.withAlpha(26),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: Colors.white.withAlpha(51),
        width: 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withAlpha(26),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  // ✨ GRID CELL STYLE
  static BoxDecoration gridCellDecoration({
    bool isOccupied = false,
    bool isHighlighted = false,
  }) {
    if (isOccupied) {
      return BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6C63FF), Color(0xFF9C27B0)],
        ),
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withAlpha(77),
            blurRadius: 4,
            offset: const Offset(1, 2),
          ),
        ],
      );
    }
    
    return BoxDecoration(
      color: isHighlighted 
          ? Colors.white.withAlpha(51)
          : Colors.white.withAlpha(13),
      borderRadius: BorderRadius.circular(4),
      border: Border.all(
        color: isHighlighted 
            ? Colors.white.withAlpha(102)
            : Colors.white.withAlpha(38),
        width: 1,
      ),
    );
  }
}