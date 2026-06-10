import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';
import '../widgets/map.dart';
import '../widgets/ui.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Text('Activity', style: text.headlineMedium!.copyWith(fontSize: 26)),
          const SizedBox(height: 14),
          Row(
            children: const [
              _FilterChip(label: 'Personal', selected: true),
              SizedBox(width: 8),
              _FilterChip(label: 'All trips'),
              SizedBox(width: 8),
              _FilterChip(label: 'This month'),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            'Past',
            style: text.titleLarge!.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 10),
          for (final trip in kPastTrips) _TripCard(trip: trip),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, this.selected = false});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: selected ? W.ink : W.gray100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: selected ? W.white : W.ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (selected) ...const [
            SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down, size: 16, color: W.white),
          ],
        ],
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final TripRecord trip;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Pressable(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: W.white,
          borderRadius: BorderRadius.circular(W.rMd),
          border: Border.all(color: W.gray200),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(W.rSm),
              child: SizedBox(
                width: 72,
                height: 72,
                child: StylizedMap(
                  seed: trip.mapSeed,
                  ambientCars: false,
                  route: const MapRoute(
                    start: Offset(0.2, 0.78),
                    end: Offset(0.78, 0.22),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.destination,
                    style: text.titleMedium!.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(trip.date, style: text.bodySmall),
                  const SizedBox(height: 4),
                  trip.canceled
                      ? const Tag('Canceled', color: W.red)
                      : Text(
                        egp(trip.price),
                        style: text.titleMedium!.copyWith(fontSize: 14),
                      ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                foregroundColor: W.ink,
                side: const BorderSide(color: W.gray300),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text(
                'Rebook',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
