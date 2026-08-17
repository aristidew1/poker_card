import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:poker_card/main.dart';

void main() {
  testWidgets("l'accueil ne déborde pas sur un écran Samsung étroit", (
    tester,
  ) async {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = const Size(1080, 2100);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const LocalPokerApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('CRÉER UNE PARTIE'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });
}
