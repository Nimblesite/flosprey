// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousData

/// Artifact category labels shared across data and filters.
const String catSculpture = 'Sculpture';
const String catArchitecture = 'Architecture';
const String catRelic = 'Relic';

/// Curated museum artifact associated with a wonder.
class ArtifactData {
  final int wonderId;
  final String title;
  final String date;
  final String category;
  final String museum;
  final String summary;
  const ArtifactData(this.wonderId, this.title, this.date, this.category, this.museum, this.summary);
}

/// Chronological historical milestone for a wonder.
class TimelineEvent {
  final int wonderId;
  final String year;
  final String suffix;
  final String detail;
  const TimelineEvent({required this.wonderId, required this.year, required this.suffix, required this.detail});
}

/// Discoverable Wonderous collectible item.
class CollectibleData {
  final int id;
  final int wonderId;
  final String title;
  final String subtitle;
  final bool rare;
  const CollectibleData(this.id, this.wonderId, this.title, this.subtitle, {this.rare = false});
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
  final String region;
  final String era;
  final String culture;
  final String tagline;
  final String folder;
  final String monument;
  final String subtitle;
  final String location;
  final int bgColor;
  final int fgColor;
  final int skyTint;
  final String quote;
  final String quoteAuthor;
  final String history;
  final String architecture;
  final String geography;
  const WonderData({
    required this.id,
    required this.title,
    required this.region,
    required this.era,
    required this.culture,
    required this.tagline,
    required this.folder, required this.monument, required this.subtitle, required this.location,
    required this.bgColor,
    required this.fgColor,
    required this.skyTint,
    required this.quote,
    required this.quoteAuthor,
    required this.history,
    required this.architecture,
    required this.geography,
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
  '0|Great Pyramid of Giza|Egypt|c. 2560 BCE|Old Kingdom|The oldest of the Seven Wonders and the only one still standing.|Man fears time, yet time fears the pyramids.|Ancient Egyptian Proverb|Commissioned for Pharaoh Khufu during the Fourth Dynasty, the Great Pyramid stood as the tallest human-made monument on Earth for over 3,800 years.|Over 2.3 million limestone and granite blocks were aligned to true north within three-sixtieths of a degree, enclosing the Grand Gallery and King Chamber.|Rising from the limestone Giza Plateau beside the Nile Valley, the necropolis faces the desert horizon just southwest of modern Cairo.|pyramids|pyramids|THE ANCIENT WONDER|CAIRO, EGYPT',
  '1|Great Wall of China|China|700 BCE - 1644 CE|Imperial China|A dragon of stone and brick tracing northern mountain ridges.|He who has not climbed the Great Wall is not a true hero.|Traditional Chinese Saying|Begun as regional rammed-earth ramparts during the Warring States period, the wall was united under Qin Shi Huang and rebuilt in brick by the Ming Dynasty.|Signal watchtowers spaced within sightlines relayed smoke by day and fire by night across passes, garrisons, and crenelated mountain parapets.|Stretching more than 21,000 kilometers from Shanhaiguan on the Bohai Sea across steppe ridges to Jiayuguan in the Gobi Desert.|great_wall_of_china|great-wall|LONGEST STRUCTURE ON EARTH|CHINA',
  '2|Petra|Jordan|c. 312 BCE|Nabataean|The rose-red city half as old as time, carved into sandstone cliffs.|Match me such marvel save in Eastern clime, a rose-red city half as old as time.|John William Burgon|Capital of the Nabataean caravan empire, Petra prospered by linking frankincense and spice routes between Arabia, Egypt, and the Mediterranean.|Master stonecutters carved Al-Khazneh directly top-down into sheer rose sandstone, pairing Hellenistic pediments with hidden desert flash-flood cisterns.|Tucked deep inside the narrow winding gorge of the Siq in southern Jordan, ringed by striated red and ochre Wadi Araba canyons.|petra|petra|THE LOST CITY|MA’AN, JORDAN',
  '3|Colosseum|Italy|70 - 80 CE|Roman Empire|Rome monumental oval amphitheater of travertine arches and vaults.|While the Colosseum stands, Rome shall stand.|Venerable Bede|Built by Emperors Vespasian and Titus as the Flavian Amphitheatre, its inaugural games lasted a hundred days before fifty thousand citizens.|Eighty numbered travertine entrance arches, concrete barrel vaults, and a subterranean hypogeum of lifts moved performers onto the sand arena.|Anchored in the valley between the Palatine, Esquiline, and Caelian hills at the historic heart of ancient Rome.|colosseum|colosseum|THE ICON OF ROME|ROME, ITALY',
  '4|Chichen Itza|Mexico|c. 600 CE|Maya|Astronomical pyramid where the equinox casts a descending serpent.|Stone and shadow keep the calendar of the sky.|Yucatan Inscription Tradition|A thriving center of Maya astronomy, trade, and ceremony across the northern Yucatan lowlands, flourishing between the seventh and twelfth centuries.|The Temple of Kukulcan rises nine stepped terraces with 365 steps total, engineered so equinox sunlight traces a feathered serpent down its balustrade.|Set amid tropical limestone forest in Yucatan, sustained by natural subterranean cenotes including the Sacred Cenote.|chichen_itza|chichen|THE GREAT MAYAN CITY|YUCATAN, MEXICO',
  '5|Machu Picchu|Peru|c. 1450 CE|Inca Empire|Cloud-forest granite citadel suspended between Andean peaks.|High in the clouds, stone fits stone without mortar or seam.|Andean Chronicle|Built under Inca Emperor Pachacuti as a royal estate and sacred sanctuary, preserved undisturbed above the Urubamba gorge for centuries.|Ashlar granite blocks were shaped so tightly that not even a blade fits between seams, allowing walls to flex safely through Andean earthquakes.|Perched 2,430 meters high on a dramatic mountain saddle framed by Huayna Picchu and the winding Urubamba River.|machu_picchu|machu-picchu|CITADEL OF THE INCA|CUSCO REGION, PERU',
  '6|Taj Mahal|India|1632 - 1653 CE|Mughal|An ivory-white marble mausoleum mirrored in tranquil Mughal gardens.|A teardrop on the cheek of eternity.|Rabindranath Tagore|Commissioned by Mughal Emperor Shah Jahan in Agra as an enduring memorial to Mumtaz Mahal, crafted by twenty thousand artisans over two decades.|Makrana white marble inlaid with jasper, jade, and lapis lazuli rises to a double onion dome flanked by four subtly outward-tilted minarets.|Positioned along the southern bank of the Yamuna River in Agra, shifting from dawn rose to midday ivory and moonlit silver.|taj_mahal|taj-mahal|A SYMBOL OF LOVE|AGRA, INDIA',
  '7|Christ the Redeemer|Brazil|1922 - 1931 CE|Art Deco|Soapstone Art Deco monument overlooking Rio from Mount Corcovado.|Open arms welcoming the ocean horizon above Tijuca forest.|Rio de Janeiro Chronicle|Conceived by Brazilian engineer Heitor da Silva Costa and sculpted by Paul Landowski, the 30-meter statue was dedicated atop Corcovado in 1931.|A reinforced concrete skeleton withstands coastal lightning and gales beneath six million hand-glued triangular soapstone mosaic tiles.|Crowning the 710-meter granite peak of Corcovado inside Tijuca National Park, gazing across Guanabara Bay and Sugarloaf Mountain.|christ_the_redeemer|redeemer|A SYMBOL OF PEACE|RIO DE JANEIRO, BRAZIL',
];

List<String> _artifactRows() => const [
  '0|Khufu Limestone Relief|2550 BCE|Sculpture|Egyptian Museum, Cairo|Carved limestone fragment depicting royal offerings and hieroglyphic cartouches from the Fourth Dynasty.',
  '0|Giza Cedar Solar Boat|2500 BCE|Architecture|Grand Egyptian Museum|Full-sized 43-meter ceremonial vessel sealed in a limestone pit beside the south face of the pyramid.',
  '0|Gold Scarab Amulet|2480 BCE|Relic|Metropolitan Museum of Art|Finely inlaid funerary charm symbolizing rebirth and solar protection for the royal afterlife.',
  '1|Ming Beacon Lantern|1520 CE|Relic|National Museum of China|Iron-framed signal lantern hoisted atop ridge watchtowers to warn frontier garrisons at dusk.',
  '1|Qin Terracotta Sentry|210 BCE|Sculpture|Shaanxi History Museum|Life-sized armored infantry figure crafted in clay for the First Emperor necropolis.',
  '1|Stamped Kiln Wall Brick|1490 CE|Architecture|Badaling Wall Museum|Kiln-fired gray brick stamped with its workshop mark and sticky-rice mortar channel.',
  '2|Nabataean Betyl Stele|100 BCE|Sculpture|Petra Museum|Geometric carved sandstone sanctuary block honoring Dushara, guardian deity of the mountains.',
  '2|Terracotta Water Pipe|50 BCE|Architecture|Jordan Archaeological Museum|Interlocking clay conduit engineered to channel spring water kilometers through the Siq.',
  '2|Painted Eggshell Bowl|25 CE|Relic|Petra Museum|Paper-thin Nabataean ceramic bowl brushed with delicate pomegranate and vine motifs.',
  '3|Flavian Marble Capital|80 CE|Architecture|Parco Archeologico del Colosseo|Corinthian travertine and marble column crown from the upper colonnade gallery.',
  '3|Gladiator Bronze Helmet|95 CE|Relic|National Archaeological Museum, Naples|Crested ceremonial arena helm embossed with laurel leaves and civic emblems.',
  '3|Roman Theater Tessera|85 CE|Sculpture|Museo Nazionale Romano|Carved bone seating token inscribed with vomitorium gate and tier numerals.',
  '4|Serpent Head Balustrade|900 CE|Sculpture|Gran Museo del Mundo Maya|Carved limestone Kukulcan serpent head anchoring the northern staircase of El Castillo.',
  '4|Red Jaguar Throne|850 CE|Relic|Chichen Itza Site Museum|Cinnabar-painted stone jaguar inlaid with green jade discs inside the inner temple.',
  '4|Caracol Observatory Lintel|880 CE|Architecture|Museo Nacional de Antropologia|Aligned stone doorway framing Venus horizon sightings from the circular observatory.',
  '5|Intihuatana Sun Stone|1460 CE|Architecture|Machu Picchu Sanctuary|Ritual carved granite gnomon aligned with the solstices atop the sacred plaza.',
  '5|Inca Silver Tumi|1475 CE|Relic|Museo Machu Picchu, Cusco|Crescent ceremonial bronze and silver blade adorned with Andean geometric reliefs.',
  '5|Polychrome Aryballos|1480 CE|Sculpture|Museo Inka, Cusco|Pointed-base terracotta vessel painted with bold diamond bands for highland festivals.',
  '6|Pietra Dura Floral Panel|1645 CE|Architecture|Taj Museum, Agra|White marble slab inlaid with carnelian, malachite, and lapis in blossoming lotus scrollwork.',
  '6|Mughal Jade Wine Cup|1640 CE|Relic|National Museum, New Delhi|Translucent pale nephrite vessel carved with acanthus leaves and delicate gilded rim.',
  '6|Calligraphic Arch Relief|1648 CE|Sculpture|Taj Museum, Agra|Black onyx Thuluth calligraphy scaled upward so every line reads evenly from below.',
  '7|Soapstone Mosaic Tile|1930 CE|Architecture|Museu Historico Nacional, Rio|Triangular steatite tile cut by local volunteers to weather coastal wind and salt rain.',
  '7|Landowski Clay Maquette|1926 CE|Sculpture|Paris Studio Archive|Original four-meter plaster and clay study modeling the monumental Art Deco folds.',
  '7|Corcovado Cogwheel Badge|1931 CE|Relic|Trem do Corcovado Archive|Commemorative brass crest from the electric mountain railway that hauled concrete to the peak.',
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

List<CollectibleData> allCollectibles() => const [
  CollectibleData(0, 0, 'Tura Casing Stone', 'Polished white limestone wedge from the outer mantle'),
  CollectibleData(1, 0, 'Copper Chisel', 'Fourth Dynasty mason tool hardened with arsenic bronze'),
  CollectibleData(2, 0, 'Canopic Seal', 'Alabaster funerary seal inscribed with royal titulary'),
  CollectibleData(3, 1, 'Garrison Jade Token', 'Carved pass tally granting entry through Shanhaiguan gate'),
  CollectibleData(4, 1, 'Bronze Crossbow Trigger', 'Precision-cast Han frontier mechanism'),
  CollectibleData(5, 1, 'Beacon Flint Pouch', 'Iron striker and tinder carried by tower sentries'),
  CollectibleData(6, 2, 'Rose Sandstone Medallion', 'Striated cliff relief fragment from the Siq'),
  CollectibleData(7, 2, 'Incense Caravan Coin', 'Silver drachm minted under King Aretas IV'),
  CollectibleData(8, 2, 'Nabataean Oil Lamp', 'Molded clay desert lamp with floral volutes'),
  CollectibleData(9, 3, 'Bone Gate Token', 'Numbered Roman entry pass for Arch XLIV'),
  CollectibleData(10, 3, 'Travertine Keystone', 'Carved limestone wedge locking an arcade vault'),
  CollectibleData(11, 3, 'Flavian Sestertius', 'Bronze commemorative coin depicting the amphitheater'),
  CollectibleData(12, 4, 'Jade Equinox Disc', 'Polished green stone inlaid on ceremonial regalia'),
  CollectibleData(13, 4, 'Obsidian Star Blade', 'Volcanic glass calendar engraving tool'),
  CollectibleData(14, 4, 'Maya Glyph Tablet', 'Limestone block bearing a solar cycle date'),
  CollectibleData(15, 5, 'Quipu Knotted Cord', 'Spun alpaca recording cords used by Inca scribes'),
  CollectibleData(16, 5, 'Granite Plumb Bob', 'Carved stone weight ensuring seismic wall batter'),
  CollectibleData(17, 5, 'Andean Condor Pin', 'Hammered silver tupu clasp from the Sacred Valley'),
  CollectibleData(18, 6, 'Lapis Inlay Petal', 'Hand-cut gemstone tile from a floral dado'),
  CollectibleData(19, 6, 'Makrana Marble Sample', 'Translucent white quarry stone glowing in warm sun'),
  CollectibleData(20, 6, 'Brass Astrolabe Dial', 'Mughal astronomer plate aligning the charbagh axis'),
  CollectibleData(21, 7, 'Steatite Tile Triangle', 'Weatherproof pale green soapstone mosaic piece'),
  CollectibleData(22, 7, 'Art Deco Blueprint', 'Structural drawing of the 28-meter arm span'),
  CollectibleData(23, 7, 'Summit Railway Ticket', '1931 inaugural Corcovado cog-train pass'),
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
    id: id, title: _field(c, 1), region: _field(c, 2), era: _field(c, 3), culture: _field(c, 4), tagline: _field(c, 5),
    bgColor: p.bg, fgColor: p.fg, skyTint: p.sky,
    quote: _field(c, 6), quoteAuthor: _field(c, 7), history: _field(c, 8), architecture: _field(c, 9), geography: _field(c, 10),
    folder: _field(c, 11), monument: _field(c, 12), subtitle: _field(c, 13), location: _field(c, 14),
  );
}

ArtifactData _parseArtifact(List<String> c) =>
    ArtifactData(_intField(c, 0), _field(c, 1), _field(c, 2), _field(c, 3), _field(c, 4), _field(c, 5));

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
    Error(message: _) => _parseWonder('0|Great Pyramid of Giza|Egypt|c. 2560 BCE|Old Kingdom||||||||||'),
  };
}

/// Artifacts belonging to wonder `wonderId`.
List<ArtifactData> artifactsFor(int wonderId) =>
    filterList(_parseRows(_artifactRows(), _parseArtifact), (a) => a.wonderId == wonderId);

/// Historical milestones belonging to wonder `wonderId`.
List<TimelineEvent> eventsFor(int wonderId) =>
    filterList(_parseRows(_eventRows(), _parseEvent), (e) => e.wonderId == wonderId);

/// Collectibles belonging to wonder `wonderId`.
List<CollectibleData> collectiblesFor(int wonderId) =>
    filterList(allCollectibles(), (c) => c.wonderId == wonderId);

/// Whether `ids` already contains collectible `id`.
bool hasCollectible(List<int> ids, int id) =>
    foldList(ids, false, (found, item) => found || item == id);

/// Adds `id` to `ids` when not yet discovered.
List<int> markCollectible(List<int> ids, int id) =>
    hasCollectible(ids, id) ? ids : listAppend(ids, id);
