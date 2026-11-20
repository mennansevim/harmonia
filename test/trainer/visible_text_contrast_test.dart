import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/tour_fonts.dart';
import '../support/visible_text_contrast.dart';

void main() {
  setUpAll(loadTourFonts);
  const faint = Color(0xFFE6E8EF);

  Widget page(List<Widget> children) => MaterialApp(
    theme: ThemeData(fontFamily: 'Manrope'),
    home: Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SizedBox(height: 120, child: ListView(children: children)),
          const Expanded(child: SizedBox()),
        ],
      ),
    ),
  );

  testWidgets('fully visible faint text still fails', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      page([
        const Text('Soluk metin', style: TextStyle(color: faint, fontSize: 20)),
      ]),
    );
    final e = await const VisibleTextContrastGuideline().evaluate(tester);
    expect(e.passed, isFalse);
    handle.dispose();
  });

  testWidgets('text cut by the viewport edge is skipped', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      page([
        const SizedBox(height: 90),
        const Text('Kesik metin', style: TextStyle(color: faint, fontSize: 40)),
      ]),
    );
    expect(
      (await textContrastGuideline.evaluate(tester)).passed,
      isFalse,
      reason: 'the stock guideline measures the cut line',
    );
    final e = await const VisibleTextContrastGuideline().evaluate(tester);
    expect(e.passed, isTrue);
    handle.dispose();
  });

  // The app's shape: a list in the body, a tab bar with a light top border
  // in bottomNavigationBar, so the list's viewport ends where the bar starts.
  Widget tabbed(double gap, Color color) => MaterialApp(
    theme: ThemeData(fontFamily: 'Manrope'),
    home: Scaffold(
      backgroundColor: const Color(0xFF0E1B33),
      body: ListView(
        children: [
          SizedBox(height: 844 - 80 - 23 - gap),
          SizedBox(
            height: 23,
            child: Text('Başlık', style: TextStyle(color: color, fontSize: 16)),
          ),
          const SizedBox(height: 400),
        ],
      ),
      bottomNavigationBar: Container(
        height: 80,
        decoration: const BoxDecoration(
          color: Color(0xFF0E1B33),
          border: Border(top: BorderSide(color: Color(0xFF2A4470))),
        ),
      ),
    ),
  );

  testWidgets('faint text away from the tab bar still fails', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(tabbed(200, const Color(0xFF243656)));
    final e = await const VisibleTextContrastGuideline().evaluate(tester);
    expect(e.passed, isFalse);
    handle.dispose();
  });

  testWidgets('clear text flush above the tab bar passes', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(tabbed(0, const Color(0xFFF4F7FF)));
    final e = await const VisibleTextContrastGuideline().evaluate(tester);
    expect(e.passed, isTrue, reason: e.reason);
    handle.dispose();
  });
}
