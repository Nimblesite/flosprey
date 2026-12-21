// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousWorld

import 'package:flutter/material.dart';
import 'wonderous_art.dart';
import 'wonderous_colors.dart';
import 'wonderous_data.dart';
import 'wonderous_museum.dart';
import 'wonderous_locale.dart';

const int timelineOrigin = -3000;
const int timelineLimit = 2200;
const double timelineHeight = 3100.0;

int wonderStart(int i) => switch (i) {
  0 => -2600, 1 => -700, 2 => -312, 3 => 70, 4 => 550, 5 => 1450, 6 => 1632, _ => 1922,
};

int wonderEnd(int i) => switch (i) {
  0 => -2500, 1 => 1644, 2 => 100, 3 => 80, 4 => 1550, 5 => 1572, 6 => 1653, _ => 1931,
};

String wonderEra(int year) => year <= -600 ? 'Prehistory' : (year <= 476 ? 'Classical Era'
    : (year <= 1450 ? 'Early Modern Era' : 'Modern Era'));

String yearLabel(int year) => wonderYear(false, year);

double timelineFraction(int year) => toFloat(satSub(year, timelineOrigin)) / toFloat(satSub(timelineLimit, timelineOrigin));

class WorldMilestone {
  final int year;
  final String detail;
  const WorldMilestone(this.year, this.detail);
}

class WorldTimeline {
  final WonderData current;
  final Size size;
  final double scroll;
  final bool chinese;
  final Widget Function(Widget) back;
  final Widget Function(int, Widget) open;
  final Widget Function(int, Widget) seek;

  const WorldTimeline(this.current, this.size, this.scroll, this.chinese, this.back, this.open, this.seek);

  double _y(int year) => (size.height - 155.0) * .5 + timelineFraction(year) * timelineHeight - scroll;
  int _year() => satAdd(timelineOrigin, (scroll / timelineHeight * toFloat(satSub(timelineLimit, timelineOrigin))).round());

  Widget _section(WonderData item) {
    final width = (size.width - 102.0) / 3.0;
    final height = (timelineFraction(wonderEnd(item.id)) - timelineFraction(wonderStart(item.id))) * timelineHeight;
    final column = item.id == 1 ? 1.0 : (item.id == 4 || item.id == 6 ? 2.0 : 0.0);
    final span = height < 100.0 ? 100.0 : height;
    final start = _y(wonderStart(item.id));
    final art = Image.asset('assets/images/${item.folder}/3.0x/flattened.jpg', width: width - 12.0,
      height: 100.0, fit: BoxFit.cover);
    return placed(81.0 + width * column, start, width - 6.0, span, open(item.id,
      Container(padding: EdgeInsets.all(3.0), alignment: Alignment.topCenter,
        decoration: BoxDecoration(color: item.fgColor, borderRadius: BorderRadius.circular(48.0)),
        child: ClipRRect(borderRadius: BorderRadius.circular(45.0), child: art))));
  }

  Widget _landmarkKey() {
    final span = (size.width - 24.0) / 8.0;
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      for (final item in allWonders()) seek(item.id, SizedBox(width: span, height: 56.0, child: Center(
        child: wonderMedallion(item, 34.0)))),
    ]);
  }

  Widget _marker(WorldMilestone event) => placed(67.0, _y(event.year), 7.0, 7.0,
    Container(decoration: BoxDecoration(color: AppColors.accent1, borderRadius: BorderRadius.circular(4.0))));

  Widget _caption(WorldMilestone event) => placed(84.0, (size.height - 155.0) * .5 - 66.0, size.width - 108.0, 60.0,
    Container(padding: EdgeInsets.all(8.0), color: AppColors.greyStrong, child:
      Text(worldEventCopy(chinese, event.year, event.detail),
        style: TextStyle(fontFamily: 'Raleway', fontSize: 12.0, color: AppColors.offWhite))));

  Widget _viewport() => ClipRect(child: Stack(fit: StackFit.expand, children: [
    for (final year in [-3000, -2500, -2000, -1500, -1000, -500, 0, 500, 1000, 1500, 2000])
      placed(7.0, _y(year), 76.0, 22.0, Text(wonderYear(chinese, year),
        style: TextStyle(fontFamily: 'B612Mono', fontSize: 10.0, color: AppColors.greyMedium))),
    for (final item in allWonders()) _section(item),
    for (final event in worldMilestones()) _marker(event),
    for (final event in worldMilestones())
      if (satSub(_year(), event.year) <= 12 && satSub(event.year, _year()) <= 12) _caption(event),
    placed(0.0, (size.height - 155.0) * .5, size.width, 1.0, Container(color: AppColors.accent2)),
    placed(4.0, (size.height - 155.0) * .5 - 24.0, 77.0, 23.0, Container(color: AppColors.black,
      child: Text(wonderYear(chinese, _year()), style: TextStyle(fontFamily: 'B612Mono', fontSize: 12.0, color: AppColors.offWhite)))),
  ]));

  Widget build(double top) => Stack(fit: StackFit.expand, children: [
    Container(color: AppColors.black),
    placed(0.0, top, size.width, size.height, _content()),
  ]);

  Widget _content() => Stack(fit: StackFit.expand, children: [
    placed(0.0, 55.0, size.width, size.height - 155.0, _viewport()),
    museumHeading(wonderCopy(chinese, 'Global Timeline'), size, 0.0, [museumBack(0.0, back, chinese: chinese)]),
    placed(0.0, size.height - 89.0, size.width, 24.0, Center(child: Text(wonderCopy(chinese, wonderEra(_year())),
      style: TextStyle(fontFamily: 'Tenor', fontSize: 18.0, color: AppColors.offWhite)))),
    placed(0.0, size.height - 65.0, size.width, 56.0, _landmarkKey()),
  ]);
}

List<WorldMilestone> worldMilestones() => const [
  WorldMilestone(-2900, "First known use of papyrus by Egyptians"),
  WorldMilestone(-2700, "The Old Kingdom begins in Egypt"),
  WorldMilestone(-2600, "Emergence of Mayan culture in the Yucatán Peninsula"),
  WorldMilestone(-2560, "King Khufu completes the Great Pyramid of Giza"),
  WorldMilestone(-2500, "The mammoth goes extinct"),
  WorldMilestone(-2200, "Completion of Stonehenge"),
  WorldMilestone(-2000, "Domestication of the horse"),
  WorldMilestone(-1800, "Alphabetic writing emerges"),
  WorldMilestone(-890, "Homer writes the Iliad and the Odyssey"),
  WorldMilestone(-776, "First recorded Ancient Olympic Games"),
  WorldMilestone(-753, "Founding of Rome"),
  WorldMilestone(-447, "Building of the Parthenon at Athens started"),
  WorldMilestone(-427, "Birth of Greek Philosopher Plato"),
  WorldMilestone(-322, "Death of Aristotle (61), the first genuine scientist"),
  WorldMilestone(-200, "Paper is invented in the Han Dynasty"),
  WorldMilestone(-44, "Death of Julius Caesar; beginning of the Roman Empire"),
  WorldMilestone(-4, "Birth of Jesus Christ"),
  WorldMilestone(43, "The Roman Empire enters Great Britain for the first time"),
  WorldMilestone(79, "Destruction of Pompeii by the volcano Vesuvius"),
  WorldMilestone(455, "End of the Roman Empire"),
  WorldMilestone(500, "Tikal becomes the first great Maya city"),
  WorldMilestone(632, "Death of Muhammad (61), founder of Islam"),
  WorldMilestone(793, "The Vikings first invade Britain"),
  WorldMilestone(800, "Gunpowder is invented in China"),
  WorldMilestone(1001, "Leif Erikson settles during the winter in present-day eastern Canada"),
  WorldMilestone(1077, "The Construction of the Tower of London begins"),
  WorldMilestone(1117, "The University of Oxford is founded"),
  WorldMilestone(1199, "Europeans first use compasses"),
  WorldMilestone(1227, "Death of Genghis Khan (65)"),
  WorldMilestone(1337, "The Hundred Years' War begins as England and France struggle for dominance."),
  WorldMilestone(1347, "The first of many concurrences of the Black Death plague, believed to have wiped out as many as 50% of Europe's population by its end"),
  WorldMilestone(1428, "Birth of the Aztec Empire in Mexico"),
  WorldMilestone(1439, "Johannes Gutenberg invents the printing press"),
  WorldMilestone(1492, "Christopher Columbus reaches the New World"),
  WorldMilestone(1760, "The industrial revolution begins"),
  WorldMilestone(1763, "Development of the Watt steam engine"),
  WorldMilestone(1783, "End of the American War of Independence from the British Empire"),
  WorldMilestone(1789, "The French Revolution begins"),
  WorldMilestone(1914, "World War I"),
  WorldMilestone(1929, "Black Tuesday signals the beginning of the Great Depression"),
  WorldMilestone(1939, "World War II"),
  WorldMilestone(1957, "launch of Sputnik 1 by the Soviet Union"),
  WorldMilestone(1969, "Apollo 11 mission lands on the moon"),
];
