import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every node that says it is a button must also carry a tap action,
/// unless it says it is disabled. A `Semantics(button: true,
/// excludeSemantics: true)` around an InkWell drops the InkWell's tap, and
/// a screen reader's double tap then does nothing (dogfood 2026-12-07).
class ActionableButtonGuideline extends AccessibilityGuideline {
  const ActionableButtonGuideline();

  @override
  String get description => 'Buttons carry a tap action';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root == null) continue;
      void visit(SemanticsNode node) {
        final d = node.getSemanticsData();
        final flags = d.flagsCollection;
        final disabled = flags.isEnabled == Tristate.isFalse;
        if (flags.isButton && !disabled && !d.hasAction(SemanticsAction.tap)) {
          final name = d.label.isEmpty ? d.tooltip : d.label;
          result += Evaluation.fail(
            'button without a tap action: "${name.replaceAll('\n', ' ')}"\n',
          );
        }
        node.visitChildren((c) {
          visit(c);
          return true;
        });
      }

      visit(root);
    }
    return result;
  }
}
