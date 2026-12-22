// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousData

/// Chronological historical milestone for a wonder.
class TimelineEvent {
  final int wonderId;
  final String year;
  final String suffix;
  final String detail;
  const TimelineEvent({required this.wonderId, required this.year, required this.suffix, required this.detail});
}


/// Per-wonder colour triplet from gskinner's Wonderous palette.
class WonderPalette {
  final int bg;
  final int fg;
  final int sky;
  const WonderPalette(this.bg, this.fg, this.sky);
}

/// Complete domain record for one of the Eight Wonders in Wonderous.
class WonderData {
  final int id;
  final String title;
  final String era;
  final String folder;
  final String monument;
  final String subtitle;
  final String location;
  final int bgColor;
  final int fgColor;
  final int skyTint;
  const WonderData({
    required this.id,
    required this.title,
    required this.era,
    required this.folder, required this.monument, required this.subtitle, required this.location,
    required this.bgColor,
    required this.fgColor,
    required this.skyTint,
  });
}

List<WonderPalette> _palettes() => const [
  WonderPalette(0xFF16184D, 0xFF444B9B, 0xFF444B9B),
  WonderPalette(0xFF642828, 0xFF688750, 0xFF89AF73),
  WonderPalette(0xFF444B9B, 0xFF1B1A65, 0xFF1B1A65),
  WonderPalette(0xFF1E736D, 0xFF4AA39D, 0xFF139F9B),
  WonderPalette(0xFF164F2A, 0xFFE2CFBB, 0xFFE2CFBB),
  WonderPalette(0xFF0E4064, 0xFFC1D9D1, 0xFFC1D9D1),
  WonderPalette(0xFFD45D4C, 0xFF6B2325, 0xFF6B2325),
  WonderPalette(0xFF1C4D46, 0xFFED7967, 0xFFED7967),
];

List<String> _wonderRows() => const [
  '0|Great Pyramid of Giza|c. 2560 BCE|pyramids|pyramids|THE ANCIENT WONDER|CAIRO, EGYPT',
  '1|Great Wall of China|700 BCE - 1644 CE|great_wall_of_china|great-wall|LONGEST STRUCTURE ON EARTH|CHINA',
  '2|Petra|c. 312 BCE|petra|petra|THE LOST CITY|MA’AN, JORDAN',
  '3|Colosseum|70 - 80 CE|colosseum|colosseum|THE ICON OF ROME|ROME, ITALY',
  '4|Chichen Itza|c. 600 CE|chichen_itza|chichen|THE GREAT MAYAN CITY|YUCATAN, MEXICO',
  '5|Machu Picchu|c. 1450 CE|machu_picchu|machu-picchu|CITADEL OF THE INCA|CUSCO REGION, PERU',
  '6|Taj Mahal|1632 - 1653 CE|taj_mahal|taj-mahal|A SYMBOL OF LOVE|AGRA, INDIA',
  '7|Christ the Redeemer|1922 - 1931 CE|christ_the_redeemer|redeemer|A SYMBOL OF PEACE|RIO DE JANEIRO, BRAZIL',
];


List<String> _eventRows() => const [
  "0|2575|BCE|Construction of the 3 pyramids began for three kings of the 4th dynasty; Khufu, Khafre, and Menkaure.",
  "0|2465|BCE|Construction began on the smaller surrounding structures called Mastabas for royalty of the 5th and 6th dynasties.",
  "0|443|BCE|Greek Author Herodotus speculated that the pyramids were built in the span of 20 years with over 100,000 slave labourers. This assumption would last for over 1500 years",
  "0|1925|CE|Tomb of Queen Hetepheres was discovered, containing furniture and jewelry. One of the last remaining treasure-filled tombs after many years of looting and plundering.",
  "0|1979|CE|Designated a UNESCO World Heritage Site to prevent any more unauthorized plundering and vandalism.",
  "0|1990|CE|Discovery of labouror’s districts suggest that the workers building the pyramids were not slaves, and an ingenious building method proved a relatively small work-force was required to build such immense structures.",
  "1|700|BCE|First landmark of the Great Wall began originally as a square wall surrounding the state of Chu. Over the years, additional walls would be built and added to it to expand and connect territory.",
  "1|214|BCE|The first Qin Emperor unifies China and links the wall of the surrounding states of Qin, Yan, and Zhao into the Great Wall of China, taking 10 years to build with hundreds of thousands of laborers.",
  "1|121|BCE|A 20-year construction project was started by the Han emperor to build east and west sections of the wall, including beacons, towers, and castles. Not just for defense, but also to control trade routes like the Silk Road.",
  "1|556|CE|The Bei Qi kingdom also launched several construction projects, utilizing over 1.8 million workers to repair and extend sections of the wall, adding to its length and even building a second inner wall around Shanxi.",
  "1|618|CE|The Great Wall was repaired during the Sui Dynasty and used to defend against Tujue attacks. Before and after the Sui Dynasty, the wall saw very little use and fell into disrepair.",
  "1|1487|CE|Hongzhi Emperor split the walls into north and south lines, eventually shaping it into how it is today. Since then, it has gradually fallen into disrepair and remains mostly unused.",
  "2|1200|BCE|First Edomites occupied the area and established a foothold.",
  "2|106|BCE|Became part of the Roman province Arabia",
  "2|551|CE|After being damaged by earthquakes, habitation of the city all but ceased.",
  "2|1812|CE|Rediscovered by the Swiss traveler Johann Ludwig Burckhardt.",
  "2|1958|CE|Excavations led on the site by the British School of Archaeology and the American Center of Oriental Research.",
  "2|1989|CE|Appeared in the film Indiana Jones and The Last Crusade.",
  "3|70|CE|Colosseum construction was started during the Vespasian reign overtop what used to be a private lake for the previous four emperors. This was done in an attempt to revitalize Rome from their tyrannical reign.",
  "3|82|CE|The uppermost floor was built, and the structure was officially completed by Domitian.",
  "3|1140|CE|The arena was repurposed as a fortress for the Frangipane and Annibaldi families. It was also at one point used as a church.",
  "3|1490|CE|Pope Alexander VI permitted the site to be used as a quarry, for both storing and salvaging building materials.",
  "3|1829|CE|Preservation of the colosseum officially began, after more than a millennia of dilapidation and vandalism. Pope Pius VIII was notably devoted to this project.",
  "3|1990|CE|A restoration project was undertaken to ensure the colosseum remained a major tourist attraction for Rome. It currently stands as one of the greatest sources of tourism revenue in Italy.",
  "4|600|CE|Chichen Itza rises to regional prominence toward the end of the Early Classic period",
  "4|832|CE|The earliest hieroglyphic date discovered at Chichen Itza",
  "4|998|CE|Last known date recorded in the Osario temple",
  "4|1100|CE|Chichen Itza declines as a regional center",
  "4|1527|CE|Invaded by Spanish Conquistador Francisco de Montejo",
  "4|1535|CE|All Spanish are driven from the Yucatán Peninsula",
  "5|1438|CE|Speculated to be built and occupied by Inca ruler Pachacuti Inca Yupanqui.",
  "5|1572|CE|The last Inca rulers used the site as a bastion to rebel against Spanish rule until they were ultimately wiped out.",
  "5|1867|CE|Speculated to have been originally discovered by German explorer Augusto Berns, but his findings were never effectively publicized.",
  "5|1911|CE|Introduced to the world by Hiram Bingham of Yale University, who was led there by locals after disclosing he was searching for Vilcabamba, the ’lost city of the Incas’.",
  "5|1964|CE|Surrounding sites were excavated thoroughly by Gene Savoy, who found a much more suitable candidate for Vilcabamba in the ruin known as Espíritu Pampa.",
  "5|1997|CE|Since its rediscovery, growing numbers of tourists have visited the Machu Picchu each year, with numbers exceeding 1.4 million in 2017.",
  "6|1631|CE|Built by Mughal Emperor Shah Jahān to immortalize his deceased wife.",
  "6|1647|CE|Construction completed. The project involved over 20,000 workers and spanned 42 acres.",
  "6|1658|CE|There were plans for a second mausoleum for his own remains, but Shah Jahān was imprisoned by his son for the rest of his life in Agra Fort, and this never came to pass.",
  "6|1901|CE|Lord Curzon and the British Viceroy of India carried out a major restoration to the monument after over 350 years of decay and corrosion due to factory pollution and exhaust.",
  "6|1984|CE|To protect the structure from Sikh militants and some Hindu nationalist groups, night viewing was banned to tourists. This ban would last 20 years.",
  "6|1998|CE|Restoration and research program put into action to help preserve the monument.",
  "7|1850|CE|Plans for the statue were first proposed by Pedro Maria Boss upon Mount Corcovado. This was never approved, however.",
  "7|1921|CE|A new plan was proposed by the Roman Catholic archdiocese, and after the citizens of Rio de Janeiro petitioned the president, it was finally approved.",
  "7|1922|CE|The foundation of the statue was ceremoniously laid out to commemorate Brazil’s independence from Portugal.",
  "7|1926|CE|Construction officially began after the initial design was chosen via a competition and amended by Brazilian artists and engineers.",
  "7|1931|CE|Construction of the statue was completed, standing 98’ tall with a 92’ wide arm span.",
  "7|2006|CE|A chapel was consecrated at the statue’s base to Our Lady of Aparecida to mark the statue’s 75th anniversary.",
];


List<String> _cols(String row) => switch (split(row, '|')) {
  Success(value: final parts) => parts,
  Error(message: _) => [],
};

String _field(List<String> cols, int idx) => switch (listGet(cols, idx)) {
  Success(value: final v) => v,
  Error(message: _) => '',
};

int _intField(List<String> cols, int idx) => switch (parseInt(_field(cols, idx))) {
  Success(value: final n) => n,
  Error(message: _) => 0,
};

WonderPalette _paletteAt(int id) => switch (listGet(_palettes(), id)) {
  Success(value: final p) => p,
  Error(message: _) => const WonderPalette(0xFF16184D, 0xFF444B9B, 0xFF444B9B),
};

WonderData _parseWonder(String row) {
  final c = _cols(row);
  final id = _intField(c, 0);
  final p = _paletteAt(id);
  return WonderData(
    id: id, title: _field(c, 1), era: _field(c, 2), bgColor: p.bg, fgColor: p.fg, skyTint: p.sky,
    folder: _field(c, 3), monument: _field(c, 4), subtitle: _field(c, 5), location: _field(c, 6),
  );
}


TimelineEvent _parseEvent(List<String> c) =>
    TimelineEvent(wonderId: _intField(c, 0), year: _field(c, 1), suffix: _field(c, 2), detail: _field(c, 3));

List<T> _parseRows<T>(List<String> rows, T Function(List<String>) build) =>
    mapList(rows, (row) => build(_cols(row)));

/// All 8 Wonders in chronological order matching Wonderous.
List<WonderData> allWonders() => mapList(_wonderRows(), _parseWonder);

/// Returns the wonder at `index` (clamped safely into `0..7`).
WonderData wonderAt(int index) {
  final safe = index < 0 ? 0 : (index > 7 ? 7 : index);
  return switch (listGet(_wonderRows(), safe)) {
    Success(value: final row) => _parseWonder(row),
    Error(message: _) => _parseWonder('0|Great Pyramid of Giza|c. 2560 BCE'),
  };
}


/// Historical milestones belonging to wonder `wonderId`.
List<TimelineEvent> eventsFor(int wonderId) =>
    filterList(_parseRows(_eventRows(), _parseEvent), (e) => e.wonderId == wonderId);
