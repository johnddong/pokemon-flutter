import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/screens/series_screen.dart';

import '../helpers/fake_tcgdex_http.dart';

Future<void> _pumpSeriesScreen(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: SeriesScreen(
        series: SeriesListItem(id: 'sv', name: 'Scarlet & Violet'),
      ),
    ),
  );
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (find.text('Pikachu').evaluate().isNotEmpty) return;
  }
}

void main() {
  HttpOverrides? previousOverrides;

  setUp(() {
    previousOverrides = HttpOverrides.current;
    HttpOverrides.global = FakeTcgdexHttpOverrides(mixedImageSetRoutes());
  });

  tearDown(() {
    HttpOverrides.global = previousOverrides;
  });

  testWidgets('shows the expand icon only on cards with an image', (
    tester,
  ) async {
    await _pumpSeriesScreen(tester);

    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('Oddish'), findsWidgets);
    expect(find.byIcon(Icons.open_in_full), findsOneWidget);
    expect(find.byTooltip('Preview card'), findsOneWidget);
  });

  testWidgets('opens the preview from the expand icon', (tester) async {
    await _pumpSeriesScreen(tester);

    await tester.tap(find.byTooltip('Preview card'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('101/2'), findsNWidgets(2));
    expect(find.text('No preview image'), findsNothing);
  });

  testWidgets('opens the preview from a long press on a card with an image', (
    tester,
  ) async {
    await _pumpSeriesScreen(tester);

    await tester.longPress(find.text('Pikachu'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.text('101/2'), findsNWidgets(2));
  });

  testWidgets('does not open the preview from a long press on a card with no image', (
    tester,
  ) async {
    await _pumpSeriesScreen(tester);

    await tester.longPress(find.text('Oddish').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.text('No preview image'), findsNothing);
  });
}
