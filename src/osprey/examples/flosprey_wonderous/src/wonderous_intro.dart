// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousIntro

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_locale.dart';

const String _art = 'assets/native/intro';
IntroFlow _finished() => const IntroFlow(-1, -1, -1);
String _completionFile(String folder) => '$folder/org.ospreylang.wonderous.onboarding';

IntroFlow loadIntro(String folder) {
  if (folder == '') return _finished();
  final benchmarking = switch (env('BENCH_OUT')) { Success(value: final path) => path != '', _ => false };
  if (benchmarking) return _finished();
  final complete = switch (readFile(_completionFile(folder))) {
    Success(value: final value) => value == 'complete', Error(message: _) => false,
  };
  return complete ? _finished() : IntroFlow(0, -1, frameTimeMs());
}

String _title(int page) => switch (page) {
  0 => 'Journey to the past',
  1 => 'Explore places',
  _ => 'Discover artifacts',
};

String _description(int page) => switch (page) {
  0 => 'Navigate the intersection of time, art, and culture.',
  1 => 'Uncover remarkable human-made structures from around the world.',
  _ => 'Learn about cultures throughout time by examining things they left behind.',
};

String _photo(int page) => switch (page) { 0 => 'camel', 1 => 'petra', _ => 'statue' };

Widget _introText(String text, String font, double size) => Text(text, textAlign: TextAlign.center,
  style: TextStyle(fontFamily: font, fontSize: size, color: AppColors.offWhite), softWrap: true);

class IntroFlow {
  final int page;
  final int previous;
  final int since;
  final bool saveFailed;
  const IntroFlow(this.page, this.previous, this.since, {this.saveFailed = false});

  bool get visible => page >= 0;

  IntroFlow step(int by) {
    final next = satAdd(page, by);
    return next < 0 || next > 2 || next == page ? this : IntroFlow(next, page, frameTimeMs());
  }

  IntroFlow gesture() {
    final motion = dragOffset();
    final dxSquared = motion.dx * motion.dx;
    if (isDragging() || dxSquared <= 1764.0 || dxSquared <= motion.dy * motion.dy) return this;
    return step(motion.dx < 0.0 ? 1 : -1);
  }

  IntroFlow next(String folder) {
    if (page < 2) return step(1);
    return switch (writeFile(_completionFile(folder), 'complete')) {
      Success(value: _) => _finished(),
      Error(message: _) => IntroFlow(page, previous, since, saveFailed: true),
    };
  }

  Widget _image(int index, double span) => Stack(fit: StackFit.expand, children: [
    Image.asset('$_art/intro-${_photo(index)}.jpg', fit: BoxFit.cover, alignment: Alignment.centerRight,
      width: span, height: span),
    Image.asset('$_art/intro-mask-${satAdd(index, 1)}.png', fit: BoxFit.fill, width: span, height: span),
  ]);

  Widget _copy(int index, bool chinese) => Column(mainAxisAlignment: MainAxisAlignment.center, spacing: 8.0, children: [
    _introText(wonderCopy(chinese, _title(index)), 'Yeseva', 24.0),
    _introText(wonderCopy(chinese, _description(index)), 'Raleway', 16.0),
  ]);

  Widget _indicator() => Row(mainAxisAlignment: MainAxisAlignment.center, spacing: 8.0, children: [
    for (final index in [0, 1, 2]) Container(width: index == page ? 18.0 : 9.0, height: 9.0,
      decoration: BoxDecoration(color: index == page ? AppColors.offWhite : AppColors.black,
        borderRadius: BorderRadius.circular(6.0), border: Border.all(color: AppColors.offWhite))),
  ]);

  Widget _arrow(bool next) => Container(
    alignment: Alignment.center, decoration: BoxDecoration(color: next && page == 2 ? AppColors.accent1 : AppColors.greyStrong,
      borderRadius: BorderRadius.circular(24.0)), child: Icon(next ? Icons.arrow_forward : Icons.arrow_back,
        color: next && page == 2 ? AppColors.black : AppColors.offWhite));

  double _progress() {
    final now = frameTimeMs();
    if (now == 0) return 1.0;
    final elapsed = toFloat(satSub(now, since));
    final delay = previous < 0 ? 500.0 : 0.0;
    if (elapsed < delay + 500.0) scheduleFrame();
    return easeOut(unit((elapsed - delay) / 500.0));
  }

  Widget _heading() => Column(mainAxisAlignment: MainAxisAlignment.center, spacing: 8.0, children: [
    Image.asset('assets/images/_common/3.0x/compass.png', width: 48.0, height: 48.0), _introText('Wonderous', 'Yeseva', 32.0),
  ]);

  Widget _pictures(double span, double progress) => Stack(fit: StackFit.expand, children: [
    if (previous >= 0 && progress < 1.0) _image(previous, span),
    Opacity(opacity: previous < 0 ? 1.0 : progress, child: _image(page, span)),
  ]);

  Widget _titles(double width, double height, double progress, bool chinese) {
    final direction = page < previous ? -1.0 : 1.0;
    final drag = isDragging() ? dragOffset().dx : 0.0;
    final offset = previous < 0 ? drag : drag + (1.0 - progress) * width * direction;
    return ClipRect(child: Stack(children: [
      if (previous >= 0 && progress < 1.0) placed(offset - width * direction, 0.0, width, height, _copy(previous, chinese)),
      placed(offset, 0.0, width, height, _copy(page, chinese)),
    ]));
  }

  Widget _navigation(Size size, bool chinese, Widget Function(bool, Widget) action) {
    final centered = size.width > 600.0;
    final inset = centered ? (size.width - 600.0) * .5 + 16.0 : 24.0;
    return Stack(children: [
      if (centered && page > 0) placed(inset, size.height * .5 - 24.0, 48.0, 48.0, action(false, _arrow(false))),
      if (centered || page == 2) placed(size.width - inset - 48.0,
        centered ? size.height * .5 - 24.0 : size.height - 72.0, 48.0, 48.0, action(true, _arrow(true))),
      if (!centered && page < 2) placed(24.0, size.height - 56.0, size.width - 48.0, 32.0,
        action(true, Center(child: _introText(wonderCopy(chinese, 'Swipe left to continue'), 'Raleway', 14.0)))),
      if (saveFailed) placed(24.0, size.height - 52.0, size.width - 104.0, 36.0, Center(child:
        _introText(wonderCopy(chinese, 'Could not save. Tap to retry.'), 'Raleway', 14.0))),
    ]);
  }

  Widget build(Size size, bool chinese, Widget Function(bool, Widget) action) {
    final compact = size.height < 550.0;
    final span = compact ? 150.0 : 250.0;
    final logo = compact ? 96.0 : 126.0;
    final copy = compact ? 100.0 : 110.0;
    final progress = _progress();
    final top = (size.height - span - logo - copy - 55.0) / 3.0;
    final copyWidth = size.width > 432.0 ? 400.0 : size.width - 32.0;
    return Stack(fit: StackFit.expand, children: [Container(color: AppColors.black),
      Opacity(opacity: previous < 0 ? progress : 1.0, child: Stack(children: [
        placed(0.0, top, size.width, logo, _heading()),
        placed((size.width - span) * .5, top + logo, span, span, _pictures(span, progress)),
        placed((size.width - copyWidth) * .5, top + logo + span, copyWidth, copy, _titles(copyWidth, copy, progress, chinese)),
        placed(0.0, top + logo + span + copy, size.width, 55.0, _indicator()),
        _navigation(size, chinese, action),
      ])),
    ]);
  }
}
