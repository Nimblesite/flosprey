// Copyright (c) 2022 gskinner.com (MIT); Osprey port Copyright (c) 2026 NIMBLESITE PTY LTD, Australia (MIT).
// osprey: namespace=flutter_app
// osprey: module=WonderousLocale

String _localeFile(String folder) => '$folder/org.ospreylang.wonderous.locale';

bool _systemUsesChinese() => switch (env('FLOSPREY_HOST_LANGUAGE')) {
  Success(value: final language) => startsWith(toLowerCase(language), 'zh'),
  Error(message: _) => false,
};

bool loadChinese(String folder) => folder == '' ? _systemUsesChinese() : switch (readFile(_localeFile(folder))) {
  Success(value: final value) => value == 'zh' || (value != 'en' && _systemUsesChinese()),
  Error(message: _) => _systemUsesChinese(),
};

bool saveChinese(String folder, bool chinese) => folder == '' ? chinese : switch (
  writeFile(_localeFile(folder), chinese ? 'zh' : 'en')) {
    Success(value: _) => chinese,
    Error(message: _) => !chinese,
  };

String localeButton(bool chinese) => chinese ? 'English' : '简体中文';

String wonderCopy(bool chinese, String english) => !chinese ? english : switch (english) {
  'Explore the timeline' => '探索历史年表',
  'View your collection' => '观看您的收藏',
  'About this app' => '关于这个应用程序',
  'A visual showcase of eight wonders of the world.' => 'Wonderous是世界八大奇迹的视觉展示。',
  'Journey to the past' => '穿越过去之旅',
  'Navigate the intersection of time, art, and culture.' => '浏览时光、艺术和文化的交汇处。',
  'Explore places' => '探索名胜古迹',
  'Uncover remarkable human-made structures from around the world.' => '发掘世界各地非凡的人造建筑。',
  'Discover artifacts' => '发现文物',
  'Learn about cultures throughout time by examining things they left behind.' => '研究历史文物，了解历史文化',
  'Swipe left to continue' => '向左滑动以继续浏览',
  'Could not save. Tap to retry.' => '无法保存。请点按重试。',
  'About' => '信息和历史',
  'Photos' => '照片库',
  'ARTIFACTS' || 'Artifacts' => '文物',
  'Timeline' => '事件',
  'Global Timeline' || 'OPEN GLOBAL TIMELINE' => '世界历史年表',
  'Prehistory' => '史前时代',
  'Classical Era' => '古典时代',
  'Early Modern Era' => '早期现代',
  'Modern Era' => '现代',
  'Collection' => '收藏',
  'Artifact Discovered' => '已发现的文物',
  'view in my collection' => '在收藏里观看文物',
  'Back' => '返回',
  'Browse all artifacts' => '游览所有文物',
  'BROWSE ARTIFACTS' => '游览文物',
  'No artifacts found' => '未能搜到文物',
  'Search artifacts' => '搜索词',
  'Timeframe' => '日期范围',
  'Clear' => '清除',
  'Reset dates' => '重置日期范围',
  'SUGGESTIONS' => '建议',
  'Image unavailable' => '图片不可用',
  'Date' => '日期',
  'Culture' => '文化',
  'Medium' => '类型',
  'Classification' => '级别',
  'The Metropolitan Museum of Art' => '纽约大都会艺术博物馆',
  'FACTS & HISTORY' => '历史与细节',
  'CONSTRUCTION' => '建造',
  'LOCATION' => '地理位置',
  'BCE' => '公元前',
  'CE' => '公元后',
  _ => english,
};

String wonderYear(bool chinese, int year) {
  if (chinese) return year < 0 ? '公元前${satSub(0, year)}年' : '公元后${year}年';
  return year < 0 ? '${satSub(0, year)} BCE' : '$year CE';
}

String wonderResults(bool chinese, int found, int total) =>
  chinese ? '找到 $found 件文物（共 $total 件）' : '$found of $total artifacts';

String wonderName(bool chinese, int id, String english) => !chinese ? english : switch (id) {
  0 => '吉薩金字塔', 1 => '万里长城', 2 => '佩特拉', 3 => '罗马斗兽场',
  4 => '奇琴伊察', 5 => '马丘比丘', 6 => '泰姬陵', 7 => '救世基督像', _ => english,
};

String worldEventCopy(bool chinese, int year, String english) => !chinese ? english : switch (year) {
  -2900 => "埃及人第一次使用莎草纸",
  -2700 => "埃及古王国开始",
  -2600 => "玛雅文化出现在尤卡坦半岛",
  -2560 => "吉萨大金字塔在胡夫法老统治时期完成",
  -2500 => "猛犸象灭绝",
  -2200 => "巨石阵完成",
  -2000 => "马的驯化成功",
  -1800 => "字母文字的出现",
  -890 => "荷马完成《伊利亚特》和《奥德赛》",
  -776 => "最早记载的古代奥运会",
  -753 => "罗马的创始",
  -447 => "雅典的帕台农神庙开始建造",
  -427 => "希腊哲学家柏拉图的诞生",
  -322 => "亚里士多德去世(61岁)，历史上第一位真正的科学家",
  -200 => "纸在中国汉代发明",
  -44 => "凯撒之死; 罗马帝国建立",
  -4 => "耶稣基督的诞生",
  43 => "罗马帝国征服不列颠",
  79 => "庞贝城被维苏威火山摧毁",
  455 => "罗马帝国的衰落",
  500 => "蒂卡尔成为第一座伟大的玛雅都市",
  632 => "伊斯兰教创始人穆罕默德 (61岁) 逝世",
  793 => "维京人第一次入侵不列颠",
  800 => "火药在中国唐代发明",
  1001 => "莱夫·埃里克松于公元1001年冬天定居在今天的加拿大东部",
  1077 => "伦敦塔开始建造",
  1117 => "牛津大学成立",
  1199 => "欧洲人最早使用指南针",
  1227 => "成吉思汗去世(65岁)",
  1337 => "英法两国为争夺统治权展开了百年战争",
  1347 => "黑死病的第一例；到最后，这场瘟疫将使欧洲50%的人口灭绝",
  1428 => "阿兹特克帝国在墨西哥的诞生",
  1439 => "约翰内斯·古腾堡发明了印刷机",
  1492 => "克里斯托弗·哥伦布到达了新大陆",
  1760 => "工业革命的开始",
  1763 => "瓦特蒸汽机的发明",
  1783 => "美国独立战争结束，脱离大英帝国",
  1789 => "法国革命开始",
  1914 => "第一次世界大战",
  1929 => "黑色星期二，大萧条的开始",
  1939 => "第二次世界大战",
  1957 => "苏联发射斯普特尼克1号",
  1969 => "阿波罗11号在月球着陆",
  _ => english,
};

String wonderEventCopy(bool chinese, int wonder, String year, String english) =>
  !chinese ? english : switch ("$wonder/$year") {
    "4/600" => "奇琴伊察在早期古典时期末期成为当地的重要城市",
    "4/832" => "最早的象形文字在奇琴伊察发现",
    "4/998" => "最后在奥萨里奥神庙记录的日期",
    "4/1100" => "奇琴伊察作为地区中心的衰落",
    "4/1527" => "西班牙征服者弗朗西斯科·德·蒙特霍入侵",
    "4/1535" => "西班牙人被赶出尤卡坦半岛",
    "7/1850" => "天主教祭司佩德罗·玛丽亚·博斯提议在科尔科瓦多山上建一座基督教纪念碑，但该项目未获批准。",
    "7/1921" => "罗马天主教总教区提出了一项新计划。在里约热内卢的市民向总统请愿后，该计划最终获得批准。",
    "7/1922" => "为了纪念巴西从葡萄牙独立，雕像的地基被隆重布置",
    "7/1926" => "在巴西艺术家和工程师通过竞赛选择并修改了最初的设计后，建筑正式开始施工。",
    "7/1931" => "雕像的建造完成，高98英尺，臂展92英尺。",
    "7/2006" => "为了纪念雕像的75周年，雕像基座上的一座小教堂被用来供奉阿帕雷西达圣母。",
    "3/70" => "罗马斗兽场在韦斯巴芗统治时期开始建造，位于前四位皇帝的私人湖泊之上。这样做是为了使罗马从他们的暴虐统治中复兴。",
    "3/82" => "在图密善的统治下，最上层建成，场地整个结构正式完成。",
    "3/1140" => "Franangipane 和 Annibaldi 贵族家族将斗兽场改造成了堡垒。斗兽场也曾一度被用作教堂。",
    "3/1490" => "教皇亚历山大六世允许斗兽场用作采石场，用于储存和回收建筑材料。",
    "3/1829" => "在经历了一千多年的破败和破坏之后，罗马斗兽场正式开始了保护工作。教皇庇护八世特别致力于这项工程。",
    "3/1990" => "罗马斗兽场进行了修复工程，以确保它仍然是罗马的主要旅游景点。目前，它是意大利最大的旅游收入来源之一。",
    "1/700" => "长城的第一个标志性建筑最初是围绕楚国的方形城墙。多年来，为了扩大和连接领土，人们修建了更多的墙。",
    "1/214" => "秦始皇统一中国后，将秦国、燕国、赵国的城墙连接起来，形成了中国长城，耗时10年，耗费数十万劳工。",
    "1/121" => "汉朝皇帝开始了一项为期20年的建设工程，建造长城的东西部分，包括烽火台、塔楼和城堡。目的不仅是为了防御，也是为了控制丝绸之路以及类似的贸易路线。",
    "1/556" => "北齐国启动了几项建设工程，使用180多万工人来修复和延长长城的部分，增加它的长度，甚至在山西周围建造了第二道内墙。",
    "1/618" => "长城在隋朝经过修复，用来防御突厥人的攻击。隋朝前后，长城很少被使用，年久失修。",
    "1/1487" => "明代弘治皇帝将城墙分成南北线，塑造成现代的外观。从那时起，长城开始逐渐年久失修。",
    "5/1438" => "马丘比丘由印加统治者帕查庫特克·印卡·尤潘基建造。",
    "5/1572" => "加的末代统治者将此地作为反抗西班牙统治的堡垒，直到他们最终被消灭。",
    "5/1867" => "据推测，马丘比丘最初由德国探险家奥古斯托·伯恩斯重新发现，但他的发现从未被公开。",
    "5/1911" => "耶鲁大学的海勒姆·宾厄姆在寻找“失落的印加之城”比尔卡班巴的过程中，在当地人的带领下来到马丘比丘，并将它介绍给全世界。",
    "5/1964" => "美国探险家吉恩·萨沃伊(Gene Savoy)彻底挖掘了周围的遗址，他在名为Espíritu Pampa的废墟中发现了一个更适合比尔卡班巴的遗址。",
    "5/1997" => "自马丘比丘被重新发现以来，每年都有越来越多的游客前来参观，2017年的游客人数超过了140万。",
    "2/1200" => "以东人首先占领了这一地区。",
    "2/106" => "佩特拉成为罗马阿拉伯省的一部分。",
    "2/551" => "在被地震破坏后，佩特拉不再有人居住。",
    "2/1812" => "佩特拉被瑞士旅行家约翰·路德维希·伯克哈德重新发现。",
    "2/1958" => "在英国考古学院和美国东方研究中心的领导下，佩特拉的发掘工作开始。",
    "2/1989" => "在好莱坞电影《夺宝奇兵3：圣战奇兵》出现。",
    "0/2575" => "埃及人开始为第四王朝的三位法老胡夫、卡夫拉、孟卡拉建造三座金字塔。",
    "0/2465" => "埃及人开始为第五和第六王朝的皇室建造 Mastabas，也就是金字塔周围更小的结构。",
    "0/443" => "希腊作家希罗多德推测，金字塔是在20年的时间内建成的，共有10万多名奴隶劳工。这种假设持续了1500多年。",
    "0/1925" => "王后Hetepheres的坟墓被发现，里面有家具和珠宝。经过多年的掠夺后，这座古墓是最后剩下的装满宝藏的墓穴之一。",
    "0/1979" => "金字塔被联合国教科文组织指定为世界遗产，以防止任何未经授权的掠夺和破坏行为。",
    "0/1990" => "劳工区的发现表明建造金字塔的工人并不是奴隶。他们巧妙的建造方法证明，建造如此巨大的建筑只需要相对较小的劳动力。",
    "6/1631" => "莫卧儿王朝皇帝沙贾汗为纪念亡妻而建造。",
    "6/1647" => "施工完成。该项目涉及两万多名工人，占地42英亩。",
    "6/1658" => "尽管沙贾汗计划为自己的遗体建造第二座陵墓，但他的余生被儿子囚禁在阿格拉堡，第二座陵墓从未实现。",
    "6/1901" => "在经历了350多年的工厂污染和废气的腐蚀后，柯松勋爵和英国印度总督对这座遗址进行了一次重大修复。",
    "6/1984" => "为了保护这座建筑不受锡克教武装分子和一些印度教民族主义团体的影响，游客被禁止观看夜景。这项禁令将持续20年。",
    "6/1998" => "修复和研究计划付诸行动，以帮助保护遗址。",
    _ => english,
  };

String wonderLocation(bool chinese, int wonder, String english) => !chinese ? english : switch (wonder) {
  0 => "埃及开罗",
  1 => "中国",
  2 => "约旦马安省",
  3 => "意大利, 罗马市",
  4 => "墨西哥尤卡坦半岛",
  5 => "秘鲁库斯科地区",
  6 => "印度阿格拉",
  7 => "巴西，里约热内卢",
  _ => english,
};

String wonderSubtitle(bool chinese, int wonder, String english) => !chinese ? english : switch (wonder) {
  0 => "古代的奇迹",
  1 => "地球上最长的建筑",
  2 => "失落的石城",
  3 => "罗马的象征",
  4 => "伟大的玛雅城市",
  5 => "印加城塞",
  6 => "人间天堂",
  7 => "和平的象征",
  _ => english,
};
