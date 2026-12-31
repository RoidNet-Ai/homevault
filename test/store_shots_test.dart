// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: nothing is
// compared by the suite, nothing is painted into the image.
//
//   flutter test test/store_shots_test.dart
//
// Records are seeded through the same prefs keys the app reads, so every screen
// shows a house that has been inventoried rather than an empty app. The fonts
// come from store/fonts, because this app ships no font assets and a widget
// test draws boxes without them.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:homevault/app.dart';
import 'package:homevault/core/theme.dart';
import 'package:homevault/data/store.dart';
import 'package:homevault/ui/library_page.dart';
import 'package:homevault/ui/record_editor.dart';
import 'package:homevault/ui/signature_page.dart';
import 'package:homevault/ui/profile_page.dart';
import 'package:homevault/ui/settings_page.dart';

import 'package:clock/clock.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {dynamic skip, Timeout? timeout, List<String>? tags}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      skip: skip, timeout: timeout, tags: tags);
}

/// A house, not a demo: fourteen things across six rooms, every field the app
/// asks for answered, values that add up to what a home is actually worth.
const _recordsEn = <Map<String, dynamic>>[
  {
    'item': 'Sofa, three seats', 'room': 'living', 'category': 'furniture',
    'value': 2400, 'purchased': '2022-04-16', 'warranty': '2032-04-16',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Wool rug 200x300', 'room': 'living', 'category': 'furniture',
    'value': 850, 'purchased': '2021-11-02', 'warranty': '2031-11-02',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Television 55"', 'room': 'living', 'category': 'electronics',
    'value': 1600, 'purchased': '2023-06-10', 'warranty': '2028-06-10',
    'serial': 'KD-55X-77120', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Bed, queen', 'room': 'bedroom', 'category': 'furniture',
    'value': 1900, 'purchased': '2020-09-05', 'warranty': '2030-09-05',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Wardrobe, two doors', 'room': 'bedroom', 'category': 'furniture',
    'value': 1200, 'purchased': '2020-09-05', 'warranty': '2030-09-05',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Watch, steel bracelet', 'room': 'bedroom', 'category': 'jewelry',
    'value': 4800, 'purchased': '2024-02-14', 'warranty': '2029-02-14',
    'serial': 'AX-4471-88', 'barcode': '',
    'receipt': '', 'done': true,
    'note': 'Bought at Arden Hill Furnishings; serial is on the back of the case.',
  },
  {
    'item': 'Fridge, two door', 'room': 'kitchen', 'category': 'appliance',
    'value': 2100, 'purchased': '2023-01-20', 'warranty': '2033-01-20',
    'serial': 'RF-220-BX', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Oven, built in', 'room': 'kitchen', 'category': 'appliance',
    'value': 900, 'purchased': '2021-03-14', 'warranty': '2031-03-14',
    'serial': 'OV-6410', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Coffee machine', 'room': 'kitchen', 'category': 'appliance',
    'value': 600, 'purchased': '2024-07-01', 'warranty': '2027-07-01',
    'serial': 'CM-3300', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Laptop 14"', 'room': 'office', 'category': 'electronics',
    'value': 2700, 'purchased': '2025-02-11', 'warranty': '2028-02-11',
    'serial': 'MBP-14-X92', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Desk, oak', 'room': 'office', 'category': 'furniture',
    'value': 700, 'purchased': '2019-10-08', 'warranty': '2029-10-08',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Printer', 'room': 'office', 'category': 'electronics',
    'value': 350, 'purchased': '2022-08-19', 'warranty': '2027-08-19',
    'serial': 'PR-1180', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Washing machine', 'room': 'bath', 'category': 'appliance',
    'value': 1100, 'purchased': '2022-05-30', 'warranty': '2032-05-30',
    'serial': 'WM-9002', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'Two bicycles', 'room': 'storage', 'category': 'other',
    'value': 1400, 'purchased': '2023-04-22', 'warranty': '2028-04-22',
    'serial': 'BK-5591', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
];

const _recordsAr = <Map<String, dynamic>>[
  {
    'item': 'أريكة بثلاثة مقاعد', 'room': 'living', 'category': 'furniture',
    'value': 2400, 'purchased': '2022-04-16', 'warranty': '2032-04-16',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'سجادة صوف 200x300', 'room': 'living', 'category': 'furniture',
    'value': 850, 'purchased': '2021-11-02', 'warranty': '2031-11-02',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'تلفاز 55 بوصة', 'room': 'living', 'category': 'electronics',
    'value': 1600, 'purchased': '2023-06-10', 'warranty': '2028-06-10',
    'serial': 'KD-55X-77120', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'سرير مزدوج', 'room': 'bedroom', 'category': 'furniture',
    'value': 1900, 'purchased': '2020-09-05', 'warranty': '2030-09-05',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'خزانة ملابس ببابين', 'room': 'bedroom', 'category': 'furniture',
    'value': 1200, 'purchased': '2020-09-05', 'warranty': '2030-09-05',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'ساعة بسوار فولاذي', 'room': 'bedroom', 'category': 'jewelry',
    'value': 4800, 'purchased': '2024-02-14', 'warranty': '2029-02-14',
    'serial': 'AX-4471-88', 'barcode': '',
    'receipt': '', 'done': true,
    'note': 'اشتُريت من Arden Hill Furnishings، والرقم التسلسلي على ظهر العلبة.',
  },
  {
    'item': 'ثلاجة ببابين', 'room': 'kitchen', 'category': 'appliance',
    'value': 2100, 'purchased': '2023-01-20', 'warranty': '2033-01-20',
    'serial': 'RF-220-BX', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'فرن مبني', 'room': 'kitchen', 'category': 'appliance',
    'value': 900, 'purchased': '2021-03-14', 'warranty': '2031-03-14',
    'serial': 'OV-6410', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'آلة قهوة', 'room': 'kitchen', 'category': 'appliance',
    'value': 600, 'purchased': '2024-07-01', 'warranty': '2027-07-01',
    'serial': 'CM-3300', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'حاسوب محمول 14 بوصة', 'room': 'office', 'category': 'electronics',
    'value': 2700, 'purchased': '2025-02-11', 'warranty': '2028-02-11',
    'serial': 'MBP-14-X92', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'مكتب بلوط', 'room': 'office', 'category': 'furniture',
    'value': 700, 'purchased': '2019-10-08', 'warranty': '2029-10-08',
    'serial': '', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'طابعة', 'room': 'office', 'category': 'electronics',
    'value': 350, 'purchased': '2022-08-19', 'warranty': '2027-08-19',
    'serial': 'PR-1180', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'غسالة', 'room': 'bath', 'category': 'appliance',
    'value': 1100, 'purchased': '2022-05-30', 'warranty': '2032-05-30',
    'serial': 'WM-9002', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
  {
    'item': 'دراجتان', 'room': 'storage', 'category': 'other',
    'value': 1400, 'purchased': '2023-04-22', 'warranty': '2028-04-22',
    'serial': 'BK-5591', 'barcode': '', 'receipt': '', 'note': '', 'done': true,
  },
];

/// The house's own facts, filled once: what a claim starts with.
const _profile = <String, dynamic>{
  'roof': '2016, concrete tile, last inspected 2024',
  'water': 'Stop valve under the kitchen sink, right of the dishwasher',
  'power': 'Consumer unit in the hall cupboard, labelled 2019',
  'insurer': 'Northgate Mutual, policy HM-4471-22',
  'built': '1998',
  'notes': 'Boiler serviced every October; the flat roof over the extension drains slowly.',
};

/// A checklist part way through, so the chapter frame shows answered steps
/// rather than an untouched list. Ids are the content's own.
const _tasks = <String, bool>{
  'a1t1': true, 'a1t2': true, 'a1t3': true, 'a2t1': true, 'a2t2': true,
  'b1t1': true, 'b1t2': true, 'b2t1': true,
  'c1t1': true, 'c1t2': true,
  'ins-1-1': true, 'ins-1-2': true, 'ins-2-1': true,
  'hv-1-1': true, 'hv-1-2': true,
};

/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/captures';
    d = d.parent;
  }
  return 'store/captures';
}

Future<ByteData> _fontBytes(String name) async {
  final bytes = await File('store/fonts/$name').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(_fontBytes('NotoSans-Regular.ttf'))
    ..addFont(_fontBytes('NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'))
    ..addFont(_fontBytes('Almarai-ExtraBold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppController> _boot({required bool arabic}) async {
  // Every capture is its own pump, and the app is booted again for each
  // language. Without the reset the second boot hangs on a getInstance() whose
  // completer the previous boot already completed.
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(arabic ? _recordsAr : _recordsEn),
    'tasks': jsonEncode(_tasks),
    'profile': jsonEncode(_profile),
    'example_seeded': true,
    'intro_seen': true,
    'language': arabic ? 'ar' : 'en',
    'currency': 'USD',
  });
  return AppController.load();
}

/// Where the current pass writes. Apple captures go to store/captures, Play
/// captures to store/captures_play: same screens, same seeds, two sizes.
String _shootDir = '';

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final dir = _shootDir.isEmpty ? captureDir() : _shootDir;
  final path = '$dir/$name.png';
  if (File(path).existsSync()) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  _writeTreeEvidence(tester, path);
}

/// The tree the frame was shot from, written beside it as `tree-<stem>.txt`.
///
/// The store-capture lane's guard reads this file to prove the picture is this
/// app on a real screen: the frame it names, the root widget, the route,
/// whether an ErrorWidget stood in for the screen, and the visible strings. A
/// capture with no evidence is refused by name, which is how a blank or error
/// frame is caught before it becomes shipping art.
void _writeTreeEvidence(WidgetTester tester, String pngPath) {
  final root = tester.binding.rootElement;
  final texts = <String>[];
  var error = false;
  void walk(Element element) {
    final widget = element.widget;
    if (widget is ErrorWidget) error = true;
    if (widget is Text) {
      final data = widget.data ?? widget.textSpan?.toPlainText();
      if (data != null && data.trim().isNotEmpty) texts.add(data.trim());
    }
    element.visitChildren(walk);
  }

  if (root != null) walk(root);
  final frame = pngPath.split('/').last;
  final stem = frame.endsWith('.png')
      ? frame.substring(0, frame.length - 4)
      : frame;
  final dir = pngPath.substring(0, pngPath.length - frame.length);
  final lines = <String>[
    'frame: $frame',
    'root: ${root?.widget.runtimeType.toString() ?? ''}',
    'route: /',
    'error-widget: ${error ? 'present' : 'absent'}',
    for (final text in texts.toSet()) 'text: $text',
  ];
  File('${dir}tree-$stem.txt').writeAsStringSync('${lines.join('\n')}\n');
}


/// The app's own theme and scope around one page, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _pumpPage(
  WidgetTester tester,
  AppController controller,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: AppScope(
        controller: controller,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(controller.spec, Brightness.light,
              arabic: controller.arabic),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed. Verified on the app this harness is
  // copied from; the rule travels with the harness.
  shotTest('capture en and ar frames', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Apple 6.7in at 1170x2900, then Play's 9:16 at 1080x1920 (360x640 logical,
    // a real Play phone). Same pages, same seeds, measured separately: the Play
    // card is a different height, so its bands are not the Apple ones.
    for (final pass in const [
      (size: Size(1170, 2900), dir: ''),
      (size: Size(1080, 1920), dir: '_play'),
    ]) {
    tester.view.physicalSize = pass.size;
    tester.view.devicePixelRatio = 3.0;
    _shootDir = captureDir() + pass.dir;
    Directory(_shootDir).createSync(recursive: true);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final controller = await _boot(arabic: arabic);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: key, child: RoidApp(controller: controller)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      // The room map: what each room holds and what it is worth.
      await _shoot(tester, key, 'rooms$suffix');

      // The list every item lives in.
      await tester.tap(find.byType(NavigationDestination).at(1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await _shoot(tester, key, 'records$suffix');

      // The tools: three calculators, each with the formula it runs. Shot in
      // the shell, not pumped alone: the page's own background comes from the
      // shell, and a standalone pump leaves the area below the cards
      // transparent.
      await tester.tap(find.byType(NavigationDestination).at(2));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await _shoot(tester, key, 'tools$suffix');

      // One high-value item, open, every field answered.
      final itemKey = GlobalKey();
      await _pumpPage(
        tester,
        controller,
        itemKey,
        RecordEditorPage(
          record: Map<String, dynamic>.from(
            (arabic ? _recordsAr : _recordsEn)[5],
          ),
        ),
      );
      await _shoot(tester, itemKey, 'item$suffix');

      // The claim pack: what a claim is made of, and what it pays.
      final claimKey = GlobalKey();
      await _pumpPage(tester, controller, claimKey, const ClaimPage());
      await _shoot(tester, claimKey, 'claim$suffix');


      // A second chapter with a title that fits the bar in both languages, in
      // case the insurer chapter's English title stays cut.
      final hvKey = GlobalKey();
      final highValue = controller.content.chapters.firstWhere(
        (c) => c.title(false).toLowerCase().contains('high-value'),
        orElse: () => controller.content.chapters.first,
      );
      await _pumpPage(tester, controller, hvKey, ChapterPage(chapter: highValue));
      final hvTile = find.byType(ExpansionTile).first;
      if (hvTile.evaluate().isNotEmpty) {
        await tester.tap(hvTile);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }
      await _shoot(tester, hvKey, 'chapter_hv$suffix');

      // The chapter an insurer's questions come from, with one section open so
      // the frame shows the steps and not only the headings.
      final chapterKey = GlobalKey();
      final chapter = controller.content.chapters.firstWhere(
        (c) => c.title(false).toLowerCase().contains('insurer'),
        orElse: () => controller.content.chapters.first,
      );
      await _pumpPage(
        tester,
        controller,
        chapterKey,
        ChapterPage(chapter: chapter),
      );
      final tile = find.byType(ExpansionTile).first;
      if (tile.evaluate().isNotEmpty) {
        await tester.tap(tile);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }
      await _shoot(tester, chapterKey, 'chapter$suffix');


      final libraryKey = GlobalKey();
      await _pumpPage(tester, controller, libraryKey, const LibraryPage());
      await _shoot(tester, libraryKey, 'library$suffix');

      final settingsKey = GlobalKey();
      await _pumpPage(tester, controller, settingsKey, const SettingsPage());
      await _shoot(tester, settingsKey, 'settings$suffix');

      final profileKey = GlobalKey();
      await _pumpPage(tester, controller, profileKey, const ProfilePage());
      await _shoot(tester, profileKey, 'profile$suffix');

      final warrantyKey = GlobalKey();
      await _pumpPage(
          tester,
          controller,
          warrantyKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'warranty'),
          ),
        );
      final warrantyTile = find.byType(ExpansionTile).first;
        if (warrantyTile.evaluate().isNotEmpty) {
        await tester.tap(warrantyTile);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }
      await _shoot(tester, warrantyKey, 'chapter_warranty$suffix');

      final firsthourKey = GlobalKey();
      await _pumpPage(
          tester,
          controller,
          firsthourKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'firsthour'),
          ),
        );
      final firsthourTile = find.byType(ExpansionTile).first;
        if (firsthourTile.evaluate().isNotEmpty) {
        await tester.tap(firsthourTile);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        }
      await _shoot(tester, firsthourKey, 'chapter_firsthour$suffix');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    }
  }, timeout: const Timeout(Duration(seconds: 240)));
}
