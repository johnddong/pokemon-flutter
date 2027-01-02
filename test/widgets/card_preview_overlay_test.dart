import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card_list_item.dart';
import 'package:pokemon/models/series_list_item.dart';
import 'package:pokemon/widgets/card_preview_overlay.dart';

import '../helpers/fake_tcgdex_http.dart';

final _series = SeriesListItem(id: 'sv', name: 'Scarlet & Violet');

final _pikachu = CardListItem(
  id: 'svp-101',
  localId: '101',
  name: 'Pikachu',
  image: 'https://assets.tcgdex.net/en/sv/svp/101',
);

final _oddish = CardListItem(id: 'svp-102', localId: '102', name: 'Oddish');

Future<void> _openPreview(
  WidgetTester tester, {
  required List<CardListItem> cards,
  int initialIndex = 0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          return TextButton(
            onPressed: () {
              showCardPreview(
                context: context,
                cards: cards,
                initialIndex: initialIndex,
                series: _series,
              );
            },
            child: const Text('open'),
          );
        },
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  HttpOverrides? previousOverrides;

  setUp(() {
    previousOverrides = HttpOverrides.current;
    HttpOverrides.global = FakeTcgdexHttpOverrides(const {});
  });

  tearDown(() {
    HttpOverrides.global = previousOverrides;
  });

  testWidgets('shows the high-res image and caption for a card with art', (
    tester,
  ) async {
    await _openPreview(tester, cards: [_pikachu, _oddish]);

    expect(find.text('Pikachu'), findsOneWidget);
    expect(find.text('101/2'), findsOneWidget);
    expect(find.text('No preview image'), findsNothing);

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      'https://assets.tcgdex.net/en/sv/svp/101/high.webp',
    );
  });

  testWidgets('shows the empty placeholder when the opened card has no image', (
    tester,
  ) async {
    await _openPreview(tester, cards: [_oddish, _pikachu]);

    expect(find.text('Oddish'), findsWidgets);
    expect(find.text('102/2'), findsOneWidget);
    expect(find.text('No preview image'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('shows the empty placeholder after swiping to a card with no image', (
    tester,
  ) async {
    await _openPreview(tester, cards: [_pikachu, _oddish]);

    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Oddish'), findsWidgets);
    expect(find.text('102/2'), findsOneWidget);
    expect(find.text('No preview image'), findsOneWidget);
  });

  testWidgets('closes the preview from the close button', (tester) async {
    await _openPreview(tester, cards: [_pikachu]);

    expect(find.byIcon(Icons.close), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byIcon(Icons.close), findsNothing);
    expect(find.text('open'), findsOneWidget);
  });
}
