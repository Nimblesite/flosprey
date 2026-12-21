// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousEditorial

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_editorial_data.dart';
import 'wonderous_widgets.dart';

/// [FLUTTER-APP-WONDEROUS] gskinner's Wonderous 90f5dc3 WonderEditorialScreen:
/// _TopIllustration, _TitleText, pinned arched _AppBar + _CircularTitleBar, and
/// _ScrollingContent (drop caps, _CollapsingPullQuoteImage, _Callout, _SectionDivider,
/// _SlidingImageStack, _LargeSimpleQuote, HiddenCollectible).
Widget editorialCollectibleCard(String icon, String title, bool found, Widget claimAction, Widget collectionAction) {
  final bg = found ? AppColors.creamCard : AppColors.offWhite;
  final edge = found ? AppColors.accent1 : AppColors.accent2;
  final details = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 2.0, children: [
    Text(title, style: wonderStyle(13.0, AppColors.greyStrong, weight: 700)),
    Row(mainAxisSize: MainAxisSize.min, spacing: 10.0, children: [claimAction, collectionAction]),
  ]);
  return Center(child: framedBox(
    bg: bg, border: edge, radius: 28.0, padH: 18.0, padV: 12.0,
    child: Row(mainAxisSize: MainAxisSize.min, spacing: 12.0, children: [
      Image.asset('assets/images/collectibles/3.0x/$icon.png', width: 34.0, height: 34.0),
      details,
    ]),
  ));
}

TextStyle _cinzel(double size, int color, {int weight = 400, double height = 1.28}) =>
    TextStyle(fontFamily: 'Cinzel', fontSize: size, weight: weight, height: height, color: color);

TextStyle _tenor(double size, double spacing) =>
    TextStyle(fontFamily: 'Tenor', fontSize: size, color: AppColors.offWhite, letterSpacing: spacing);

Widget _sectionLabel(String label) => Text(
  label,
  style: const TextStyle(fontFamily: 'B612Mono', fontSize: 11.0, weight: 700, color: AppColors.accent3, letterSpacing: 1.4),
);

int _dropCut(List<String> words, int idx, int used, int limit) {
  return switch (listGet(words, idx)) {
    Error(message: _) => idx,
    Success(value: final w) => used > 0 && satAdd(satAdd(used, 1), length(w)) > limit
        ? idx
        : _dropCut(words, satAdd(idx, 1), used == 0 ? length(w) : satAdd(satAdd(used, 1), length(w)), limit),
  };
}

String _joinRange(List<String> words, int idx, int end, String acc) {
  if (idx >= end) return acc;
  return switch (listGet(words, idx)) {
    Error(message: _) => acc,
    Success(value: final w) => _joinRange(words, satAdd(idx, 1), end, length(acc) == 0 ? w : '$acc $w'),
  };
}

class WonderEditorialScreen {
  final WonderData wonder;
  final EditorialData data;
  final Size size;
  final double topInset;
  final double scroll;
  final Widget backButton;
  final Widget collectibleCard;
  const WonderEditorialScreen({
    required this.wonder,
    required this.data,
    required this.size,
    required this.topInset,
    required this.scroll,
    required this.backButton,
    required this.collectibleCard,
  });

  double _illustrationHeight() => size.height < 525.0 ? 150.0 : (size.height < 700.0 ? 250.0 : 280.0);

  double _titleHeight() => wonder.id == 2 || wonder.id == 3 ? 240.0 : 304.0;

  double _heroPhotoHeight() => (size.width < 800.0 ? size.width : 800.0) * 1.2;

  double _minAppBarHeight() => size.height < 700.0 ? 110.0 : 150.0;

  double _pinScroll() => _illustrationHeight() + _titleHeight() + _heroPhotoHeight() - _minAppBarHeight();

  int _sectionIndex() {
    final base = _pinScroll();
    return scroll > base + 2250.0 ? 2 : (scroll > base + 1080.0 ? 1 : 0);
  }

  String _sectionTitle(int idx) => idx == 1 ? 'CONSTRUCTION' : (idx == 2 ? 'LOCATION' : 'FACTS & HISTORY');

  String _sectionIcon(int idx) => idx == 1 ? 'construction.png' : (idx == 2 ? 'geography.png' : 'history.png');

  Widget _topIllustration() {
    final h = _illustrationHeight();
    return placed(0.0, 0.0, size.width, h + 2.0, ClipRect(
      child: Opacity(
        opacity: 1.0 - unit(scroll / 700.0),
        child: WonderIllustration(wonder, size.width, h * 812.0 / 327.0, 1500.0, 0.0, 0.0, 1.0).build(),
      ),
    ));
  }

  Widget _dividerLine(int color) => Expanded(child: Container(height: 1.0, color: color));

  Widget _compassRule(int lineColor, int ringColor, {bool dark = false}) => Row(
    crossAxisAlignment: CrossAxisAlignment.center, spacing: 12.0,
    children: [
      _dividerLine(lineColor),
      framedBox(
        bg: Colors.transparent, border: ringColor, radius: 15.0, padH: 0.0, padV: 0.0,
        width: 30.0, height: 30.0, alignment: Alignment.center,
        child: Image.asset(
          'assets/images/_common/3.0x/compass.png', width: 24.0, height: 24.0,
          color: dark ? const Color(AppColors.accent3) : null,
          colorBlendMode: dark ? BlendMode.srcIn : null,
        ),
      ),
      _dividerLine(lineColor),
    ],
  );

  Widget _titleLine(String label, double font, {String prefix = ''}) {
    final style = TextStyle(fontFamily: 'Yeseva', fontSize: font, height: 1.02, color: AppColors.offWhite);
    if (length(prefix) == 0) return Center(child: Text(label, style: style, textAlign: TextAlign.center));
    final small = TextStyle(fontFamily: 'Yeseva', fontSize: font * 0.42, color: AppColors.offWhite);
    return Center(child: RichText(
      textAlign: TextAlign.center,
      text: TextSpan(children: [TextSpan(text: '$prefix ', style: small), TextSpan(text: label, style: style)]),
    ));
  }

  List<Widget> _wonderTitle() {
    final font = size.width < 365.0 ? 44.0 : 54.0;
    return switch (wonder.id) {
      0 => [_titleLine('Pyramids', font), _titleLine('Giza', font, prefix: 'of')],
      1 => [_titleLine('Great Wall', font), _titleLine('China', font, prefix: 'of')],
      4 => [_titleLine('Chichen', font), _titleLine('Itza', font)],
      5 => [_titleLine('Machu', font), _titleLine('Picchu', font)],
      6 => [_titleLine('Taj', font + 6.0), _titleLine('Mahal', font + 6.0)],
      7 => [_titleLine('Christ', font - 4.0), _titleLine('Redeemer', font - 4.0, prefix: 'the')],
      _ => [_titleLine(wonder.title, font)],
    };
  }

  Widget _titleText() => Opacity(
    opacity: 1.0 - unit((scroll * 0.3) / 160.0),
    child: Container(
      height: _titleHeight(), color: wonder.bgColor,
      padding: const EdgeInsets.fromLTRB(24.0, 22.0, 24.0, 18.0),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12.0, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.center, spacing: 14.0, children: [
          _dividerLine(wonder.fgColor), Text(wonder.subtitle, style: _tenor(13.0, 0.7)), _dividerLine(wonder.fgColor),
        ]),
        Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: _wonderTitle()),
        Center(child: Text(wonder.location, style: _tenor(15.0, 0.9))),
        _compassRule(wonder.fgColor, AppColors.offWhite),
        Center(child: Text(data.dateRange, style: wonderStyle(14.0, AppColors.offWhite, weight: 700, letterSpacing: 0.7))),
      ]),
    ),
  );

  Widget _circularTitleBar(int idx) {
    final w = size.width;
    return SizedBox(
      width: w, height: 96.0,
      child: Stack(children: [
        placed(0.0, 38.0, w, 58.0, Container(color: AppColors.offWhite)),
        placed(0.0, 0.0, w, 96.0, ClipRect(child: Stack(children: [
          placed((w - 188.0) * 0.5, 4.0, 188.0, 188.0, Container(
            decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(94.0)),
          )),
        ]))),
        placed(0.0, 24.0, w, 20.0, Center(child: _sectionLabel(_sectionTitle(idx)))),
        placed(0.0, 50.0, w, 32.0, Center(child: Image.asset('assets/images/_common/3.0x/${_sectionIcon(idx)}', width: 28.0, height: 28.0))),
      ]),
    );
  }

  Widget _archedPhoto(double x, double y, double w, double h, String file, bool topArch, {double opacity = 1.0}) {
    final rad = Radius.circular(w * 0.5);
    return placed(x, y, w, h, ClipRRect(
      borderRadius: topArch ? BorderRadius.vertical(top: rad) : BorderRadius.vertical(bottom: rad),
      child: Image.asset(
        'assets/images/${wonder.folder}/2.0x/$file',
        width: w, height: h, fit: BoxFit.cover, opacity: AlwaysStoppedAnimation<double>(opacity),
      ),
    ));
  }

  Widget _heroAppBar() {
    final h = _heroPhotoHeight();
    final op = 0.55 + 0.45 * unit(scroll / 900.0);
    return SizedBox(
      width: size.width, height: h,
      child: Stack(children: [
        _archedPhoto(0.0, 0.0, size.width, h - 52.0, 'photo-1.jpg', true, opacity: op),
        placed(0.0, h - 96.0, size.width, 96.0, _circularTitleBar(0)),
      ]),
    );
  }

  Widget _dropCapBody(String first, String rest, TextStyle bodyStyle) {
    final words = switch (split(rest, ' ')) {
      Success(value: final parts) => parts,
      Error(message: _) => <String>[rest],
    };
    final cut = _dropCut(words, 0, 0, 68);
    final lead = _joinRange(words, 0, cut, '');
    final tail = _joinRange(words, cut, listLength(words), '');
    final topRow = Row(crossAxisAlignment: CrossAxisAlignment.start, spacing: 4.0, children: [
      Transform.translate(offset: const Offset(0.0, -4.0), child: Text(first, style: _cinzel(50.0, AppColors.accent3, height: 1.0))),
      Expanded(child: Text(lead, style: bodyStyle, softWrap: true)),
    ]);
    if (length(tail) == 0) return topRow;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      topRow, Text(tail, style: bodyStyle, softWrap: true),
    ]);
  }

  Widget _bodyText(String text, {bool dropCap = false}) {
    final bodyStyle = wonderStyle(16.0, AppColors.body, height: 1.625);
    if (!dropCap || length(text) < 2) return Text(text, style: bodyStyle, softWrap: true);
    return _dropCapBody(text.substring(0, 1), text.substring(1), bodyStyle);
  }

  Widget _pullQuoteOverlay(double cardW, double cardH) {
    final qStyle = _cinzel(23.0, AppColors.greyStrong, weight: 700);
    return placed(22.0, 40.0, cardW - 44.0, cardH - 64.0, Center(child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, spacing: 10.0,
      children: [
        Text(data.pullQuote1Top, style: qStyle, textAlign: TextAlign.center, softWrap: true),
        Text(data.pullQuote1Bottom, style: qStyle, textAlign: TextAlign.center, softWrap: true),
        if (length(data.pullQuote1Author) > 0)
          Text('- ${data.pullQuote1Author}', style: _cinzel(15.0, AppColors.body, weight: 700), textAlign: TextAlign.center),
      ],
    )));
  }

  Widget _archFill(double inset, double w, double h, int color) => placed(
    inset, inset, w, h,
    ClipRRect(borderRadius: BorderRadius.vertical(top: Radius.circular(w * 0.5)), child: Container(color: color)),
  );

  Widget _pullQuoteImage() {
    final cardW = size.width - 72.0;
    const cardH = 400.0;
    return Center(child: SizedBox(
      width: cardW, height: cardH,
      child: Stack(children: [
        _archFill(0.0, cardW, cardH, AppColors.accent2),
        _archFill(1.0, cardW - 2.0, cardH - 2.0, AppColors.offWhite),
        _archFill(10.0, cardW - 20.0, cardH - 20.0, 0xFFD8C9C0),
        _archedPhoto(10.0, 10.0, cardW - 20.0, cardH - 20.0, 'photo-2.jpg', true, opacity: 0.36),
        _pullQuoteOverlay(cardW, cardH),
      ]),
    ));
  }

  Widget _callout(String text) => Stack(children: [
    Padding(
      padding: const EdgeInsets.only(left: 16.0),
      child: Text(text, style: wonderStyle(16.0, AppColors.body, weight: 600, height: 1.56), softWrap: true),
    ),
    Positioned(left: 0.0, top: 2.0, bottom: 2.0, width: 1.5, child: Container(color: AppColors.accent1)),
  ]);

  Widget _sectionDivider(String label, String icon) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20.0),
    child: Column(mainAxisSize: MainAxisSize.min, spacing: 14.0, children: [
      _compassRule(AppColors.accent2, AppColors.accent3, dark: true),
      Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, spacing: 8.0, children: [
        Image.asset('assets/images/_common/3.0x/$icon', width: 22.0, height: 22.0),
        _sectionLabel(label),
      ]),
    ]),
  );

  Widget _slidingImageStack() {
    final boxW = size.width - 48.0;
    final topW = boxW * 0.72;
    final botW = boxW * 0.48;
    return SizedBox(
      width: boxW, height: 420.0,
      child: Stack(children: [
        _archedPhoto(boxW - topW, 0.0, topW, 300.0, 'photo-3.jpg', true),
        _archedPhoto(0.0, 210.0, botW, 210.0, 'photo-4.jpg', false),
      ]),
    );
  }

  Widget _largeQuote() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 16.0),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, spacing: 12.0, children: [
      Text('“', style: _cinzel(72.0, AppColors.accent3, height: 0.75)),
      Text(data.pullQuote2, style: _cinzel(20.0, AppColors.body, height: 1.5), textAlign: TextAlign.center, softWrap: true),
      Text('- ${data.pullQuote2Author}', style: wonderStyle(15.0, AppColors.accent3), textAlign: TextAlign.center),
    ]),
  );

  Widget _scrollingContent() => Container(
    color: AppColors.offWhite,
    padding: const EdgeInsets.fromLTRB(24.0, 8.0, 24.0, 64.0),
    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 24.0, children: [
      collectibleCard, _bodyText(data.history1, dropCap: true), _pullQuoteImage(),
      _callout(data.callout1), _bodyText(data.history2), _sectionDivider('CONSTRUCTION', 'construction.png'),
      _bodyText(data.construction1, dropCap: true), _callout(data.callout2), _bodyText(data.construction2),
      _slidingImageStack(), _sectionDivider('LOCATION', 'geography.png'),
      _bodyText(data.location1, dropCap: true), _largeQuote(), _bodyText(data.location2),
    ]),
  );

  Widget _stickyHeader() {
    final barH = _minAppBarHeight();
    final photoH = barH - 54.0;
    return placed(0.0, 0.0, size.width, barH, Stack(children: [
      placed(0.0, 0.0, size.width, photoH, Image.asset('assets/images/${wonder.folder}/2.0x/photo-1.jpg', width: size.width, height: photoH, fit: BoxFit.cover)),
      placed(0.0, 0.0, size.width, photoH, Container(color: fadeInk(wonder.bgColor, 0.8))),
      placed(0.0, barH - 96.0, size.width, 96.0, _circularTitleBar(_sectionIndex())),
    ]));
  }

  Widget build() => Stack(fit: StackFit.expand, children: [
    Container(color: wonder.bgColor),
    _topIllustration(),
    SingleChildScrollView(
      controller: ScrollController(initialScrollOffset: scroll),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(height: _illustrationHeight()), _titleText(), _heroAppBar(), _scrollingContent(),
      ]),
    ),
    if (scroll >= _pinScroll()) _stickyHeader(),
    if (scroll < 60.0) placed(16.0, topInset, 48.0, 48.0, backButton),
  ]);
}
