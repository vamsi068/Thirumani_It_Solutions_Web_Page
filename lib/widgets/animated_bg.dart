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
              // Orb 1: Vivid 3D Royal Blue sphere (top-right)
              Positioned(
                top: 24,
                right: 40,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi;
                    final dy = math.sin(angle) * 28;
                    final dx = math.cos(angle) * 14;
                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 260 : 280,
                    color: Colors.blue,
                    coreAlpha: dark ? 0.55 : 0.14,
                  ),
                ),
              ),
              // Orb 2: Vivid 3D Purple sphere (bottom-left)
              Positioned(
                bottom: 20,
                left: 24,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi + 2.1;
                    final dy = math.sin(angle) * 30;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 230 : 240,
                    color: Colors.purple,
                    coreAlpha: dark ? 0.50 : 0.10,
                  ),
                ),
              ),
              // Orb 3: Vivid 3D Thirumani Gold sphere (center-left)
              Positioned(
                top: 160,
                left: 200,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final angle = _controller.value * 2 * math.pi + 4.2;
                    final dx = math.cos(angle) * 38;
                    final dy = math.sin(angle) * 16;
                    return Transform.translate(
                      offset: Offset(dx, dy),
                      child: child,
                    );
                  },
                  child: _glowOrb(
                    size: dark ? 170 : 200,
                    color: AppColors.gold,
                    coreAlpha: dark ? 0.56 : 0.18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Pure radial gradient 3D glowing sphere — vivid visual depth with zero
  /// Skia Gaussian blur lag.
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
            center: const Alignment(-0.25, -0.25),
            radius: 0.72,
            stops: const [0.0, 0.34, 0.68, 1.0],
            colors: [
              Colors.white.withValues(alpha: coreAlpha * 0.65),
              color.withValues(alpha: coreAlpha),
              color.withValues(alpha: coreAlpha * 0.32),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      ),
    );
  }
}
