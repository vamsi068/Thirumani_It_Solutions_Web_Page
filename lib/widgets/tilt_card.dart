import 'package:material_ui/material_ui.dart';

/// High-performance 3D perspective tilt card.
/// Uses a ValueNotifier + RepaintBoundary so pointer hover NEVER rebuilds
/// `widget.child` and runs at a locked 60 FPS on Flutter Web.
class TiltCard extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final double maxTilt;
  final double hoverScale;
  final bool showGlare;
  final Color? shadowColor;

  const TiltCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.maxTilt = 0.18,
    this.hoverScale = 1.025,
    this.showGlare = true,
    this.shadowColor,
  });

  @override
  State<TiltCard> createState() => _TiltCardState();
}

class _TiltState {
  final double rx;
  final double ry;
  final double gx;
  final double gy;
  final bool hovered;

  const _TiltState({
    this.rx = 0,
    this.ry = 0,
    this.gx = 0,
    this.gy = 0,
    this.hovered = false,
  });
}

class _TiltCardState extends State<TiltCard> {
  final ValueNotifier<_TiltState> _tilt = ValueNotifier(const _TiltState());

  @override
  void dispose() {
    _tilt.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event) {
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;
    final size = renderObject.size;
    if (size.width <= 0 || size.height <= 0) return;

    final pos = renderObject.globalToLocal(event.position);
    final nx = (pos.dx / size.width).clamp(0.0, 1.0) - 0.5;
    final ny = (pos.dy / size.height).clamp(0.0, 1.0) - 0.5;

    _tilt.value = _TiltState(
      ry: nx * widget.maxTilt,
      rx: -ny * widget.maxTilt,
      gx: nx * 2,
      gy: ny * 2,
      hovered: true,
    );
  }

  void _onExit(PointerEvent _) {
    _tilt.value = const _TiltState();
  }

  @override
  Widget build(BuildContext context) {
    final shadowBase = widget.shadowColor ?? const Color(0xFF0F1B3D);

    return RepaintBoundary(
      child: MouseRegion(
        onHover: _onHover,
        onExit: _onExit,
        child: ValueListenableBuilder<_TiltState>(
          valueListenable: _tilt,
          child: widget.child,
          builder: (context, t, staticChild) {
            final matrix = Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateX(t.rx)
              ..rotateY(t.ry);

            if (t.hovered) {
              matrix.multiply(
                Matrix4.diagonal3Values(
                  widget.hoverScale,
                  widget.hoverScale,
                  1.0,
                ),
              );
            }

            return AnimatedContainer(
              duration: const Duration(milliseconds: 110),
              curve: Curves.easeOut,
              transform: matrix,
              transformAlignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                boxShadow: [
                  BoxShadow(
                    color: shadowBase.withValues(alpha: t.hovered ? 0.20 : 0.07),
                    blurRadius: t.hovered ? 26 : 12,
                    offset: Offset(0, t.hovered ? 16 : 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius),
                child: Stack(
                  children: [
                    staticChild!,
                    if (widget.showGlare && t.hovered)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(t.gx, t.gy),
                                radius: 0.9,
                                colors: [
                                  Colors.white.withValues(alpha: 0.14),
                                  Colors.transparent,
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
        ),
      ),
    );
  }
}
