import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resonia/trainer/ui/arc_picker.dart';
import 'package:resonia/trainer/ui/kit.dart';

// ONBOARD-ARC-01: the arc wheel snaps a drag to a row and picks a tapped
// row; the middle row is the choice.
void main() {
  Widget host(int selected, ValueChanged<int> onChanged) => MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: 360,
          child: ArcPicker(
            items: [
              for (final m in const [3, 5, 10, 15, 20])
                (key: Key('m_$m'), label: '$m dk', icon: Ic.timer),
            ],
            selected: selected,
            onChanged: onChanged,
          ),
        ),
      ),
    ),
  );

  testWidgets('a drag of one row moves the choice by one', (tester) async {
    var picked = 2;
    await tester.pumpWidget(host(picked, (i) => picked = i));
    await tester.drag(find.byKey(const Key('m_10')), const Offset(0, -64));
    await tester.pumpAndSettle();
    expect(picked, 3);
  });

  testWidgets('a tap on a row picks it', (tester) async {
    var picked = 2;
    await tester.pumpWidget(host(picked, (i) => picked = i));
    await tester.tap(find.byKey(const Key('m_3')));
    await tester.pumpAndSettle();
    expect(picked, 0);
    final rows = tester.getSemantics(find.byKey(const Key('m_3')));
    expect(rows.label, '3 dk');
  });
}
