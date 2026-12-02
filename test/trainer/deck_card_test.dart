import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/kit.dart';

Widget _host(Widget child, {bool reduceMotion = false}) => MaterialApp(
  theme: trainerTheme(),
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: reduceMotion),
    child: Scaffold(
      body: Center(child: SizedBox(width: 300, child: child)),
    ),
  ),
);

/// Where the card face is drawn, relative to the card's own layout box.
/// Measured on screen (transforms included), not read from a widget field.
double _cardTop(WidgetTester tester) {
  final face = find
      .descendant(
        of: find.byType(DeckCard),
        matching: find.byType(AnimatedContainer),
      )
      .first;
  return tester.getTopLeft(face).dy -
      tester.getTopLeft(find.byType(DeckCard)).dy;
}

void main() {
  testWidgets('a pressed deck card sinks onto its shadow and comes back', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(DeckCard(onTap: () => taps++, child: const Text('Nota'))),
    );
    final size = tester.getSize(find.byType(DeckCard));
    expect(_cardTop(tester), 0);

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Nota')),
    );
    await tester.pumpAndSettle();
    expect(_cardTop(tester), DeckCard.depth);
    // The card moves inside its own box; the layout around it stays put.
    expect(tester.getSize(find.byType(DeckCard)), size);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(_cardTop(tester), 0);
    expect(taps, 1);
  });

  testWidgets('a deck card without an action does not sink or announce a '
      'button', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(const DeckCard(onTap: null, child: Text('Kilitli'))),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Kilitli')),
    );
    await tester.pumpAndSettle();
    expect(_cardTop(tester), 0);
    await gesture.up();
    expect(
      tester.getSemantics(find.text('Kilitli')),
      isNot(isSemantics(isButton: true)),
    );
    semantics.dispose();
  });

  testWidgets('VoiceOver reads a deck card as one button with its text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(DeckCard(onTap: () {}, child: const Text('Nota'))),
    );
    final node = tester.getSemantics(find.text('Nota'));
    expect(
      node,
      isSemantics(label: 'Nota', isButton: true, hasTapAction: true),
    );
    semantics.dispose();
  });

  testWidgets('a button inside a deck card stays its own node', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        DeckCard(
          onTap: () {},
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Ders'),
              BigButton(
                key: const Key('inner'),
                label: 'Başla',
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byKey(const Key('inner'))),
      isSemantics(label: 'Başla', isButton: true, hasTapAction: true),
    );
    expect(tester.getSemantics(find.text('Ders')).label, 'Ders');
    semantics.dispose();
  });

  testWidgets('a tappable AppCard is a deck card unless kept flat', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppCard(onTap: () {}, child: const Text('Basılır')),
            AppCard(lift: false, onTap: () {}, child: const Text('Seçim')),
            const AppCard(child: Text('Durum')),
          ],
        ),
      ),
    );
    expect(
      find.ancestor(of: find.text('Basılır'), matching: find.byType(DeckCard)),
      findsOneWidget,
    );
    for (final label in ['Seçim', 'Durum']) {
      expect(
        find.ancestor(of: find.text(label), matching: find.byType(DeckCard)),
        findsNothing,
        reason: label,
      );
    }
  });

  testWidgets('with reduced motion the press needs no animation frames', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        DeckCard(onTap: () {}, child: const Text('Akor')),
        reduceMotion: true,
      ),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Akor')),
    );
    await tester.pump();
    expect(_cardTop(tester), DeckCard.depth);
    await gesture.up();
    await tester.pump();
    expect(_cardTop(tester), 0);
  });

  test('note colours: seven, one per natural note, none reused', () {
    expect(TC.notes, hasLength(7));
    expect(TC.notes.toSet(), hasLength(7));
    // Do shares coral with "wrong" and Mi the success fill
    // (docs/DESIGN_LANGUAGE.md §7): notes stay off quiz screens. The text
    // colours of right and wrong are never note colours.
    expect(TC.notes, isNot(contains(TC.green)));
    expect(TC.notes, isNot(contains(TC.red)));
  });
}
