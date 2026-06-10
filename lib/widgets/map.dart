import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// A route between two normalized (0..1) coordinates on the map.
class MapRoute {
  const MapRoute({required this.start, required this.end});

  final Offset start;
  final Offset end;
}

/// Builds the on-screen route polyline (manhattan path with rounded corners).
Path buildRoutePath(Size size, MapRoute route) {
  final s = Offset(route.start.dx * size.width, route.start.dy * size.height);
  final e = Offset(route.end.dx * size.width, route.end.dy * size.height);
  final midX = s.dx + (e.dx - s.dx) * 0.62;

  final points = [s, Offset(midX, s.dy), Offset(midX, e.dy), e];
  return _roundedPolyline(points, 18);
}

Path _roundedPolyline(List<Offset> pts, double radius) {
  final path = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (var i = 1; i < pts.length - 1; i++) {
    final prev = pts[i - 1];
    final corner = pts[i];
    final next = pts[i + 1];
    final inLen = (corner - prev).distance;
    final outLen = (next - corner).distance;
    final r = math.min(radius, math.min(inLen / 2, outLen / 2));
    if (r < 1) {
      path.lineTo(corner.dx, corner.dy);
      continue;
    }
    final inDir = (corner - prev) / inLen;
    final outDir = (next - corner) / outLen;
    final a = corner - inDir * r;
    final b = corner + outDir * r;
    path
      ..lineTo(a.dx, a.dy)
      ..quadraticBezierTo(corner.dx, corner.dy, b.dx, b.dy);
  }
  path.lineTo(pts.last.dx, pts.last.dy);
  return path;
}

/// A stylized vector city map. Deterministic per [seed]; needs no API keys.
class StylizedMap extends StatefulWidget {
  const StylizedMap({
    super.key,
    this.seed = 7,
    this.route,
    this.tripProgress,
    this.ambientCars = true,
    this.ambientCarCount = 6,
    this.pickupLabel,
    this.destinationLabel,
  });

  final int seed;
  final MapRoute? route;

  /// 0..1 position of the trip car along [route]; null hides the car.
  final double? tripProgress;
  final bool ambientCars;
  final int ambientCarCount;
  final String? pickupLabel;
  final String? destinationLabel;

  @override
  State<StylizedMap> createState() => _StylizedMapState();
}

class _StylizedMapState extends State<StylizedMap>
    with SingleTickerProviderStateMixin {
  AnimationController? _drift;

  @override
  void initState() {
    super.initState();
    if (widget.ambientCars) {
      _drift = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 60),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _drift?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final route = widget.route;
          final routePath = route == null ? null : buildRoutePath(size, route);

          return Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(
                painter: _MapPainter(seed: widget.seed, routePath: routePath),
              ),
              if (widget.ambientCars && _drift != null)
                AnimatedBuilder(
                  animation: _drift!,
                  builder: (context, _) => CustomPaint(
                    painter: _AmbientCarsPainter(
                      seed: widget.seed,
                      t: _drift!.value,
                      count: widget.ambientCarCount,
                    ),
                  ),
                ),
              if (route != null) ..._buildRouteMarkers(size, route, routePath!),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildRouteMarkers(Size size, MapRoute route, Path path) {
    final widgets = <Widget>[];
    final start =
        Offset(route.start.dx * size.width, route.start.dy * size.height);
    final end = Offset(route.end.dx * size.width, route.end.dy * size.height);

    widgets.add(_marker(start, isSquare: false));
    widgets.add(_marker(end, isSquare: true));

    if (widget.pickupLabel != null) {
      widgets.add(_labelChip(size, start, widget.pickupLabel!, false));
    }
    if (widget.destinationLabel != null) {
      widgets.add(_labelChip(size, end, widget.destinationLabel!, true));
    }

    final progress = widget.tripProgress;
    if (progress != null) {
      final metrics = path.computeMetrics().toList();
      if (metrics.isNotEmpty) {
        final metric = metrics.first;
        final tangent =
            metric.getTangentForOffset(metric.length * progress.clamp(0, 1));
        if (tangent != null) {
          widgets.add(
            Positioned(
              left: tangent.position.dx - 11,
              top: tangent.position.dy - 22,
              child: Transform.rotate(
                // Vector angle is y-down; the glyph points up by default.
                angle: -tangent.angle + math.pi / 2,
                child: const _CarGlyph(size: 22),
              ),
            ),
          );
        }
      }
    }
    return widgets;
  }

  Widget _marker(Offset at, {required bool isSquare}) {
    return Positioned(
      left: at.dx - 8,
      top: at.dy - 8,
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: W.white,
          shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
          boxShadow: W.cardShadow,
        ),
        alignment: Alignment.center,
        child: Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: W.black,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
          ),
        ),
      ),
    );
  }

  Widget _labelChip(Size size, Offset at, String text, bool isDestination) {
    final onLeftHalf = at.dx < size.width / 2;
    return Positioned(
      left: onLeftHalf ? at.dx + 14 : null,
      right: onLeftHalf ? null : size.width - at.dx + 14,
      top: at.dy - 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: W.black, boxShadow: W.floatShadow),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: W.white,
                shape: isDestination ? BoxShape.rectangle : BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: W.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarGlyph extends StatelessWidget {
  const _CarGlyph({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size * 2,
      decoration: BoxDecoration(
        color: W.black,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(size * 0.45),
          bottom: Radius.circular(size * 0.25),
        ),
        border: Border.all(color: W.white, width: 2),
        boxShadow: W.cardShadow,
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.seed, this.routePath});

  final int seed;
  final Path? routePath;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed);
    canvas.drawRect(Offset.zero & size, Paint()..color = W.mapBg);

    // City blocks — slightly darker patches under the street grid.
    final blockPaint = Paint()..color = W.mapBlock;
    for (var i = 0; i < 10; i++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rnd.nextDouble() * size.width,
          rnd.nextDouble() * size.height,
          40 + rnd.nextDouble() * 110,
          30 + rnd.nextDouble() * 80,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(rect, blockPaint);
    }

    // Parks.
    final parkPaint = Paint()..color = W.mapPark;
    for (var i = 0; i < 3; i++) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rnd.nextDouble() * size.width * 0.8,
          rnd.nextDouble() * size.height * 0.8,
          60 + rnd.nextDouble() * 90,
          50 + rnd.nextDouble() * 70,
        ),
        const Radius.circular(18),
      );
      canvas.drawRRect(rect, parkPaint);
    }

    // The Nile — a soft band crossing one corner.
    final water = Path()
      ..moveTo(-40, size.height * 0.78)
      ..quadraticBezierTo(
        size.width * 0.18,
        size.height * 0.94,
        size.width * 0.42,
        size.height * 1.1,
      )
      ..lineTo(size.width * 0.18, size.height * 1.2)
      ..quadraticBezierTo(
        size.width * 0.02,
        size.height * 1.0,
        -40,
        size.height * 0.92,
      )
      ..close();
    canvas.drawPath(water, Paint()..color = W.mapWater);

    // Main avenues — warm-tinted wide diagonals.
    final avenue = Paint()
      ..color = W.mapAvenue
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(-20, size.height * (0.2 + rnd.nextDouble() * 0.25)),
      Offset(size.width + 20, size.height * (0.55 + rnd.nextDouble() * 0.3)),
      avenue,
    );
    canvas.drawLine(
      Offset(size.width * (0.55 + rnd.nextDouble() * 0.25), -20),
      Offset(size.width * (0.1 + rnd.nextDouble() * 0.2), size.height + 20),
      avenue,
    );

    // Street grid — white minor roads with slight jitter.
    final road = Paint()
      ..color = W.mapRoad
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    var x = 10.0 + rnd.nextDouble() * 30;
    while (x < size.width) {
      road.strokeWidth = 5 + rnd.nextDouble() * 5;
      canvas.drawLine(
        Offset(x + rnd.nextDouble() * 8 - 4, -10),
        Offset(x + rnd.nextDouble() * 16 - 8, size.height + 10),
        road,
      );
      x += 55 + rnd.nextDouble() * 60;
    }
    var y = 10.0 + rnd.nextDouble() * 30;
    while (y < size.height) {
      road.strokeWidth = 5 + rnd.nextDouble() * 5;
      canvas.drawLine(
        Offset(-10, y + rnd.nextDouble() * 8 - 4),
        Offset(size.width + 10, y + rnd.nextDouble() * 16 - 8),
        road,
      );
      y += 55 + rnd.nextDouble() * 60;
    }

    final route = routePath;
    if (route != null) {
      canvas.drawPath(
        route,
        Paint()
          ..color = W.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.seed != seed || old.routePath != routePath;
}

class _AmbientCarsPainter extends CustomPainter {
  _AmbientCarsPainter({required this.seed, required this.t, this.count = 6});

  final int seed;
  final double t;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed + 99);
    final body = Paint()..color = W.gray900;
    // The 0..1 controller value spans 60 seconds of travel time.
    final secs = t * 60;
    final wrapW = size.width + 60;
    final wrapH = size.height + 60;
    for (var i = 0; i < count; i++) {
      final base = Offset(
        rnd.nextDouble() * size.width,
        rnd.nextDouble() * size.height,
      );
      final angle = rnd.nextDouble() * math.pi * 2;
      final speed = 14 + rnd.nextDouble() * 26; // px per second
      final travel = secs * speed;
      // Cruise along the heading and wrap around the edges.
      final pos = Offset(
        (base.dx + math.cos(angle) * travel) % wrapW - 30,
        (base.dy + math.sin(angle) * travel) % wrapH - 30,
      );

      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(angle + math.pi / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, -8, 8, 16),
          const Radius.circular(3),
        ),
        body,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_AmbientCarsPainter old) =>
      old.t != t || old.seed != seed || old.count != count;
}
