import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/ui.dart';
import 'search_screen.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  void _openSearch(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const SearchScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final services = [
      (Icons.directions_car_filled, 'Ride', 'Promo', true),
      (Icons.event_available, 'Reserve', null, true),
      (Icons.alt_route, 'Intercity', null, true),
      (Icons.inventory_2_outlined, 'Courier', null, true),
      (Icons.two_wheeler, 'Scooter', 'New', true),
      (Icons.local_taxi, 'Taxi', null, true),
      (Icons.restaurant, 'Food', 'Soon', false),
      (Icons.shopping_bag_outlined, 'Shop', 'Soon', false),
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Text('Services', style: text.headlineMedium!.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text(
            'Go anywhere, send anything.',
            style: text.bodySmall!.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.82,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final (icon, label, badge, enabled) in services)
                Pressable(
                  onTap: enabled ? () => _openSearch(context) : null,
                  child: Opacity(
                    opacity: enabled ? 1 : 0.55,
                    child: Column(
                      children: [
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: W.gray100,
                              borderRadius: BorderRadius.circular(W.rMd),
                            ),
                            child: Stack(
                              children: [
                                Center(child: Icon(icon, size: 30)),
                                if (badge != null)
                                  Positioned(
                                    top: 5,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: Tag(
                                        badge,
                                        color: W.white,
                                        bg: badge == 'Promo'
                                            ? W.green
                                            : (badge == 'New'
                                                ? W.blue
                                                : W.gray500),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: W.ink,
              borderRadius: BorderRadius.circular(W.rLg),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Reserve a ride in advance',
                        style: TextStyle(
                          color: W.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lock in your pickup time up to 30 days ahead — flight delays covered.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.event_available, color: W.white, size: 44),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
