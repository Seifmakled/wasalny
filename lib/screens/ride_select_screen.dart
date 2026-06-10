import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';
import '../widgets/map.dart';
import '../widgets/ui.dart';
import 'trip_screen.dart';

const _kRoute = MapRoute(start: Offset(0.26, 0.64), end: Offset(0.72, 0.18));

class RideSelectScreen extends StatefulWidget {
  const RideSelectScreen({super.key, required this.destination});

  final Place destination;

  static void open(BuildContext context, Place destination) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RideSelectScreen(destination: destination),
      ),
    );
  }

  @override
  State<RideSelectScreen> createState() => _RideSelectScreenState();
}

class _RideSelectScreenState extends State<RideSelectScreen> {
  int _selected = 0;

  void _confirm() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TripScreen(
          destination: widget.destination,
          ride: kRideOptions[_selected],
        ),
      ),
    );
  }

  String _dropTime(RideOption ride) {
    final now = DateTime.now().add(Duration(minutes: ride.etaMin + 22));
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final minute = now.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${now.hour >= 12 ? 'PM' : 'AM'}';
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: StylizedMap(
              seed: 7,
              route: _kRoute,
              pickupLabel: 'Current location',
              destinationLabel: widget.destination.name,
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  FloatingCircleButton(
                    icon: Icons.arrow_back,
                    semanticLabel: 'Back',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const Spacer(),
                  FloatingCircleButton(
                    icon: Icons.my_location,
                    semanticLabel: 'Recenter map',
                    onTap: () {},
                  ),
                ],
              ),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.56,
            minChildSize: 0.42,
            maxChildSize: 0.88,
            builder: (context, scrollController) {
              return Container(
                decoration: const BoxDecoration(
                  color: W.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(W.rLg)),
                  boxShadow: [
                    BoxShadow(color: Color(0x29000000), blurRadius: 20),
                  ],
                ),
                child: Column(
                  children: [
                    const SheetGrabber(),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Choose a trip',
                              style: text.titleLarge!.copyWith(fontSize: 20),
                            ),
                          ),
                          const Tag('Promo applied'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: kRideOptions.length,
                        itemBuilder: (context, i) => _RideTile(
                          ride: kRideOptions[i],
                          selected: i == _selected,
                          dropTime: _dropTime(kRideOptions[i]),
                          onTap: () => setState(() => _selected = i),
                        ),
                      ),
                    ),
                    _BottomBar(
                      rideName: kRideOptions[_selected].name,
                      onConfirm: _confirm,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RideTile extends StatelessWidget {
  const _RideTile({
    required this.ride,
    required this.selected,
    required this.dropTime,
    required this.onTap,
  });

  final RideOption ride;
  final bool selected;
  final String dropTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? W.gray50 : W.white,
          borderRadius: BorderRadius.circular(W.rMd),
          border: Border.all(
            color: selected ? W.ink : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              height: 50,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(ride.icon, size: 38),
                  if (ride.tag != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Tag(ride.tag!, color: W.white, bg: W.blue),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          ride.name,
                          style: text.titleMedium!.copyWith(fontSize: 16.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.person, size: 13, color: W.gray500),
                      Text(
                        '${ride.seats}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: W.gray500,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${ride.etaMin} min away · $dropTime drop-off',
                    style: text.bodySmall!.copyWith(fontSize: 12.5),
                  ),
                  Text(
                    ride.description,
                    style: text.bodySmall!.copyWith(fontSize: 12.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  egp(ride.price),
                  style: text.titleMedium!.copyWith(
                    fontSize: 16,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (ride.oldPrice != null)
                  Text(
                    egp(ride.oldPrice!),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: W.gray400,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.rideName, required this.onConfirm});

  final String rideName;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: W.white,
        border: Border(top: BorderSide(color: W.gray200)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(W.rSm),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.payments_outlined,
                          size: 22, color: W.green),
                      const SizedBox(width: 10),
                      const Text(
                        'Cash',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· EGP',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: W.gray400),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: onConfirm,
                child: Text('Choose $rideName'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
