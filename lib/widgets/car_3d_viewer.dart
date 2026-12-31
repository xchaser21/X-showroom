import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/algeria_cars.dart';

/// Shared network car photo with shimmer-like placeholder and graceful fallback.
class CarPhotoImage extends StatelessWidget {
  const CarPhotoImage({
    super.key,
    required this.car,
    this.fit = BoxFit.cover,
  });

  final AlgeriaCar car;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      car.imageUrl,
      headers: kWikimediaHeaders,
      fit: fit,
      gaplessPlayback: true,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                car.accentColor.withValues(alpha: 0.16),
                const Color(0xFF14141E),
              ],
            ),
          ),
          child: Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: car.accentColor,
              ),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                car.accentColor.withValues(alpha: 0.2),
                const Color(0xFF14141E),
              ],
            ),
          ),
          child: Center(
            child: Icon(
              Icons.directions_car_filled_rounded,
              color: car.accentColor.withValues(alpha: 0.75),
              size: 48,
            ),
          ),
        );
      },
    );
  }
}

/// Interactive 3D perspective tilt wrapper used on catalog cards.
/// Responds smoothly to mouse hover on desktop and tap scale on mobile.
class Car3DTiltCard extends StatefulWidget {
  const Car3DTiltCard({
    super.key,
    required this.accentColor,
    required this.child,
  });

  final Color accentColor;
  final Widget child;

  @override
  State<Car3DTiltCard> createState() => _Car3DTiltCardState();
}

class _Car3DTiltCardState extends State<Car3DTiltCard> {
  Offset _tilt = Offset.zero; // x = yaw (-1..1), y = pitch (-1..1)
  bool _hovered = false;

  void _updateTilt(Offset localPos, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final dx = ((localPos.dx / size.width) - 0.5) * 2;
    final dy = ((localPos.dy / size.height) - 0.5) * 2;
    setState(() {
      _hovered = true;
      _tilt = Offset(dx.clamp(-1.0, 1.0), dy.clamp(-1.0, 1.0));
    });
  }

  void _resetTilt() {
    setState(() {
      _hovered = false;
      _tilt = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        return MouseRegion(
          onHover: (event) => _updateTilt(event.localPosition, size),
          onExit: (_) => _resetTilt(),
          child: TweenAnimationBuilder<Offset>(
            tween: Tween<Offset>(end: _tilt),
            duration: Duration(milliseconds: _hovered ? 90 : 320),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              final matrix = Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateX(-value.dy * 0.12)
                ..rotateY(value.dx * 0.14);

              return Transform(
                alignment: Alignment.center,
                transform: matrix,
                child: Stack(
                  fit: StackFit.passthrough,
                  children: [
                    child!,
                    if (_hovered)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              gradient: RadialGradient(
                                center: Alignment(value.dx * 0.7, value.dy * 0.7),
                                radius: 1.1,
                                colors: [
                                  widget.accentColor.withValues(alpha: 0.14),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Interactive 3D showroom viewer for a car's detail modal/screen.
/// Supports drag-to-tilt/rotate in 3D, auto-orbit animation, dynamic specular
/// sheen, floating parallax badges, reflection floor, and zoom control.
class Car3DShowroomViewer extends StatefulWidget {
  const Car3DShowroomViewer({super.key, required this.car});

  final AlgeriaCar car;

  @override
  State<Car3DShowroomViewer> createState() => _Car3DShowroomViewerState();
}

class _Car3DShowroomViewerState extends State<Car3DShowroomViewer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  double _yaw = 0.0; // horizontal tilt (-0.52..0.52 rad)
  double _pitch = 0.06; // vertical tilt (-0.28..0.28 rad)
  double _zoom = 1.0;
  bool _autoOrbit = true;

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _autoOrbit = false;
      _yaw = (_yaw + details.delta.dx * 0.008).clamp(-0.52, 0.52);
      _pitch = (_pitch - details.delta.dy * 0.006).clamp(-0.26, 0.26);
    });
  }

  void _resetView() {
    setState(() {
      _autoOrbit = false;
      _yaw = 0.0;
      _pitch = 0.05;
      _zoom = 1.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onPanUpdate: _onPanUpdate,
          onDoubleTap: _resetView,
          child: SizedBox(
            height: 270,
            width: double.infinity,
            child: AnimatedBuilder(
              animation: _orbitController,
              builder: (context, child) {
                final t = _orbitController.value * 2 * math.pi;
                final yaw = _autoOrbit ? math.sin(t) * 0.28 : _yaw;
                final pitch = _autoOrbit ? math.cos(t * 2) * 0.06 + 0.04 : _pitch;

                final matrix = Matrix4.identity()
                  ..setEntry(3, 2, 0.0014)
                  ..rotateX(pitch)
                  ..rotateY(yaw);

                final scaleMatrix = Matrix4.diagonal3Values(_zoom, _zoom, 1.0);
                final combined = matrix.multiplied(scaleMatrix);

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // Ambient showroom floor glow
                    Positioned(
                      bottom: 10,
                      child: Container(
                        width: 280,
                        height: 36,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(100),
                          boxShadow: [
                            BoxShadow(
                              color: car.accentColor.withValues(alpha: 0.42),
                              blurRadius: 42,
                              spreadRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Subtle turntable ellipse ring
                    Positioned(
                      bottom: 18,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.002)
                          ..rotateX(1.22),
                        child: Container(
                          width: 290,
                          height: 150,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: car.accentColor.withValues(alpha: 0.35),
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Floating 3D car card with dynamic specular lighting
                    Transform(
                      alignment: Alignment.center,
                      transform: combined,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 310,
                            height: 188,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: car.accentColor.withValues(alpha: 0.45),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  blurRadius: 28,
                                  offset: Offset(-yaw * 26, 16),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                CarPhotoImage(car: car, fit: BoxFit.cover),
                                // Dynamic moving glare sheen
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment(-yaw * 2.2 - 0.6, -1.0),
                                      end: Alignment(-yaw * 2.2 + 0.8, 1.0),
                                      colors: [
                                        Colors.white.withValues(alpha: 0.22),
                                        Colors.transparent,
                                        Colors.black.withValues(alpha: 0.28),
                                      ],
                                      stops: const [0.0, 0.42, 1.0],
                                    ),
                                  ),
                                ),
                                // Parallax 3D tag
                                Positioned(
                                  top: 10,
                                  left: 10,
                                  child: Transform.translate(
                                    offset: Offset(yaw * 10, -pitch * 8),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xBB0A0A0F),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: car.accentColor
                                              .withValues(alpha: 0.5),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.view_in_ar_rounded,
                                            color: car.accentColor,
                                            size: 13,
                                          ),
                                          const SizedBox(width: 4),
                                          const Text(
                                            '3D VIEW',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.7,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // Angle readout
                                Positioned(
                                  bottom: 8,
                                  right: 10,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xB30A0A0F),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      '${(yaw * 180 / math.pi).round()}°',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Subtle mirrored floor reflection (fixed layout height to avoid overflow)
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 310,
                            height: 30,
                            child: Opacity(
                              opacity: 0.24,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: ShaderMask(
                                  shaderCallback: (rect) => const LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [Colors.white, Colors.transparent],
                                  ).createShader(rect),
                                  blendMode: BlendMode.dstIn,
                                  child: Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.diagonal3Values(
                                      1.0,
                                      -1.0,
                                      1.0,
                                    ),
                                    child: CarPhotoImage(
                                      car: car,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () => setState(() => _autoOrbit = !_autoOrbit),
              style: FilledButton.styleFrom(
                backgroundColor: _autoOrbit
                    ? car.accentColor.withValues(alpha: 0.2)
                    : Colors.white.withValues(alpha: 0.06),
                foregroundColor: _autoOrbit ? car.accentColor : Colors.white70,
                visualDensity: VisualDensity.compact,
              ),
              icon: Icon(
                _autoOrbit ? Icons.pause_rounded : Icons.play_arrow_rounded,
                size: 16,
              ),
              label: Text(
                _autoOrbit ? 'Orbit On' : 'Auto Orbit',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.outlined(
              onPressed: _resetView,
              tooltip: 'Reset 3D angle',
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                side: BorderSide(color: Colors.white.withValues(alpha: 0.14)),
              ),
              icon: const Icon(Icons.refresh_rounded, size: 16),
            ),
            const SizedBox(width: 12),
            const Icon(Icons.zoom_in_rounded, size: 16, color: Colors.white54),
            Expanded(
              child: Slider(
                value: _zoom,
                min: 0.9,
                max: 1.3,
                activeColor: car.accentColor,
                onChanged: (value) => setState(() => _zoom = value),
              ),
            ),
          ],
        ),
        Text(
          'Drag to rotate in 3D • Double-tap to reset',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.45),
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
