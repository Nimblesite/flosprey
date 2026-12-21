// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousCatalog

import 'wonderous_index_entry.dart';
import 'wonderous_catalog_0.dart';
import 'wonderous_catalog_1.dart';
import 'wonderous_catalog_2.dart';
import 'wonderous_catalog_3.dart';
import 'wonderous_catalog_4.dart';
import 'wonderous_catalog_5.dart';
import 'wonderous_catalog_6.dart';
import 'wonderous_catalog_7.dart';
import 'wonderous_museum_data.dart';
import 'wonderous_world.dart';

String _catalog(int wonder) => switch (wonder) {
  0 => catalog0(),
  1 => catalog1(),
  2 => catalog2(),
  3 => catalog3(),
  4 => catalog4(),
  5 => catalog5(),
  6 => catalog6(),
  _ => catalog7(),
};

int catalogStart(int wonder) => switch (wonder) {
  0 => -2800, 1 => -700, 2 => -500, 3 => 0, 4 => 500, 5 => 1200, _ => 1600,
};

int catalogEnd(int wonder) => switch (wonder) {
  0 => -2300, 1 => 1650, 2 || 3 => 500, 4 => 1600, 5 || 6 => 1700, _ => 2100,
};

String _field(List<String> fields, int index) => switch (listGet(fields, index)) {
  Success(value: final value) => value,
  Error(message: _) => '',
};

ArtifactIndexEntry _readEntry(String row) {
  final fields = switch (split(row, '\t')) {
    Success(value: final columns) => columns,
    Error(message: _) => const <String>[],
  };
  final year = switch (parseInt(_field(fields, 0))) {
    Success(value: final value) => value,
    Error(message: _) => 0,
  };
  return ArtifactIndexEntry(year, _field(fields, 1), _field(fields, 2), _field(fields, 3));
}

List<ArtifactIndexEntry> artifactIndex(int wonder) =>
    mapList(filterList(lines(_catalog(wonder)), (line) => line != ''), _readEntry);

String _delimiter(String value, String mark) => switch (replace(value, mark, ' ')) {
  Success(value: final replaced) => replaced,
  Error(message: _) => value,
};

String _terms(String value) => foldList(['|', ',', '.', '(', ')', ':', ';', '/', '-', '–'],
  toLowerCase(value), _delimiter);

List<ArtifactIndexEntry> catalogQuery(List<ArtifactIndexEntry> entries, String text) {
  final query = trim(_terms(text));
  if (query == '') return entries;
  return filterList(entries, (item) {
    final terms = ' ${_terms(item.title)} ${_terms(item.keywords)} ';
    return contains(terms, ' $query ') || contains(terms, ' ${query}s ');
  });
}

List<ArtifactIndexEntry> catalogYears(List<ArtifactIndexEntry> entries, int start, int end) =>
  filterList(entries, (entry) => entry.year >= start && entry.year <= end);

MuseumObject catalogObject(ArtifactIndexEntry item, int wonder) {
  final matches = filterList(museumObjects(), (object) => object.id == item.id);
  return switch (listGet(matches, 0)) {
    Success(value: final object) => object,
    Error(message: _) => MuseumObject(wonder, item.id, item.title, 'catalog', yearLabel(item.year),
      '', '', '', contains(_catalogPhotoIds, '|${item.id}|')),
  };
}

List<String> catalogSuggestions(int wonder) => switch (split(_suggestions(wonder), "\t")) {
  Success(value: final suggestions) => suggestions,
  Error(message: _) => [],
};

String _suggestions(int wonder) => switch (wonder) {
  0 => """maatkare\tcylinder\tseal\tiii\tshabti\talloy\ttravertine\tfaience\tjasper\tabumeh\tseneb\timpressed\tstela\tclay\tkhasekhemwy\tabu\troyal\tglass\tfragment\tbronzes\trelief\tred\tbronze\tsteatite\tegyptian\thorus\tblack\tlower\twood\tisis\tupper\tscarab\tjar\tpendant\tamenhotep\tpsamtik\tstatue\tptah\ttemple\tnesut\tgod\tplaque\tfigure\tman\tamun\tgreywacke\tmodel\tleaf\tgoddess\tcopper\tmiscellaneous\tlion\tsilver\tmeh\tking\tcone\tlinen\tseker\tstanding\tivory\tgroup\tglazed\tquartzite\tdwarf\tfunerary\tpaint\tlimestone\tsealing\tgranite\tstatuette\tamulet\twoman\timage\tdepicting\tunfired\tbity\talabaster\ttreasurer\tpottery\tdocument\tmud\tegypt\tgold\tname\tbone\tcarnelian\thead\tpataikos\tblock\tpair\tinscribed""",
  1 => """longquan\tbodhisattva\thorn\tfigure\tmirror\tmythical\tjingdezhen\tfigures\tmodel\tbirds\tmirrors\tsample\tstand\tcopper\ttomb\tarchitectural\tceladon\talloy\tsilver\tware\tcolored\tincense\tsculpture\tearthenware\tsancai\tincised\tink\tcolor\tceramics\tvase\tcloisonn\trhinoceros\tdragons\tgreen\tfloral\ttool\tcarving\tivory\toverglaze\tset\tvessel\tglass\tdragon\twhite\tcobalt\tcup\tshape\tlimestone\tfragment\tbrush\tpeach\tmeiping\tdecoration\tnephrite\tlead\tchinese\tred\tgilt\tlotus\tbronze\tivories\tjade\twater\tdish\tporcelain\tflowers\tblack\tbottle\twood\tdesign\tpottery\tpaintings\tbloom\tpainted\tgold\tjar\tpolychrome\tbottles\tsnuff\tseated\tbox\tbuddha\tunderglaze\ttraces\tpigment\tenamel\tmetalwork\tstopper\tbrown\tburner\tcovered\tfurniture\tgarden\tgilding\tbowl\tpair\tenamels\tblue\ttransparent\tgourd\tscene\tstoneware\tglaze""",
  2 => """stamp\tfigure\tcylinder\tmembranophone\tseal\tcopper\tmolded\tbrass\tdagger\talloy\tsilver\tslip\tanimal\tstone\topaque\tsculpture\tearthenware\tincised\tink\tjambiya\tpaper\tceramics\tjasper\tmetal\tunguentarium\tceramic\tstonepaste\tleather\tgreen\tnude\tfolio\tglazed\tsherd\tvessel\twhite\tchordophone\tfragment\tbook\tlute\tdecoration\theaded\tfemale\tcodices\tillustrated\tscaraboid\tdrum\tshahnama\tjewelry\tbronze\tsteatite\tporcelain\tplucked\twood\tcultic\tkings\tpainted\tgold\twatercolor\tquartz\tscarab\tsteel\tlamp\tmanuscript\tdaggers\tsplash\thead\tsheath\tjug\tbowl\tscene""",
  3 => """marble\twall\tmosaic\tornament\tmiscellaneous\tpentelic\tgrotesque\tdenarius\tamphora\thandle\tsilver\tterracotta\tstone\tsculpture\tphallic\turn\tcinerary\tvase\tbeaker\tivory\tfresco\tglass\tcup\tshape\tfragment\taureus\tdecoration\tsestertius\tcoins\tperfume\tstatuette\tgems\tamulet\tbronzes\tdrinking\trelief\tbarbotine\tbronze\temperor\tvilla\tbottle\tintaglio\tinlay\tfragmentary\tribbed\tpaintings\tgold\tjar\tinscription\tlamp\tbone\thead\tpainting\tflask\tstatue\timperial\tjug\tterracottas\tbowl\tvases\tportrait""",
  4 => """stamp\tyoke\thacha\tgod\tmale\tfemale\tserpentine\tfigure\tandesite\tcylindrical\tchisel\tearflare\tcinnabar\trelief\tmodel\tplate\tornament\tred\tcenser\tjade\tslip\tgold\timplements\tmusical\tjar\tstone\tsculpture\tpendant\trattle\tmonkey\tseated\tmythological\tbeads\tceramics\tornaments\tpigment\tinstruments\tdeity\thead\tceramic\tshell\tcontainers\tflint\tbird\tbead\tochre\tcarved\tjadeite\tface\ttripod\ttubular\tvessel\tcelt\tbowl\teagle\tpaint\tlimestone\tscene\tlid""",
  5 => """hat\tfigure\tearflare\tprosopis\tfiber\tornament\tpaccha\tcopper\tfeline\tbronze\tcanopa\tcostumes\tdish\ttomb\tlime\tminiature\ttop\twood\tbottle\tgilded\tinlay\ttumi\talloy\tsilver\tpin\tslip\tresin\twarrior\twoven\ttupu\tgold\timplements\ttunic\tstirrup\tvotive\tjar\tcamelid\tstone\tsculpture\tspoon\tcornered\tknife\tsheet\tceramics\tturquoise\tornaments\tpigment\teffigy\tmetal\tprofile\tpost\thead\tspout\tpigmented\tsling\tcast\tceramic\tcotton\tshell\tbeaker\thammered\tcontainers\tkero\tbird\tdouble\tescallonia\ttextiles\tceremonial\thair\tbag\tstaff\ttapestry\tvessel\tfunerary\tfeathers\tpaint\tdisk\tfragment\tcontainer""",
  6 => """shrine\tdagger\talloy\tstone\tsculpture\tink\tpaper\talbum\tleather\tkatar\tfolio\ttextiles\tsandstone\tfragment\tsemiprecious\tcoins\tillustrated\trelief\tred\tsilk\tbronze\tjade\tblack\twood\tinlay\tpaintings\tpainted\tsteel\tmanuscript\tbuddha\tcrystal\tmetalwork\tpainting\tbowl\tportrait\tinlays\tplaque\tfigure\tvishnu\trubies\tleaf\tgoddess\tcopper\tshah\tbrass\tlion\tcoin\tseries\tsilver\tterracotta\tkrishna\tking\topaque\tlakshmi\tmetal\tiron\tblade\tstanding\tivory\trock\tkhanjar\tshape\truby\tshiva\tcodices\tnephrite\tstele\tivories\tganesha\tgold\twatercolor\tdyed\tseated\tbox\tdaggers\tinlaid\thead\temerald\tarmor\ttextile\tsheath\tvelvet\tpair\tjahan""",
  7 => """ivory\tblown\tcane\thole\tvibrated\taerophone\tblow\tfan\tflute\tbamboo\tlip""",
  _ => "",
};

int _above(int a, int b) => a > b ? a : b;
int _below(int a, int b) => a < b ? a : b;

ArtifactYearRange searchRange(int action, int wonder, int start, int end) => switch (action) {
  2 => ArtifactYearRange(_above(timelineOrigin, satSub(start, 100)), end),
  3 => ArtifactYearRange(_below(end, satAdd(start, 100)), end),
  4 => ArtifactYearRange(start, _above(start, satSub(end, 100))),
  5 => ArtifactYearRange(start, _below(timelineLimit, satAdd(end, 100))),
  6 => ArtifactYearRange(catalogStart(wonder), catalogEnd(wonder)),
  _ => ArtifactYearRange(start, end),
};

const String _catalogPhotoIds = "|122579|214310|215298|22100|227758|23725|239941|245682|246452|246537|247446|247469|249380|249429|250355|250775|253338|254634|307475|307634|309389|309397|309540|310589|310702|313287|313336|314528|315035|315611|316846|317101|317247|317266|317275|317430|317712|317885|318338|318339|323925|324246|324251|324255|325889|325894|325897|325898|325911|326693|327499|37854|39623|39639|40695|40738|42711|42716|42723|42742|43350|44419|444857|448257|453188|454738|543890|543902|543994|547426|547432|547738|548225|551010|552017|570769|";
