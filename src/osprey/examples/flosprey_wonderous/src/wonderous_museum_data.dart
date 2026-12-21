// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousMuseumData

/// Wonderous highlight and collectible IDs in upstream order, with Open Access catalog data from The Met.
class MuseumObject {
  final int wonderId;
  final String id;
  final String title;
  final String icon;
  final String date;
  final String culture;
  final String medium;
  final String classification;
  final bool hasImage;

  const MuseumObject(this.wonderId, this.id, this.title, this.icon, this.date,
    this.culture, this.medium, this.classification, this.hasImage);

  String get image => 'assets/images/met/$id.jpg';
}

const String albumenGlass = "Albumen silver print from glass negative";
const String stoneSculpture = "Stone Sculpture";
const String earlyFifteenth = "early 15th century";
const String incaPeriod = "1400–1535 CE";
const String firstCentury = "ca. 1st century CE";

List<MuseumObject> museumObjects() => const [
  MuseumObject(4, "503940", "Double Whistle", "highlight", "7th–9th century", "Mayan", "Pottery, paint", "Aerophone-Whistle Flute", true),
  MuseumObject(4, "312595", "Seated female figure", "highlight", "700–800 CE", "Maya", "Ceramic", "Ceramics-Musical Instruments", true),
  MuseumObject(4, "310551", "Censer Support", "highlight", "mid-7th–9th century", "Maya", "Ceramic", "Ceramics-Sculpture", true),
  MuseumObject(4, "316304", "Tripod Plate", "highlight", "9th–10th century", "Maya", "Ceramic", "Ceramics-Containers", true),
  MuseumObject(4, "313151", "Figure with conical headdress and shield", "highlight", "600–800 CE", "Maya", "Ceramic, pigment", "Ceramics-Musical Instruments", true),
  MuseumObject(4, "310480", "Head of a Rain God", "highlight", "10th–11th century", "Maya", "Fossiliferous limestone", "Stone-Sculpture", true),
  MuseumObject(7, "764815", "[Porter with Flowers, Brazil]", "highlight", "ca. 1870", "", albumenGlass, "Photographs", true),
  MuseumObject(7, "502019", "Strung Rattle", "highlight", "19th century", "Native American (Brazilian)", "fruit or nut shells, fiber rope, cord", "Idiophone-Shaken-rattle", true),
  MuseumObject(7, "764814", "[Studio Portrait: Two Males Wearing Hats and Ponchos, Brazil]", "highlight", "1864–66", "", "Albumen silver print", "Photographs", true),
  MuseumObject(7, "764816", "[Studio Portrait: Female Street Vendor Seated Wearing Turban, Brazil]", "highlight", "1864–66", "", "Albumen silver print", "Photographs", true),
  MuseumObject(7, "501319", "Pluriarc", "highlight", "late 19th century", "African American (Brazil - Afro-Brazilian?)", "", "Chordophone-Musical Bow", true),
  MuseumObject(3, "251350", "Marble portrait of a young woman", "highlight", "150–175 CE", "Roman", "Marble", stoneSculpture, true),
  MuseumObject(3, "255960", "Silver mirror", "highlight", "4th century CE", "Roman", "Silver", "Gold and Silver", true),
  MuseumObject(3, "247993", "Marble portrait of the emperor Augustus", "highlight", "ca. 14–37 CE", "Roman", "Marble", stoneSculpture, true),
  MuseumObject(3, "250464", "Terracotta medallion", "highlight", "late 2nd–early 3rd century CE", "Roman", "Terracotta", "Vases", true),
  MuseumObject(3, "251476", "Marble head and torso of Athena", "highlight", "1st–2nd century CE", "Roman", "Marble, Pentelic", stoneSculpture, true),
  MuseumObject(3, "255960", "Silver mirror", "highlight", "4th century CE", "Roman", "Silver", "Gold and Silver", true),
  MuseumObject(1, "79091", "Cape", "highlight", "second half 16th century", "French", "silk, gilt thread", "", true),
  MuseumObject(1, "781812", "Censer in the form of a mythical beast", "highlight", "early 17th century", "China", "Porcelain painted in underglaze blue (Jingdezhen ware)", "Ceramics", true),
  MuseumObject(1, "40213", "Dish with peafowls and peonies", "highlight", earlyFifteenth, "China", "Carved red lacquer", "Lacquer", true),
  MuseumObject(1, "40765", "Base for a mandala", "highlight", "first half 15th century", "China", "Cloisonné enamel", "Cloisonné", true),
  MuseumObject(1, "57612", "Bodhisattva Manjushri", "highlight", "", "China", "Gilt copper alloy", "Sculpture", true),
  MuseumObject(1, "666573", "Tripod incense burner with lid", "highlight", earlyFifteenth, "China", "Cloisonné and champlevé enamel", "Cloisonné", true),
  MuseumObject(5, "313295", "Beaker with face", "highlight", incaPeriod, "Inca", "Silver", "Metal-Containers", true),
  MuseumObject(5, "316926", "Feathered Bag", "highlight", "15th–early 16th century", "Inca", "Cotton, feathers", "Textiles-Featherwork", true),
  MuseumObject(5, "309944", "Miniature female effigy", "highlight", incaPeriod, "Inca", "Gold-silver alloy", "Sculpture-Sheet metal", true),
  MuseumObject(5, "309436", "Stirrup Spout Bottle with Felines", "highlight", "4th–7th century", "Moche", "Ceramic, pigment", "Ceramics-Containers", true),
  MuseumObject(5, "309960", "Miniature camelid effigy", "highlight", incaPeriod, "Inca", "Silver, gold, copper alloy", "Metalwork-Sculpture", true),
  MuseumObject(5, "316873", "Temple Model", "highlight", "1400–1521", "Mexica (Aztec)", "Ceramic", "Ceramics-Sculpture", true),
  MuseumObject(2, "325900", "Unguentarium", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "325902", "Cooking pot", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "325919", "Lamp", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "325884", "Bowl", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "325887", "Small lamp", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "325891", "Male figurine", "highlight", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(0, "543864", "Guardian Figure", "highlight", "ca. 1919–1885 B.C.", "", "Cedar wood, plaster, paint", "", true),
  MuseumObject(0, "546488", "Relief fragment", "highlight", "ca. 1981–1640 B.C.", "", "Limestone, possibly bituminous marble", "", true),
  MuseumObject(0, "557137", "Ring with Uninscribed Scarab", "highlight", "ca. 1850–1640 B.C.", "", "Turquoise", "", true),
  MuseumObject(0, "543900", "Nikare as a scribe", "highlight", "ca. 2420–2389 BCE or later", "", "Granite, paint", "", true),
  MuseumObject(0, "543935", "Seated Statue of King Menkaure", "highlight", "ca. 2490–2472 BCE", "", "Indurated limestone", "", true),
  MuseumObject(0, "544782", "Floral collar from Tutankhamun's Embalming Cache", "highlight", "ca. 1328–1318 BCE", "", "Papyrus, olive leaves, persea leaves, nightshade berries, celery (?), faience, linen dyed red", "", true),
  MuseumObject(6, "453341", "Mango-Shaped Flask", "highlight", "mid-17th century", "", "Rock crystal; set with gold, enamel, rubies, and emeralds", "Stone", true),
  MuseumObject(6, "453243", "Base for a Water Pipe (Huqqa) with Irises", "highlight", "late 17th century", "", "Zinc alloy; cast, engraved, inlaid with brass (bidri ware)", "Metal", true),
  MuseumObject(6, "73309", "Plate", "highlight", "mid-16th–17th century", "India (Gujarat)", "Mother-of-pearl with copper alloy base (underside) and rim frame", "Shell", true),
  MuseumObject(6, "24932", "Helmet", "highlight", "18th century", "Indian, Mughal", "Steel, brass, gold, textile, metallic thread", "Helmets", true),
  MuseumObject(6, "56230", "Jewelled plate", "highlight", "18th–19th century", "India", "Jade (nephrite) with gold and semiprecious stone inlays", "Jade", true),
  MuseumObject(6, "35633", "Shirt of Mail and Plate of Emperor Shah Jahan (reigned 1624–58)", "highlight", "dated A.H. 1042/1632–33 CE", "Indian", "Steel, iron, gold, leather", "Mail", true),
  MuseumObject(4, "701645", "Pendant", "jewelry", "600–700 CE", "Maya", "Jadeite, pigment", "Stone-Ornaments", true),
  MuseumObject(4, "310555", "Bird ornament", "jewelry", "600–800 CE", "Maya", "Shell", "Shell-Ornaments", true),
  MuseumObject(4, "286467", "La Prison, à Chichen-Itza", "picture", "1857–89", "", albumenGlass, "Photographs", true),
  MuseumObject(7, "501302", "Engraved Horn", "statue", "late 19th century", "Brazilian", "Horn", "Aerophone-Lip Vibrated-horn", true),
  MuseumObject(7, "157985", "Fixed fan", "jewelry", "1865–75", "Brazilian", "feathers, beetles, bone", "", true),
  MuseumObject(7, "227759", "Handkerchiefs (one of two)", "textile", "ca. 1850", "Brazilian", "", "", true),
  MuseumObject(3, "245376", "Glass hexagonal amphoriskos", "vase", "1st half of 1st century CE", "Roman", "Glass", "Glass", true),
  MuseumObject(3, "256570", "Bronze plaque of Mithras slaying the bull", "statue", "mid-2nd–early 3rd century CE", "Roman", "Bronze", "Bronzes", true),
  MuseumObject(3, "286136", "Interno del Colosseo", "picture", "1850s", "", albumenGlass, "Photographs", true),
  MuseumObject(1, "39918", "Biographies of Lian Po and Lin Xiangru", "scroll", "ca. 1095", "China", "Handscroll; ink on paper", "Calligraphy", true),
  MuseumObject(1, "39666", "Jar with dragon", "vase", earlyFifteenth, "China", "Porcelain painted with cobalt blue under transparent glaze (Jingdezhen ware)", "Ceramics", true),
  MuseumObject(1, "39735", "Panel with Peonies and Butterfly", "textile", "late 14th–15th century", "China", "Silk needle-loop embroidery over gilt metal strips on silk satin damask", "Textiles-Embroidered", true),
  MuseumObject(5, "308120", "Tunic", "textile", "1460–1540", "Inca", "Camelid hair, cotton", "Textiles-Woven", true),
  MuseumObject(5, "309960", "Miniature camelid effigy", "statue", incaPeriod, "Inca", "Silver, gold, copper alloy", "Metalwork-Sculpture", true),
  MuseumObject(5, "313341", "Double Bowl", "vase", "", "", "", "", false),
  MuseumObject(2, "322592", "Camel and riders", "statue", "ca. 1st century BCE–1st century CE", "Nabataean", "Silver", "", true),
  MuseumObject(2, "325918", "Vessel", "vase", firstCentury, "Nabataean", "Ceramic", "", true),
  MuseumObject(2, "326243", "Open bowl", "vase", "ca. 1st century BCE–1st century CE", "Nabataean", "Ceramic, paint", "", true),
  MuseumObject(0, "546510", "Two papyrus fragments", "scroll", "ca. 1981–1640 B.C.", "", "Papyrus, ink", "", true),
  MuseumObject(0, "543896", "Fragmentary Face of King Khafre", "statue", "ca. 2520–2494 BCE", "", "Travertine (Egyptian alabaster)", "", true),
  MuseumObject(0, "545728", "Jewelry Elements", "jewelry", "ca. 1878–1805 B.C.", "", "Gold, carnelian, lapis lazuli", "", true),
  MuseumObject(6, "24907", "Dagger with Scabbard", "jewelry", "1605–27", "Indian, Mughal", "Steel, iron, gold, rubies, emeralds, glass, wood, textile", "Daggers", true),
  MuseumObject(6, "453183", "The House of Bijapur", "picture", "ca. 1680", "", "Ink, opaque watercolor, gold, and silver on paper", "Codices", true),
  MuseumObject(6, "453983", "Panel of Nasta'liq Calligraphy", "scroll", "mid-17th century", "", "Black ink on marbled paper", "Codices", true),
];

List<MuseumObject> wonderHighlights(int wonderId) =>
    filterList(museumObjects(), (item) => item.wonderId == wonderId && item.icon == 'highlight');

List<MuseumObject> wonderCollectibles(int wonderId) =>
    filterList(museumObjects(), (item) => item.wonderId == wonderId && item.icon != 'highlight');
