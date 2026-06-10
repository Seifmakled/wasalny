import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';
import '../widgets/map.dart';
import '../widgets/ui.dart';
import 'ride_select_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, anim, __) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: anim.drive(
              Tween(begin: const Offset(0, 0.04), end: Offset.zero)
                  .chain(CurveTween(curve: Curves.easeOutCubic)),
            ),
            child: const SearchScreen(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Text(
                  'Wasalny',
                  style: text.headlineMedium!.copyWith(fontSize: 26),
                ),
                const Spacer(),
                _NotificationBell(onTap: () {}),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // "Where to?" search pill.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Pressable(
              onTap: () => _openSearch(context),
              child: Container(
                height: 58,
                padding: const EdgeInsets.only(left: 18, right: 8),
                decoration: BoxDecoration(
                  color: W.gray100,
                  borderRadius: BorderRadius.circular(29),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Where to?',
                      style: text.titleMedium!.copyWith(fontSize: 17),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: const BoxDecoration(
                        color: W.white,
                        shape: BoxShape.rectangle,
                        borderRadius: BorderRadius.all(Radius.circular(21)),
                        boxShadow: [
                          BoxShadow(color: Color(0x14000000), blurRadius: 6),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.schedule, size: 17),
                          const SizedBox(width: 6),
                          Text(
                            'Now',
                            style: text.labelLarge!.copyWith(fontSize: 14),
                          ),
                          const Icon(Icons.keyboard_arrow_down, size: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Recent destinations.
          for (final place in kRecentPlaces.take(2))
            PlaceRow(
              icon: place.icon,
              title: place.name,
              subtitle: place.address,
              trailing: const Icon(Icons.chevron_right, color: W.gray400),
              onTap: () => RideSelectScreen.open(context, place),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 24),
          ),

          // Suggestions.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: 'Suggestions', onSeeAll: () {}),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _SuggestionTile(
                  label: 'Ride',
                  icon: Icons.directions_car_filled,
                  badge: 'Promo',
                  onTap: () => _openSearch(context),
                ),
                const SizedBox(width: 10),
                _SuggestionTile(
                  label: 'Reserve',
                  icon: Icons.event_available,
                  onTap: () => _openSearch(context),
                ),
                const SizedBox(width: 10),
                _SuggestionTile(
                  label: 'Intercity',
                  icon: Icons.alt_route,
                  onTap: () => _openSearch(context),
                ),
                const SizedBox(width: 10),
                _SuggestionTile(
                  label: 'Courier',
                  icon: Icons.inventory_2_outlined,
                  onTap: () => _openSearch(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Promo banners.
          SizedBox(
            height: 148,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _PromoBanner(
                  dark: true,
                  title: 'Wasalny One',
                  subtitle: '5% credit back on every ride.\nFirst month free.',
                  cta: 'Try free',
                  icon: Icons.workspace_premium,
                  onTap: () {},
                ),
                const SizedBox(width: 12),
                _PromoBanner(
                  dark: false,
                  title: '20% off airport trips',
                  subtitle: 'Use code WASALNY20 before\nJune 30.',
                  cta: 'Book now',
                  icon: Icons.flight_takeoff,
                  onTap: () => _openSearch(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Map teaser.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SectionHeader(title: 'Around you', onSeeAll: null),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Pressable(
              onTap: () => _openSearch(context),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(W.rLg),
                child: SizedBox(
                  height: 170,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const StylizedMap(seed: 4),
                      Align(
                        alignment: Alignment.bottomLeft,
                        child: Container(
                          margin: const EdgeInsets.all(12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: W.white,
                            borderRadius: BorderRadius.circular(W.rSm),
                            boxShadow: W.floatShadow,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.near_me, size: 17),
                              const SizedBox(width: 8),
                              Text(
                                'Set pickup spot',
                                style: text.labelLarge!.copyWith(fontSize: 14),
                              ),
                            ],
                          ),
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
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: W.gray100,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: const SizedBox(
              width: 42,
              height: 42,
              child: Icon(Icons.notifications_none, size: 22),
            ),
          ),
        ),
        Positioned(
          right: 2,
          top: 2,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: W.red,
              shape: BoxShape.circle,
              border: Border.all(color: W.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.label,
    required this.icon,
    required this.onTap,
    this.badge,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        onTap: onTap,
        child: Container(
          height: 88,
          decoration: BoxDecoration(
            color: W.gray100,
            borderRadius: BorderRadius.circular(W.rMd),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 28),
                    const SizedBox(height: 8),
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
              if (badge != null)
                Positioned(
                  top: 6,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Tag(badge!, color: W.white, bg: W.green),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({
    required this.dark,
    required this.title,
    required this.subtitle,
    required this.cta,
    required this.icon,
    required this.onTap,
  });

  final bool dark;
  final String title;
  final String subtitle;
  final String cta;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? W.white : W.ink;
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: dark ? W.ink : W.gray100,
          borderRadius: BorderRadius.circular(W.rLg),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: fg,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg.withValues(alpha: 0.75),
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: dark ? W.white : W.ink,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      cta,
                      style: TextStyle(
                        color: dark ? W.ink : W.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Icon(icon, size: 46, color: fg.withValues(alpha: 0.9)),
          ],
        ),
      ),
    );
  }
}
