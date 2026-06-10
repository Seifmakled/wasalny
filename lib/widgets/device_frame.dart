import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme.dart';
import 'map.dart';

/// On desktop-sized viewports, presents the app inside a phone-shaped frame
/// floating over an ambient city map. On phone-sized viewports (or short
/// windows) the app fills the screen as-is.
class DesktopShowcase extends StatelessWidget {
  const DesktopShowcase({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Generous gate: laptops with 125-150% display scaling report small
    // logical sizes, and they should still get the showcase.
    if (size.width < 880 || size.height < 560) return child;

    final showHero = size.width >= 1280;

    // Material ancestor gives the hero text a real DefaultTextStyle
    // (without it, Text falls back to the yellow-underline debug style).
    return Material(
      color: const Color(0xFFF2EFE8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Ambient city with traffic, dimmed so the phone stays the focus.
          const Opacity(
            opacity: 0.45,
            child: StylizedMap(seed: 12, ambientCarCount: 18),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 1.15,
                colors: [Color(0x00F2EFE8), Color(0xB3F2EFE8)],
              ),
            ),
          ),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showHero) ...[
                  const _HeroPanel(),
                  const SizedBox(width: 80),
                ],
                _PhoneFrame(child: child),
              ],
            ),
          ),
          const Positioned(
            right: 24,
            bottom: 16,
            child: IgnorePointer(
              child: Text(
                'github.com/Seifmakled/wasalny',
                style: TextStyle(
                  color: W.gray500,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Wasalny',
            style: text.displaySmall!.copyWith(fontSize: 66, height: 1),
          ),
          const SizedBox(height: 10),
          Text(
            'Your city, one tap away.',
            style: text.titleLarge!.copyWith(fontSize: 21, color: W.gray700),
          ),
          const SizedBox(height: 32),
          const _FeatureRow(
            icon: Icons.route,
            label: 'Order a ride and watch the driver actually drive it',
          ),
          const _FeatureRow(
            icon: Icons.map_outlined,
            label: 'Custom vector map engine — zero API keys',
          ),
          const _FeatureRow(
            icon: Icons.flutter_dash,
            label: 'One Flutter codebase: web, Android, Windows',
          ),
          const SizedBox(height: 32),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: W.ink,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: W.white, size: 18),
                  SizedBox(width: 9),
                  Text(
                    'This phone is live — try it',
                    style: TextStyle(
                      color: W.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: W.white,
              shape: BoxShape.circle,
              boxShadow: W.cardShadow,
            ),
            child: Icon(icon, size: 19, color: W.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: W.gray900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.child});

  final Widget child;

  // Logical screen of the framed phone (large-flagship proportions).
  static const double screenW = 430;
  static const double screenH = 932;
  static const double bezel = 10;
  static const double shell = 3;

  @override
  Widget build(BuildContext context) {
    const designW = screenW + 2 * (bezel + shell);
    const designH = screenH + 2 * (bezel + shell);
    final avail = MediaQuery.sizeOf(context).height - 72;
    final scale = (avail / designH).clamp(0.3, 1.0);

    final mq = MediaQuery.of(context);

    return SizedBox(
      width: designW * scale,
      height: designH * scale,
      child: FittedBox(
        child: SizedBox(
          width: designW,
          height: designH,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Side buttons (action, volume up/down, power).
              const Positioned(left: -2.5, top: 200, child: _SideKey(36)),
              const Positioned(left: -2.5, top: 262, child: _SideKey(62)),
              const Positioned(left: -2.5, top: 338, child: _SideKey(62)),
              const Positioned(right: -2.5, top: 296, child: _SideKey(96)),

              // Cosmic-orange shell → black bezel → screen.
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(62),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF49D55),
                      Color(0xFFD2752E),
                      Color(0xFFB85E1E)
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF7A3D0E).withValues(alpha: 0.38),
                      blurRadius: 70,
                      offset: const Offset(0, 34),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(shell),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(59),
                  ),
                  padding: const EdgeInsets.all(bezel),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(49),
                    child: SizedBox(
                      width: screenW,
                      height: screenH,
                      child: Stack(
                        children: [
                          MediaQuery(
                            data: mq.copyWith(
                              size: const Size(screenW, screenH),
                              padding:
                                  const EdgeInsets.only(top: 62, bottom: 24),
                              viewPadding:
                                  const EdgeInsets.only(top: 62, bottom: 24),
                              viewInsets: EdgeInsets.zero,
                            ),
                            child: child,
                          ),
                          const Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(child: _StatusBar()),
                          ),
                          // Dynamic island.
                          Positioned(
                            top: 12,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 126,
                                  height: 37,
                                  decoration: BoxDecoration(
                                    color: Colors.black,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Home indicator.
                          Positioned(
                            bottom: 9,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Center(
                                child: Container(
                                  width: 150,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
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
        ),
      ),
    );
  }
}

class _SideKey extends StatelessWidget {
  const _SideKey(this.height);

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFC4651F),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 21, 40, 0),
      child: Row(
        children: [
          Text(
            '9:41',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: W.ink,
              letterSpacing: -0.4,
            ),
          ),
          const Spacer(),
          const _SignalBars(),
          const SizedBox(width: 7),
          const Icon(Icons.wifi, size: 17, color: W.ink),
          const SizedBox(width: 7),
          const _Battery(),
        ],
      ),
    );
  }
}

/// Four ascending bars, the way phones draw cellular strength.
class _SignalBars extends StatelessWidget {
  const _SignalBars();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final h in const [4.5, 7.0, 9.5, 12.0])
          Container(
            margin: const EdgeInsets.only(left: 1.6),
            width: 3.4,
            height: h,
            decoration: BoxDecoration(
              color: W.ink,
              borderRadius: BorderRadius.circular(1.2),
            ),
          ),
      ],
    );
  }
}

/// Horizontal battery pill with charge fill and terminal nub.
class _Battery extends StatelessWidget {
  const _Battery();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 13,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            border: Border.all(color: W.ink.withValues(alpha: 0.4)),
            borderRadius: BorderRadius.circular(4.2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: 0.88,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: W.ink,
                borderRadius: BorderRadius.circular(2.2),
              ),
            ),
          ),
        ),
        const SizedBox(width: 1),
        Container(
          width: 1.6,
          height: 4.4,
          decoration: BoxDecoration(
            color: W.ink.withValues(alpha: 0.4),
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(2),
            ),
          ),
        ),
      ],
    );
  }
}
