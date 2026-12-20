import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:homevault/app.dart';
import 'package:homevault/data/store.dart';
import 'package:homevault/ui/signature_page.dart';

/// The payout row was a label and a value side by side with the value unsized,
/// so "tick what was lost" ran into "Expected payout" in English. Sized, it then
/// lost its column at a large text scale and wrapped one or two letters per line
/// - tic / k w / ha - which a real capture at 320dp showed. This holds the row to
/// a readable measure at the small width and the large scale, and holds the
/// excess hint to wrapping rather than truncating to "See yo…".
///
/// Nothing here measures pixels against a font: the test font draws every glyph
/// as a square, so only the shape of the layout is asserted - how many lines, and
/// whether a line kept a usable width.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the payout hint keeps a readable measure at 320dp and 1.3',
      (tester) async {
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    final s = controller.strings;
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (_) => const ClaimPage()),
        );
    await tester.pumpAndSettle();

    // The payout row sits below the first screen at this width, and a lazy list
    // does not build what it has not reached.
    await tester.dragUntilVisible(find.text(s.t('expectedPayout')),
        find.byType(ListView).first, const Offset(0, -180));
    await tester.pumpAndSettle();

    final hintText = s.t('payoutWaiting');
    final hint = tester.renderObject<RenderParagraph>(find.text(hintText));
    // One box per line: the boxes of a selection over the whole string, grouped
    // by their top edge.
    final boxes = hint.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: hintText.length));
    final byLine = <double, double>{};
    for (final b in boxes) {
      byLine[b.top] = (byLine[b.top] ?? 0) + b.right - b.left;
    }
    final lines = byLine.length;
    expect(lines <= 3, isTrue,
        reason: 'the hint took $lines lines: it has lost its column');
    final narrowest = byLine.values.reduce((a, b) => a < b ? a : b);
    expect(narrowest > 40, isTrue,
        reason: 'the narrowest hint line is ${narrowest}px wide, which is a '
            'column of one or two letters, not words');

    final helper = tester.renderObject<RenderParagraph>(find.text(s.t('excessHint')));
    expect(helper.didExceedMaxLines, isFalse,
        reason: 'the excess hint is truncated instead of wrapped');
    expect(tester.takeException(), isNull);
  });
}
