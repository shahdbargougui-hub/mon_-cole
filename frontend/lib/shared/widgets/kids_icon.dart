import 'package:flutter/material.dart';

/// Preset color themes for kid icons
enum KidsIconTheme {
  purple,
  pink,
  blue,
  orange,
  green,
  yellow,
  teal,
  red,
}

/// A vibrant, playful icon badge widget designed for kids apps.
/// Replaces plain monochrome material icons with rounded, multi-tone, 3D-feeling icon cards.
class KidsIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final double iconSize;
  final KidsIconTheme colorTheme;
  final Color? customBgColor;
  final Color? customIconColor;
  final bool isBubble;
  final VoidCallback? onTap;

  const KidsIcon({
    super.key,
    required this.icon,
    this.size = 48.0,
    this.iconSize = 24.0,
    this.colorTheme = KidsIconTheme.purple,
    this.customBgColor,
    this.customIconColor,
    this.isBubble = false,
    this.onTap,
  });

  /// Factory helper for home icon
  factory KidsIcon.home({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.home_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.purple,
    );
  }

  /// Factory helper for school/courses icon
  factory KidsIcon.school({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.school_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.blue,
    );
  }

  /// Factory helper for schedule/calendar icon
  factory KidsIcon.calendar({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.calendar_month_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.orange,
    );
  }

  /// Factory helper for grades/bulletin icon
  factory KidsIcon.grades({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.star_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.yellow,
    );
  }

  /// Factory helper for GPS icon
  factory KidsIcon.gps({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.directions,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.green,
    );
  }

  /// Factory helper for profile icon
  factory KidsIcon.profile({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.face_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.pink,
    );
  }

  /// Factory helper for chat icon
  factory KidsIcon.chat({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.chat_bubble_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.teal,
    );
  }

  /// Factory helper for alert icon
  factory KidsIcon.alert({double size = 44, double iconSize = 22}) {
    return KidsIcon(
      icon: Icons.notifications_active_rounded,
      size: size,
      iconSize: iconSize,
      colorTheme: KidsIconTheme.red,
    );
  }

  _IconColors _resolveColors() {
    if (customBgColor != null) {
      return _IconColors(
        bg: customBgColor!,
        icon: customIconColor ?? Colors.white,
        shadow: customBgColor!.withOpacity(0.35),
      );
    }

    switch (colorTheme) {
      case KidsIconTheme.purple:
        return const _IconColors(
          bg: Color(0xFF8E44AD),
          bgGradientStart: Color(0xFFA55AEA),
          bgGradientEnd: Color(0xFF7B2CBF),
          icon: Colors.white,
          shadow: Color(0x408E44AD),
        );
      case KidsIconTheme.pink:
        return const _IconColors(
          bg: Color(0xFFFF5252),
          bgGradientStart: Color(0xFFFF758C),
          bgGradientEnd: Color(0xFFFF7EB3),
          icon: Colors.white,
          shadow: Color(0x40FF5252),
        );
      case KidsIconTheme.blue:
        return const _IconColors(
          bg: Color(0xFF2980B9),
          bgGradientStart: Color(0xFF4FACFE),
          bgGradientEnd: Color(0xFF00F2FE),
          icon: Colors.white,
          shadow: Color(0x402980B9),
        );
      case KidsIconTheme.orange:
        return const _IconColors(
          bg: Color(0xFFE67E22),
          bgGradientStart: Color(0xFFFF9A9E),
          bgGradientEnd: Color(0xFFFECFEF),
          icon: Color(0xFFD35400),
          shadow: Color(0x40E67E22),
        );
      case KidsIconTheme.green:
        return const _IconColors(
          bg: Color(0xFF2ECC71),
          bgGradientStart: Color(0xFF43E97B),
          bgGradientEnd: Color(0xFF38F9D7),
          icon: Colors.white,
          shadow: Color(0x402ECC71),
        );
      case KidsIconTheme.yellow:
        return const _IconColors(
          bg: Color(0xFFF1C40F),
          bgGradientStart: Color(0xFFFFE000),
          bgGradientEnd: Color(0xFFFF7500),
          icon: Colors.white,
          shadow: Color(0x40F1C40F),
        );
      case KidsIconTheme.teal:
        return const _IconColors(
          bg: Color(0xFF1ABC9C),
          bgGradientStart: Color(0xFF00C9FF),
          bgGradientEnd: Color(0xFF92FE9D),
          icon: Colors.white,
          shadow: Color(0x401ABC9C),
        );
      case KidsIconTheme.red:
        return const _IconColors(
          bg: Color(0xFFE74C3C),
          bgGradientStart: Color(0xFFFF0844),
          bgGradientEnd: Color(0xFFFFB199),
          icon: Colors.white,
          shadow: Color(0x40E74C3C),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _resolveColors();

    Widget child = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: isBubble ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isBubble ? null : BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          colors: [
            colors.bgGradientStart ?? colors.bg,
            colors.bgGradientEnd ?? colors.bg,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.shadow,
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.1),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: iconSize,
          color: colors.icon,
        ),
      ),
    );

    if (onTap != null) {
      child = GestureDetector(
        onTap: onTap,
        child: child,
      );
    }

    return child;
  }
}

class _IconColors {
  final Color bg;
  final Color? bgGradientStart;
  final Color? bgGradientEnd;
  final Color icon;
  final Color shadow;

  const _IconColors({
    required this.bg,
    this.bgGradientStart,
    this.bgGradientEnd,
    required this.icon,
    required this.shadow,
  });
}
