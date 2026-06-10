import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../theme.dart';
import '../widgets/ui.dart';
import 'ride_select_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _destController = TextEditingController();
  final _destFocus = FocusNode();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _destController.addListener(
      () => setState(() => _query = _destController.text.trim()),
    );
    // Focus the destination field as soon as the screen settles.
    WidgetsBinding.instance.addPostFrameCallback((_) => _destFocus.requestFocus());
  }

  @override
  void dispose() {
    _destController.dispose();
    _destFocus.dispose();
    super.dispose();
  }

  List<Place> get _results {
    if (_query.isEmpty) return kSearchPlaces;
    final q = _query.toLowerCase();
    return kSearchPlaces
        .where(
          (p) =>
              p.name.toLowerCase().contains(q) ||
              p.address.toLowerCase().contains(q),
        )
        .toList();
  }

  void _select(Place place) => RideSelectScreen.open(context, place);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: back + ride config chips.
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, size: 26),
                    tooltip: 'Back',
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _ConfigChip(icon: Icons.person, label: 'For me'),
                          SizedBox(width: 8),
                          _ConfigChip(icon: Icons.schedule, label: 'Pickup now'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pickup + destination fields with connector rail.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
              child: Row(
                children: [
                  const _ConnectorRail(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      children: [
                        Container(
                          height: 46,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          alignment: Alignment.centerLeft,
                          decoration: BoxDecoration(
                            color: W.gray100,
                            borderRadius: BorderRadius.circular(W.rSm),
                          ),
                          child: const Text(
                            'Current location',
                            style: TextStyle(
                              color: W.blue,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: W.gray100,
                            borderRadius: BorderRadius.circular(W.rSm),
                            border: Border.all(color: W.ink, width: 1.5),
                          ),
                          child: TextField(
                            controller: _destController,
                            focusNode: _destFocus,
                            textInputAction: TextInputAction.search,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Where to?',
                              hintStyle: const TextStyle(
                                color: W.gray500,
                                fontWeight: FontWeight.w500,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      onPressed: _destController.clear,
                                      tooltip: 'Clear',
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Material(
                    color: W.gray100,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {},
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Icon(Icons.add, size: 22),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Results.
            Expanded(
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  for (final place in _results)
                    PlaceRow(
                      icon: place.isSaved
                          ? place.icon
                          : (place.icon == Icons.history
                              ? Icons.history
                              : Icons.location_on_outlined),
                      title: place.name,
                      subtitle: place.address,
                      trailing: Text(
                        '${place.distanceKm.toStringAsFixed(1)} km',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      onTap: () => _select(place),
                    ),
                  if (_results.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        children: [
                          const Icon(Icons.search_off,
                              size: 40, color: W.gray400),
                          const SizedBox(height: 12),
                          Text(
                            'No places match "$_query"',
                            style: Theme.of(context).textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try a landmark, street, or district name.',
                            style: TextStyle(color: W.gray500, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 16),
                  PlaceRow(
                    icon: Icons.place_outlined,
                    title: 'Set location on map',
                    onTap: () => _select(kSearchPlaces.last),
                  ),
                  PlaceRow(
                    icon: Icons.star_border,
                    title: 'Saved places',
                    trailing: const Icon(Icons.chevron_right, color: W.gray400),
                    onTap: () {},
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfigChip extends StatelessWidget {
  const _ConfigChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: W.gray100,
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const Icon(Icons.keyboard_arrow_down, size: 16),
        ],
      ),
    );
  }
}

/// The dot–line–square rail connecting pickup and destination fields.
class _ConnectorRail extends StatelessWidget {
  const _ConnectorRail();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(
            color: W.ink,
            shape: BoxShape.circle,
          ),
        ),
        Container(width: 1.5, height: 38, color: W.gray300),
        Container(width: 9, height: 9, color: W.ink),
      ],
    );
  }
}
