import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';
import '../widgets/map.dart';
import '../widgets/ui.dart';

const _kRoute = MapRoute(start: Offset(0.26, 0.64), end: Offset(0.72, 0.18));

enum _TripPhase { finding, arriving, onTrip, arrived }

class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.destination, required this.ride});

  final Place destination;
  final RideOption ride;

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen>
    with SingleTickerProviderStateMixin {
  _TripPhase _phase = _TripPhase.finding;
  late final AnimationController _car;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _car = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            mounted &&
            _phase == _TripPhase.onTrip) {
          setState(() => _phase = _TripPhase.arrived);
        }
      });
    // Phase script: find a driver, drive to pickup, then start the trip.
    _timer = Timer(const Duration(milliseconds: 2600), () {
      if (!mounted) return;
      setState(() => _phase = _TripPhase.arriving);
      _car.value = 0;
      _timer = Timer(const Duration(milliseconds: 2400), () {
        if (!mounted) return;
        setState(() => _phase = _TripPhase.onTrip);
        _car.forward();
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _car.dispose();
    super.dispose();
  }

  void _cancel() => Navigator.of(context).popUntil((r) => r.isFirst);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _car,
              builder: (context, _) => StylizedMap(
                seed: 7,
                route: _kRoute,
                ambientCars: _phase == _TripPhase.finding,
                tripProgress: _phase == _TripPhase.finding ? null : _car.value,
                pickupLabel:
                    _phase == _TripPhase.finding ? null : 'Current location',
                destinationLabel: widget.destination.name,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  FloatingCircleButton(
                    icon: Icons.arrow_back,
                    semanticLabel: 'Back',
                    onTap: _cancel,
                  ),
                  FloatingCircleButton(
                    icon: Icons.shield_outlined,
                    semanticLabel: 'Safety toolkit',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => SlideTransition(
                position: anim.drive(
                  Tween(begin: const Offset(0, 0.08), end: Offset.zero),
                ),
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: switch (_phase) {
                _TripPhase.finding => _FindingSheet(
                    key: const ValueKey('finding'),
                    ride: widget.ride,
                    onCancel: _cancel,
                  ),
                _TripPhase.arriving || _TripPhase.onTrip => _DriverSheet(
                    key: const ValueKey('driver'),
                    phase: _phase,
                    destination: widget.destination,
                    onCancel: _cancel,
                  ),
                _TripPhase.arrived => _ArrivedSheet(
                    key: const ValueKey('arrived'),
                    ride: widget.ride,
                    destination: widget.destination,
                    onDone: _cancel,
                  ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetShell extends StatelessWidget {
  const _SheetShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: W.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(W.rLg)),
        boxShadow: [BoxShadow(color: Color(0x29000000), blurRadius: 20)],
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

class _FindingSheet extends StatelessWidget {
  const _FindingSheet({super.key, required this.ride, required this.onCancel});

  final RideOption ride;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _SheetShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connecting you to a driver',
              style: text.titleLarge!.copyWith(fontSize: 19),
            ),
            const SizedBox(height: 6),
            Text(
              '${ride.name} · ${egp(ride.price)}',
              style: text.bodySmall!.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 18),
            const ClipRRect(
              borderRadius: BorderRadius.all(Radius.circular(3)),
              child: LinearProgressIndicator(
                minHeight: 5,
                color: W.ink,
                backgroundColor: W.gray200,
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                foregroundColor: W.ink,
                minimumSize: const Size.fromHeight(46),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DriverSheet extends StatelessWidget {
  const _DriverSheet({
    super.key,
    required this.phase,
    required this.destination,
    required this.onCancel,
  });

  final _TripPhase phase;
  final Place destination;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final arriving = phase == _TripPhase.arriving;
    return _SheetShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetGrabber(),
            Row(
              children: [
                Expanded(
                  child: Text(
                    arriving
                        ? '${kDriver.name.split(' ').first} is on the way'
                        : 'Heading to ${destination.name}',
                    style: text.titleLarge!.copyWith(fontSize: 19),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: W.ink,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    arriving ? '3 min' : '22 min',
                    style: const TextStyle(
                      color: W.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (arriving) ...[
              // PIN row.
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: W.gray50,
                  borderRadius: BorderRadius.circular(W.rMd),
                  border: Border.all(color: W.gray200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Share your PIN with the driver to start',
                        style: text.bodySmall!.copyWith(fontSize: 13),
                      ),
                    ),
                    for (final d in kDriver.pin.split(''))
                      Container(
                        margin: const EdgeInsets.only(left: 5),
                        width: 28,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: W.ink,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          d,
                          style: const TextStyle(
                            color: W.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Driver + car card.
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: W.gray200,
                      child: Text(
                        kDriver.name.split(' ').map((p) => p[0]).take(2).join(),
                        style: const TextStyle(
                          color: W.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -4,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: W.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: W.cardShadow,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star, size: 11, color: W.gold),
                                const SizedBox(width: 2),
                                Text(
                                  kDriver.rating.toStringAsFixed(2),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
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
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        kDriver.name,
                        style: text.titleMedium!.copyWith(fontSize: 15.5),
                      ),
                      Text(
                        '${kDriver.car} · ${kDriver.trips} trips',
                        style: text.bodySmall!.copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: W.ink, width: 1.5),
                    borderRadius: BorderRadius.circular(W.rSm),
                  ),
                  child: Text(
                    kDriver.plate,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Message + quick actions.
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.centerLeft,
                    decoration: BoxDecoration(
                      color: W.gray100,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      'Any pickup notes?',
                      style: text.bodySmall!.copyWith(fontSize: 13.5),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                _RoundAction(icon: Icons.call, label: 'Call'),
                const SizedBox(width: 8),
                _RoundAction(icon: Icons.ios_share, label: 'Share trip'),
              ],
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                foregroundColor: W.red,
                minimumSize: const Size.fromHeight(44),
              ),
              child: const Text('Cancel ride'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: W.gray100,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () {},
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 20),
          ),
        ),
      ),
    );
  }
}

class _ArrivedSheet extends StatefulWidget {
  const _ArrivedSheet({
    super.key,
    required this.ride,
    required this.destination,
    required this.onDone,
  });

  final RideOption ride;
  final Place destination;
  final VoidCallback onDone;

  @override
  State<_ArrivedSheet> createState() => _ArrivedSheetState();
}

class _ArrivedSheetState extends State<_ArrivedSheet> {
  int _stars = 0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _SheetShell(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: W.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: W.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "You've arrived",
                        style: text.titleLarge!.copyWith(fontSize: 20),
                      ),
                      Text(
                        widget.destination.name,
                        style: text.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  egp(widget.ride.price),
                  style: text.titleLarge!.copyWith(fontSize: 19),
                ),
              ],
            ),
            const Divider(height: 28),
            Text(
              'How was your trip with ${kDriver.name.split(' ').first}?',
              style: text.titleMedium,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    onPressed: () => setState(() => _stars = i),
                    tooltip: '$i star${i > 1 ? 's' : ''}',
                    icon: Icon(
                      i <= _stars ? Icons.star : Icons.star_border,
                      size: 34,
                      color: i <= _stars ? W.gold : W.gray400,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            FilledButton(onPressed: widget.onDone, child: const Text('Done')),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
