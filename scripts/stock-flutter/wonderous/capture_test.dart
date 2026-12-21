// ⚠️⚠️⚠️ STOCK FLUTTER SDK — NOT OSPREY ⚠️⚠️⚠️ [STOCK-FLUTTER-QUARANTINE]
// [FLUTTER-APP-WONDEROUS] The original Wonderous (gskinner a1e1aa1) drawn by stock Flutter on an iPhone-sized view,
// frame by frame on the test clock: the reference the Osprey port is scored against. Writes
// $WONDEROUS_FRAMES/<shot>.flutter.png for each shot. Run by scripts/stock-flutter/wonderous.sh only.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wonders/main.dart';

final String frames = Platform.environment['WONDEROUS_FRAMES']!;
final String materialFonts = Platform.environment['WONDEROUS_MATERIAL_FONTS']!;

// iPhone 16 Pro: 393 by 852 logical pixels at 3x, the status bar 59 deep and the home indicator 34.
const Size logical = Size(393, 852);
const double ratio = 3;

Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
  for (final family in {'Roboto': ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']}.entries) {
    final loader = FontLoader(family.key);
    for (final file in family.value) {
      loader.addFont(File('$materialFonts/$file').readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }
}

/// Decodes every image of the wonders and the shared art at the view's ratio, so the first frame already has them.
Future<void> precacheArt(WidgetTester tester) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final context = tester.element(find.byType(MaterialApp));
  for (final asset in manifest.listAssets().where((key) => key.startsWith('assets/images/') && !key.endsWith('.svg'))) {
    await precacheImage(AssetImage(asset), context);
  }
}

Future<void> shoot(WidgetTester tester, String shot) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('wonderous')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: ratio);
    final png = (await image.toByteData(format: ui.ImageByteFormat.png))!;
    await File('$frames/$shot.flutter.png').writeAsBytes(png.buffer.asUint8List());
    image.dispose();
  });
}

/// Shots of the home screen entering: every 100 ms for its first second, then settled.
Future<void> enter(WidgetTester tester, String name) async {
  for (var ms = 0; ms <= 1000; ms += 100) {
    await shoot(tester, '$name-${ms.toString().padLeft(4, '0')}');
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(seconds: 3));
  await shoot(tester, '$name-settled');
}

void main() {
  testWidgets('Wonderous reference frames', (tester) async {
    SharedPreferences.setMockInitialValues({'settings.dat': jsonEncode({'hasCompletedOnboarding': true})});
    tester.view.physicalSize = logical * ratio;
    tester.view.devicePixelRatio = ratio;
    tester.view.padding = const FakeViewPadding(top: 59 * ratio, bottom: 34 * ratio);
    tester.view.viewPadding = const FakeViewPadding(top: 59 * ratio, bottom: 34 * ratio);
    addTearDown(tester.view.reset);
    debugDisableShadows = false;
    registerSingletons();
    await tester.runAsync(loadFonts);
    await tester.pumpWidget(RepaintBoundary(key: const ValueKey('wonderous'), child: WondersApp()));
    await tester.runAsync(() async {
      await precacheArt(tester);
      await appLogic.bootstrap();
    });
    await tester.pump();
    await enter(tester, 'home');
    // A swipe to the next wonder, shot as its page settles and its art enters.
    await tester.drag(find.byType(PageView), const Offset(-300, 0));
    await enter(tester, 'next');
    debugDisableShadows = true;
  });
}
