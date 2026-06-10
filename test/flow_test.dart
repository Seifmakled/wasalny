import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wasalny/main.dart';

Future<void> hoverOver(WidgetTester tester, TestGesture mouse, Finder finder) async {
  await mouse.moveTo(tester.getCenter(finder));
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  testWidgets('mouse hover across home screen does not throw', (tester) async {
    await tester.pumpWidget(const WasalnyApp());
    await tester.pump(const Duration(milliseconds: 300));

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await hoverOver(tester, mouse, find.text('Where to?'));
    await hoverOver(tester, mouse, find.text('Reserve'));
    await hoverOver(tester, mouse, find.text('Wasalny One'));
    await hoverOver(tester, mouse, find.text('Activity'));
    await hoverOver(tester, mouse, find.text('Account'));
    // Let animating frames run with the mouse parked over the UI.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 32));
    }
  });

  testWidgets('full ride flow: search -> select -> trip -> rating', (tester) async {
    await tester.pumpWidget(const WasalnyApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Home -> Search.
    await tester.tap(find.text('Where to?'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Pick a destination.
    await tester.tap(find.text('Zamalek'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Ride selection.
    expect(find.text('Choose a trip'), findsOneWidget);
    await tester.tap(find.text('Comfort'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Choose Comfort'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // Trip: finding -> arriving -> on trip -> arrived.
    expect(find.text('Connecting you to a driver'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // driver matched
    expect(find.textContaining('on the way'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // trip starts
    await tester.pump(const Duration(seconds: 15)); // car reaches destination
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text("You've arrived"), findsOneWidget);

    // Rate and finish.
    await tester.tap(find.byTooltip('5 stars'));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Where to?'), findsOneWidget);
  });

  testWidgets('desktop showcase frames the app and stays interactive',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const WasalnyApp());
    await tester.pump(const Duration(milliseconds: 300));

    // Hero panel renders next to the phone frame.
    expect(find.text('Your city, one tap away.'), findsOneWidget);

    // The app inside the frame still responds to taps.
    await tester.tap(find.text('Where to?'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Pickup now'), findsOneWidget);
  });

  testWidgets('bottom nav switches tabs', (tester) async {
    await tester.pumpWidget(const WasalnyApp());
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.text('Services'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Go anywhere, send anything.'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Past'), findsOneWidget);

    await tester.tap(find.text('Account'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('John Doe'), findsOneWidget);
  });
}
