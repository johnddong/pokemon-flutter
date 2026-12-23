import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pokemon/models/card_list_item.dart';
import 'package:pokemon/widgets/card_preview_overlay.dart';

import '../helpers/fake_tcgdex_http.dart';

final _pikachu = CardListItem(
  id: 'svp-101',
  localId: '101',
  name: 'Pikachu',
  image: 'https://assets.tcgdex.net/en/sv/svp/101',
);

Future<void> _openPreview(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) {
          return TextButton(
            onPressed: () {
              showCardPreview(
                context: context,
                cards: [_pikachu],
                initialIndex: 0,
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

Future<void> _pinchOpen(WidgetTester tester) async {
  final center = tester.getCenter(find.byType(InteractiveViewer));
  final first = await tester.startGesture(center + const Offset(-20, 0));
  final second = await tester.startGesture(center + const Offset(20, 0));
  await first.moveBy(const Offset(-40, 0));
  await second.moveBy(const Offset(40, 0));
  await tester.pump();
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

  testWidgets('pinch actually zooms the preview', (tester) async {
    await _openPreview(tester);
    await _pinchOpen(tester);

    final viewer = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final scale = viewer.transformationController!.value.getMaxScaleOnAxis();
    // ignore: avoid_print
    print('scale after pinch: $scale');
    expect(scale, greaterThan(1.01));
  });

  testWidgets('late interaction callback after close throws', (tester) async {
    await _openPreview(tester);
    await _pinchOpen(tester);

    final viewer = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final onUpdate = viewer.onInteractionUpdate;
    final onEnd = viewer.onInteractionEnd;
    expect(onUpdate, isNotNull);
    expect(onEnd, isNotNull);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(InteractiveViewer), findsNothing);

    Object? updateError;
    Object? endError;
    try {
      onUpdate!(ScaleUpdateDetails());
    } catch (error) {
      updateError = error;
    }
    try {
      onEnd!(ScaleEndDetails());
    } catch (error) {
      endError = error;
    }

    // ignore: avoid_print
    print('updateError: $updateError');
    // ignore: avoid_print
    print('endError: $endError');
  });

  testWidgets('removeRoute during pinch', (tester) async {
    await _openPreview(tester);
    await _pinchOpen(tester);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.removeRoute(ModalRoute.of(tester.element(find.byType(InteractiveViewer)))!);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(tester.takeException(), isNull);
  });

  testWidgets('pop then unmount before pointer cancel flush', (tester) async {
    await _openPreview(tester);
    await _pinchOpen(tester);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.idle();
    await tester.pump();

    // ignore: avoid_print
    print('exception after pop/unmount: ${tester.takeException()}');
  });

  testWidgets('close during pinch and inspect exception', (tester) async {
    await _openPreview(tester);

    final center = tester.getCenter(find.byType(InteractiveViewer));
    final first = await tester.startGesture(center + const Offset(-20, 0));
    final second = await tester.startGesture(center + const Offset(20, 0));
    await first.moveBy(const Offset(-40, 0));
    await second.moveBy(const Offset(40, 0));
    await tester.pump();

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();
    await first.moveBy(const Offset(-5, 0));
    await second.moveBy(const Offset(5, 0));
    await tester.pump(const Duration(milliseconds: 300));
    await first.up();
    await second.up();
    await tester.pump();

    // ignore: avoid_print
    print('close during pinch exception: ${tester.takeException()}');
    expect(find.text('open'), findsOneWidget);
  });
}
