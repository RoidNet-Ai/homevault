import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:homevault/app.dart';
import 'package:homevault/data/store.dart';
import 'package:homevault/ui/library_page.dart';

/// A chapter title cut mid-word in the app bar is the first thing a reader sees
/// and the last thing anyone checks: "What an insurer actually asks for" was
/// drawn as "What an insurer actually asks f..." at 390dp, because the bar held
/// one line at the default title size.
///
/// This holds the bar to the shape that fixes it - two lines, in a bar tall
/// enough for them - and does not measure pixels: the test font draws every
/// glyph as a square of the font size, so a title measured in it looks far wider
/// than it does on a phone and would fail on any string. A pixel assertion here
/// would be a test of the test font, so do not add one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a long chapter title gets a second line, not an ellipsis',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 300));

    final chapter = controller.content.chapters.firstWhere((c) => c.id == 'insurer');
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (_) => ChapterPage(chapter: chapter)),
        );
    await tester.pumpAndSettle();

    final bar = tester.widget<AppBar>(find.byType(AppBar));
    final title = tester.widget<Text>(find.descendant(
        of: find.byType(AppBar), matching: find.text(chapter.titleEn)));
    expect(title.maxLines, 2,
        reason: 'one line is what cut the title mid-word');
    expect(title.overflow, TextOverflow.ellipsis);
    final style = title.style!;
    expect(bar.toolbarHeight! >= (style.fontSize! * (style.height ?? 1.2)) * 2,
        isTrue,
        reason: 'the bar is not tall enough for the two lines it now allows');
    expect(tester.takeException(), isNull);
  });
}
