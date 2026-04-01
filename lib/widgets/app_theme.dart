// lib/widgets/app_theme.dart
import 'package:flutter/material.dart';

class AppTheme {
  // Colores principales
  static const Color bg = Color(0xFF05080F);
  static const Color surface = Color(0xFF0D1220);
  static const Color surface2 = Color(0xFF131926);
  static const Color accent = Color(0xFF4F8CFF);
  static const Color accent2 = Color(0xFFA259FF);
  static const Color accent3 = Color(0xFF00E5C3);
  static const Color accent4 = Color(0xFFFF6B6B);
  static const Color accent5 = Color(0xFFFFD166);
  static const Color textPrimary = Color(0xFFE8EAF0);
  static const Color textMuted = Color(0xFF6B7594);
  static const Color border = Color(0x264F8CFF);

  // Colores por categoría
  static Color categoryColor(String category) {
    switch (category) {
      case 'memoria': return accent;
      case 'velocidad': return accent3;
      case 'calculo': return accent2;
      case 'lenguaje': return accent5;
      case 'atencion': return const Color(0xFFFF9F43);
      case 'logica': return const Color(0xFF54A0FF);
      case 'flexibilidad': return accent4;
      default: return accent;
    }
  }

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: const ColorScheme.dark(
      primary: accent,
      secondary: accent2,
      surface: surface,
      background: bg,
    ),
    fontFamily: 'sans-serif',
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      foregroundColor: textPrimary,
      elevation: 0,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w700),
      bodyMedium: TextStyle(color: textMuted),
    ),
  );
}

// ─── Widgets reutilizables ────────────────────────────────────────────────────

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: borderColor ?? AppTheme.border,
            width: 1,
          ),
        ),
        child: child,
      ),
    );
  }
}

class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final List<Color> colors;

  const GradientText(this.text, {
    super.key,
    this.style,
    this.colors = const [AppTheme.accent, AppTheme.accent2],
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => LinearGradient(
        colors: colors,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds),
      child: Text(text, style: (style ?? const TextStyle()).copyWith(color: Colors.white)),
    );
  }
}

class SkillRing extends StatelessWidget {
  final double value; // 0.0 - 1.0
  final Color color;
  final String label;
  final String score;

  const SkillRing({
    super.key,
    required this.value,
    required this.color,
    required this.label,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 5,
                color: Colors.white.withOpacity(0.07),
              ),
              CircularProgressIndicator(
                value: value.clamp(0.0, 1.0),
                strokeWidth: 5,
                color: color,
                strokeCap: StrokeCap.round,
              ),
              Center(
                child: Text(
                  score,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textMuted,
            fontSize: 10,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class TimerBar extends StatelessWidget {
  final double progress; // 1.0 = full, 0.0 = empty

  const TimerBar({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(4),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.accent, AppTheme.accent2],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }
}

class NeonButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final List<Color>? colors;
  final double? width;

  const NeonButton({
    super.key,
    required this.label,
    required this.onTap,
    this.colors,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors ?? [AppTheme.accent, AppTheme.accent2],
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
