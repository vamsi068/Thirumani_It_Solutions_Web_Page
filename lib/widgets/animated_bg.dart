import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// High-performance 3D floating glowing orbs background.
/// - Uses zero-blur radial gradients (no expensive Gaussian BoxShadow blurs).
/// - Uses a single lightweight AnimationController inside a RepaintBoundary
///   so orb motion never repaints surrounding page content.
/// - Keeps `Positioned` strictly as direct children of `Stack`.
class AnimatedBg extends StatefulWidget {
  final bool dark;

  const AnimatedBg({
    super.key,
    this.dark = true,
  });

  @override
  State<AnimatedBg> createState() => _AnimatedBgState();
}

class _AnimatedBgState extends State<AnimatedBg>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.dark;

    return RepaintBoundary(
      child: IgnorePointer(
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: dark
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF0A1931),
                            Color(0xFF13294B),
                            Color(0xFF0B2E2A),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : const LinearGradient(
                          colors: [AppColors.ivoryLight, AppColors.ivory],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                ),
              ),
              // Orb 1: Royal Blue glow (top-right)
              Positioned(
                top: -40,
                right: 10,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi;
                    final dy = math.sin(angle) * 20;
                    final dx = math.cos(angle) * 10;
                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 320 : 300,
                    color: AppColors.royal,
                    coreAlpha: dark ? 0.36 : 0.12,
                  ),
                ),
              ),
              // Orb 2: Deep Indigo glow (bottom-left)
              Positioned(
                bottom: -60,
                left: -20,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi + 2.1;
                    final dy = math.sin(angle) * 22;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 280 : 260,
                    color: const Color(0xFF6D28D9),
                    coreAlpha: dark ? 0.30 : 0.08,
                  ),
                ),
              ),
              // Orb 3: Thirumani Gold glow (mid-left)
              Positioned(
                top: 120,
                left: 160,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi + 4.2;
                    final dx = math.cos(angle) * 26;
                    final dy = math.sin(angle) * 14;
                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 210 : 220,
                    color: AppColors.gold,
                    coreAlpha: dark ? 0.34 : 0.16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Pure radial gradient glow — looks identical to a soft 3D blurred orb
  /// with zero Skia Gaussian blur overhead.
  Widget _glowOrb({
    required double size,
    required Color color,
    required double coreAlpha,
  }) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.2, -0.2),
            radius: 0.72,
            stops: const [0.0, 0.38, 0.72, 1.0],
            colors: [
              Colors.white.withValues(alpha: coreAlpha * 0.45),
              color.withValues(alpha: coreAlpha),
              color.withValues(alpha: coreAlpha * 0.28),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
