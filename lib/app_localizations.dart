import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'bazi_profile.dart';

enum AppLanguage {
  simplified(Locale('zh', 'CN'), '简体中文', '简'),
  traditional(Locale('zh', 'TW'), '繁體中文', '繁'),
  english(Locale('en'), 'English', 'EN'),
  french(Locale('fr'), 'Français', 'FR'),
  german(Locale('de'), 'Deutsch', 'DE'),
  korean(Locale('ko'), '한국어', '한'),
  japanese(Locale('ja'), '日本語', '日');

  const AppLanguage(this.locale, this.nativeName, this.shortName);

  final Locale locale;
  final String nativeName;
  final String shortName;

  static AppLanguage fromLocale(Locale locale) {
    if (locale.languageCode == 'zh') {
      return locale.countryCode == 'TW' ||
              locale.countryCode == 'HK' ||
              locale.scriptCode == 'Hant'
          ? AppLanguage.traditional
          : AppLanguage.simplified;
    }
    return AppLanguage.values.firstWhere(
      (language) => language.locale.languageCode == locale.languageCode,
      orElse: () => AppLanguage.simplified,
    );
  }
}

class AppText {
  const AppText(this.language);

  final AppLanguage language;

  static AppText of(BuildContext context) =>
      Localizations.of<AppText>(context, AppText)!;

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  String t(String key, [Map<String, Object> values = const {}]) {
    var result =
        (_translations[language] ?? _translations[AppLanguage.english]!)[key] ??
        _translations[AppLanguage.english]![key] ??
        key;
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value.toString());
    }
    return result;
  }

  bool get isChinese =>
      language == AppLanguage.simplified || language == AppLanguage.traditional;

  String elementName(String canonical, {bool includeSymbol = false}) {
    final key = switch (canonical) {
      '木' => 'elementWood',
      '火' => 'elementFire',
      '土' => 'elementEarth',
      '金' => 'elementMetal',
      '水' => 'elementWater',
      _ => '',
    };
    final translated = t(key);
    return includeSymbol && !isChinese
        ? '$translated · $canonical'
        : translated;
  }

  String elementAction(String canonical) => switch (canonical) {
    '木' => t('actionWood'),
    '火' => t('actionFire'),
    '土' => t('actionEarth'),
    '金' => t('actionMetal'),
    '水' => t('actionWater'),
    _ => '',
  };

  String yinYang(String canonical) => canonical == '阳' ? t('yang') : t('yin');

  String rhythm(double yangRatio) {
    if (yangRatio >= 0.7) return t('rhythmOut');
    if (yangRatio <= 0.3) return t('rhythmIn');
    return t('rhythmBalanced');
  }

  String hiddenType(String canonical) => switch (canonical) {
    '本气' => t('hiddenMain'),
    '中气' => t('hiddenMiddle'),
    '余气' => t('hiddenResidual'),
    _ => canonical,
  };

  String pillarShort(int index) => t(
    [
      'pillarYearShort',
      'pillarMonthShort',
      'pillarDayShort',
      'pillarHourShort',
    ][index],
  );

  String structuralReading({
    required String stem,
    required String dayElement,
    required String dominantElement,
    required bool sameElement,
  }) {
    final values = {
      'stem': stem,
      'dayElement': elementName(dayElement),
      'dominantElement': elementName(dominantElement),
      'dayAction': elementAction(dayElement),
      'dominantAction': elementAction(dominantElement),
    };
    return t(sameElement ? 'structuralSame' : 'structuralOther', values);
  }

  String yearRelation(YearRelation relation) {
    final key = switch (relation.kind) {
      YearRelationKind.branchCombine => 'relationBranchCombine',
      YearRelationKind.branchOpposite => 'relationBranchOpposite',
      YearRelationKind.branchHarm => 'relationBranchHarm',
      YearRelationKind.stemCombine => 'relationStemCombine',
    };
    return t(key, {
      'current': relation.current,
      'pillar': pillarShort(relation.pillarIndex),
      'natal': relation.natal,
    });
  }

  static Map<AppLanguage, Set<String>> get missingTranslationKeys {
    final reference = _translations[AppLanguage.english]!.keys.toSet();
    return {
      for (final language in AppLanguage.values)
        language: reference.difference(_translations[language]!.keys.toSet()),
    };
  }
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  bool isSupported(Locale locale) => AppLanguage.values.any(
    (language) => language.locale.languageCode == locale.languageCode,
  );

  @override
  Future<AppText> load(Locale locale) =>
      SynchronousFuture(AppText(AppLanguage.fromLocale(locale)));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppText> old) => false;
}

const _translations = <AppLanguage, Map<String, String>>{
  AppLanguage.simplified: {
    'appTitle': '观我 · 人的时空命象',
    'brand': '观我',
    'brandTagline': '人的时空命象',
    'localOnly': '本地推演',
    'language': '语言',
    'openingEyebrow': '天地之间',
    'openingTitle': '观一个人，如何在天地间生成。',
    'openingBody': '人并非一组固定的性格。出生是进入时序的坐标，命象呈现的是力量如何相遇、流动，并在每一个当下重新成为你。',
    'pickBirthDate': '选择出生日期',
    'pickBirthTime': '选择出生时间',
    'cancel': '取消',
    'confirm': '确定',
    'errorDate': '需要一个出生日期，才能确定时空截面。',
    'errorInvalid': '这组出生信息无法形成命象，请检查日期和时间。',
    'chooseDate': '选择日期',
    'birthDateGregorian': '出生日期 · 公历',
    'localTime': '当地时间',
    'generate': '生成命象',
    'timeZone': '出生地时区',
    'zoneChina': '中国 · UTC+8',
    'zoneJapan': '日本 · UTC+9',
    'zoneBangkok': '曼谷 · UTC+7',
    'zoneUtc': '世界时 · UTC+0',
    'unformed': '未定之象',
    'unformedSub': '时间尚未落下，关系仍在流动',
    'dayMaster': '{yinYang}{element} · {stem}日主',
    'natal': '本象',
    'currentYear': '{year} 今岁',
    'structure': '结构之中',
    'structureNatalTitle': '不是五种多少，\n而是五者如何相待。',
    'structureYearTitle': '时间进入结构，\n人也随之显现。',
    'yearOverlay': '{pillar}并不改写本命，只是让某些既有关系在今年获得更大的声量。金色流线标出了今岁参与的位置。',
    'viewElement': '查看{element}在结构中的位置',
    'yangVisible': '阳性显露',
    'rhythm': '整体节律',
    'pillars': '四时有位',
    'pillarsIntro': '同一种力量，落在不同位置，意义便不相同。',
    'pillarYear': '年 · 祖脉',
    'pillarMonth': '月 · 父母 / 家门',
    'pillarDay': '日 · 自身 / 配偶',
    'pillarHour': '时 · 子息 / 归宿',
    'pillarYearShort': '年',
    'pillarMonthShort': '月',
    'pillarDayShort': '日',
    'pillarHourShort': '时',
    'realms': '天地人',
    'heaven': '天',
    'heavenTitle': '显露于外',
    'heavenNote': '天干是较容易被看见、被表达的力量。',
    'earth': '地',
    'earthTitle': '落入情境',
    'earthNote': '地支让力量有了位置、季节与现实处境。',
    'human': '人',
    'humanTitle': '藏而待发',
    'humanNote': '藏干是内在的复调，常在关系与事件中显现。',
    'timeTitle': '时间不是背景，它会进入一个人的结构。',
    'timeNoRelation': '今岁与四柱未见直接的合、冲、害。变化仍会发生，只是不宜仅凭一种关系为它命名。',
    'relationsNotFortune': '{relations}。这些是结构关系，不直接等同于吉凶。',
    'methodNote':
        '历法事实由 tyme4dart 推算。图中比例采用天干、藏干与月令加权的结构观察法，用于看见关系，不用于判定强弱喜忌。命象不是结论，也不能替代人的经历、环境与选择。所有数据仅在本地处理。',
    'elementWood': '木',
    'elementFire': '火',
    'elementEarth': '土',
    'elementMetal': '金',
    'elementWater': '水',
    'actionWood': '生长、伸展与建立方向',
    'actionFire': '照见、表达与推动显化',
    'actionEarth': '承载、整合与维持秩序',
    'actionMetal': '分辨、收束与形成边界',
    'actionWater': '感知、流动与保存潜能',
    'yin': '阴',
    'yang': '阳',
    'rhythmOut': '外放而迅捷',
    'rhythmIn': '内敛而绵长',
    'rhythmBalanced': '动静相参',
    'hiddenMain': '本气',
    'hiddenMiddle': '中气',
    'hiddenResidual': '余气',
    'structuralSame':
        '{stem}{dayElement}为日主，{dominantAction}在结构中反复出现。力量容易从自身发动，也需要留意同一种倾向持续加深后的惯性。',
    'structuralOther':
        '{stem}{dayElement}为日主，以{dayAction}回应世界；结构中{dominantElement}的声量更大，{dominantAction}会成为一股经常参与选择的力量。',
    'relationBranchCombine': '今岁{current}与{pillar}支{natal}相合',
    'relationBranchOpposite': '今岁{current}与{pillar}支{natal}相冲',
    'relationBranchHarm': '今岁{current}与{pillar}支{natal}相害',
    'relationStemCombine': '今岁{current}与{pillar}干{natal}相合',
    'fieldSemantics': '五行命象关系图，中心为{master}，当前选择{element}',
    'modeNatalMark': '本象 · 出生时空截面',
    'modeYearMark': '{year} · {pillar}入场',
    'center': '日主',
    'timelineLabel': '共创时间线',
    'timelineTitle': '这个项目，也在生成。',
    'timelineBody': '分歧、修正与实现不是幕后过程，而是作品本身的一部分。',
    'timelineBadge': '项目发起者 × ChatGPT5.6-sol',
    'timeline1Title': '从排盘到“人”',
    'timeline1Quote': '“从更高维度去描绘一个人。”',
    'timeline1Outcome': '四柱从结果表变成关系场。',
    'timeline2Title': '从时间到代际',
    'timeline2Quote': '“年柱为祖上，时柱为子女，也为自己的归宿。”',
    'timeline2Outcome': '时间线被展开为承接与生成的回路。',
    'timeline3Title': '让问题留在作品里',
    'timeline3Quote': '“我只是在思考，然后你来做。”',
    'timeline3Outcome': '人机往复成为公开的创作方法。',
    'timeline4Title': '让气开始流动',
    'timeline4Quote': '“现在的太素了，缺乏东方的灵动。”',
    'timeline4Outcome': '生克、时序与柱位获得各自的运动。',
  },
  AppLanguage.traditional: {
    'appTitle': '觀我 · 人的時空命象',
    'brand': '觀我',
    'brandTagline': '人的時空命象',
    'localOnly': '本地推演',
    'language': '語言',
    'openingEyebrow': '天地之間',
    'openingTitle': '觀一個人，如何在天地間生成。',
    'openingBody': '人並非一組固定的性格。出生是進入時序的座標，命象呈現的是力量如何相遇、流動，並在每一個當下重新成為你。',
    'pickBirthDate': '選擇出生日期',
    'pickBirthTime': '選擇出生時間',
    'cancel': '取消',
    'confirm': '確定',
    'errorDate': '需要一個出生日期，才能確定時空截面。',
    'errorInvalid': '這組出生資訊無法形成命象，請檢查日期和時間。',
    'chooseDate': '選擇日期',
    'birthDateGregorian': '出生日期 · 公曆',
    'localTime': '當地時間',
    'generate': '生成命象',
    'timeZone': '出生地時區',
    'zoneChina': '中國 · UTC+8',
    'zoneJapan': '日本 · UTC+9',
    'zoneBangkok': '曼谷 · UTC+7',
    'zoneUtc': '世界時 · UTC+0',
    'unformed': '未定之象',
    'unformedSub': '時間尚未落下，關係仍在流動',
    'dayMaster': '{yinYang}{element} · {stem}日主',
    'natal': '本象',
    'currentYear': '{year} 今歲',
    'structure': '結構之中',
    'structureNatalTitle': '不是五種多少，\n而是五者如何相待。',
    'structureYearTitle': '時間進入結構，\n人也隨之顯現。',
    'yearOverlay': '{pillar}並不改寫本命，只是讓某些既有關係在今年獲得更大的聲量。金色流線標出了今歲參與的位置。',
    'viewElement': '查看{element}在結構中的位置',
    'yangVisible': '陽性顯露',
    'rhythm': '整體節律',
    'pillars': '四時有位',
    'pillarsIntro': '同一種力量，落在不同位置，意義便不相同。',
    'pillarYear': '年 · 祖脈',
    'pillarMonth': '月 · 父母 / 家門',
    'pillarDay': '日 · 自身 / 配偶',
    'pillarHour': '時 · 子息 / 歸宿',
    'pillarYearShort': '年',
    'pillarMonthShort': '月',
    'pillarDayShort': '日',
    'pillarHourShort': '時',
    'realms': '天地人',
    'heaven': '天',
    'heavenTitle': '顯露於外',
    'heavenNote': '天干是較容易被看見、被表達的力量。',
    'earth': '地',
    'earthTitle': '落入情境',
    'earthNote': '地支讓力量有了位置、季節與現實處境。',
    'human': '人',
    'humanTitle': '藏而待發',
    'humanNote': '藏干是內在的複調，常在關係與事件中顯現。',
    'timeTitle': '時間不是背景，它會進入一個人的結構。',
    'timeNoRelation': '今歲與四柱未見直接的合、沖、害。變化仍會發生，只是不宜僅憑一種關係為它命名。',
    'relationsNotFortune': '{relations}。這些是結構關係，不直接等同於吉凶。',
    'methodNote':
        '曆法事實由 tyme4dart 推算。圖中比例採用天干、藏干與月令加權的結構觀察法，用於看見關係，不用於判定強弱喜忌。命象不是結論，也不能替代人的經歷、環境與選擇。所有資料僅在本地處理。',
    'elementWood': '木',
    'elementFire': '火',
    'elementEarth': '土',
    'elementMetal': '金',
    'elementWater': '水',
    'actionWood': '生長、伸展與建立方向',
    'actionFire': '照見、表達與推動顯化',
    'actionEarth': '承載、整合與維持秩序',
    'actionMetal': '分辨、收束與形成邊界',
    'actionWater': '感知、流動與保存潛能',
    'yin': '陰',
    'yang': '陽',
    'rhythmOut': '外放而迅捷',
    'rhythmIn': '內斂而綿長',
    'rhythmBalanced': '動靜相參',
    'hiddenMain': '本氣',
    'hiddenMiddle': '中氣',
    'hiddenResidual': '餘氣',
    'structuralSame':
        '{stem}{dayElement}為日主，{dominantAction}在結構中反覆出現。力量容易從自身發動，也需要留意同一種傾向持續加深後的慣性。',
    'structuralOther':
        '{stem}{dayElement}為日主，以{dayAction}回應世界；結構中{dominantElement}的聲量更大，{dominantAction}會成為一股經常參與選擇的力量。',
    'relationBranchCombine': '今歲{current}與{pillar}支{natal}相合',
    'relationBranchOpposite': '今歲{current}與{pillar}支{natal}相沖',
    'relationBranchHarm': '今歲{current}與{pillar}支{natal}相害',
    'relationStemCombine': '今歲{current}與{pillar}干{natal}相合',
    'fieldSemantics': '五行命象關係圖，中心為{master}，當前選擇{element}',
    'modeNatalMark': '本象 · 出生時空截面',
    'modeYearMark': '{year} · {pillar}入場',
    'center': '日主',
    'timelineLabel': '共創時間線',
    'timelineTitle': '這個項目，也在生成。',
    'timelineBody': '分歧、修正與實現不是幕後過程，而是作品本身的一部分。',
    'timelineBadge': '項目發起者 × ChatGPT5.6-sol',
    'timeline1Title': '從排盤到「人」',
    'timeline1Quote': '「從更高維度去描繪一個人。」',
    'timeline1Outcome': '四柱從結果表變成關係場。',
    'timeline2Title': '從時間到代際',
    'timeline2Quote': '「年柱為祖上，時柱為子女，也為自己的歸宿。」',
    'timeline2Outcome': '時間線被展開為承接與生成的迴路。',
    'timeline3Title': '讓問題留在作品裡',
    'timeline3Quote': '「我只是在思考，然後你來做。」',
    'timeline3Outcome': '人機往復成為公開的創作方法。',
    'timeline4Title': '讓氣開始流動',
    'timeline4Quote': '「現在的太素了，缺乏東方的靈動。」',
    'timeline4Outcome': '生克、時序與柱位獲得各自的運動。',
  },
  AppLanguage.english: {
    'appTitle': 'Guanwo · A temporal portrait',
    'brand': 'Guanwo',
    'brandTagline': 'A person in time and relation',
    'localOnly': 'Local only',
    'language': 'Language',
    'openingEyebrow': 'BETWEEN HEAVEN AND EARTH',
    'openingTitle': 'See how a person comes into being.',
    'openingBody':
        'A person is not a fixed set of traits. Birth is a coordinate in time; this portrait observes how forces meet, move, and become you again in each present moment.',
    'pickBirthDate': 'Choose birth date',
    'pickBirthTime': 'Choose birth time',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'errorDate':
        'A birth date is needed to locate this temporal cross-section.',
    'errorInvalid':
        'This birth information could not form a portrait. Check the date and time.',
    'chooseDate': 'Choose date',
    'birthDateGregorian': 'Birth date · Gregorian',
    'localTime': 'Local time',
    'generate': 'Generate portrait',
    'timeZone': 'Birthplace time zone',
    'zoneChina': 'China · UTC+8',
    'zoneJapan': 'Japan · UTC+9',
    'zoneBangkok': 'Bangkok · UTC+7',
    'zoneUtc': 'Universal time · UTC+0',
    'unformed': 'Unformed image',
    'unformedSub': 'Time has not settled; relations are still moving',
    'dayMaster': '{yinYang} {element} · {stem} Day Master',
    'natal': 'Natal field',
    'currentYear': '{year} Now',
    'structure': 'Within the structure',
    'structureNatalTitle': 'Not how much of each,\nbut how the five relate.',
    'structureYearTitle':
        'Time enters the structure,\nand the person appears anew.',
    'yearOverlay':
        '{pillar} does not rewrite the natal field. It gives some existing relations a stronger voice this year; the gold current marks where it enters.',
    'viewElement': 'View {element} in the structure',
    'yangVisible': 'Yang expressed',
    'rhythm': 'Overall rhythm',
    'pillars': 'Four positions',
    'pillarsIntro':
        'The same force means something different in a different position.',
    'pillarYear': 'Year · Ancestry',
    'pillarMonth': 'Month · Parents / home',
    'pillarDay': 'Day · Self / partner',
    'pillarHour': 'Hour · Children / destination',
    'pillarYearShort': 'Y',
    'pillarMonthShort': 'M',
    'pillarDayShort': 'D',
    'pillarHourShort': 'H',
    'realms': 'Heaven, Earth, Human',
    'heaven': '天',
    'heavenTitle': 'Shown outwardly',
    'heavenNote': 'Heavenly stems are forces more readily seen and expressed.',
    'earth': '地',
    'earthTitle': 'Situated in context',
    'earthNote':
        'Earthly branches give forces a place, season, and lived condition.',
    'human': '人',
    'humanTitle': 'Hidden, awaiting expression',
    'humanNote':
        'Hidden stems are an inner polyphony revealed through relations and events.',
    'timeTitle': 'Time is not a backdrop. It enters a person’s structure.',
    'timeNoRelation':
        'No direct combination, opposition, or harm appears between this year and the four pillars. Change still occurs, but one relation should not name it all.',
    'relationsNotFortune':
        '{relations}. These are structural relations, not direct verdicts of fortune.',
    'methodNote':
        'Calendar facts are calculated by tyme4dart. The diagram uses a weighted sampling of stems, hidden stems, and the month command to observe relations, not to determine strength or favorable elements. A portrait is not a verdict and cannot replace experience, environment, or choice. All data stays local.',
    'elementWood': 'Wood',
    'elementFire': 'Fire',
    'elementEarth': 'Earth',
    'elementMetal': 'Metal',
    'elementWater': 'Water',
    'actionWood': 'growth, extension, and direction',
    'actionFire': 'illumination, expression, and manifestation',
    'actionEarth': 'support, integration, and order',
    'actionMetal': 'discernment, closure, and boundaries',
    'actionWater': 'perception, flow, and preserved potential',
    'yin': 'Yin',
    'yang': 'Yang',
    'rhythmOut': 'Outward and swift',
    'rhythmIn': 'Inward and sustained',
    'rhythmBalanced': 'Motion and stillness together',
    'hiddenMain': 'main qi',
    'hiddenMiddle': 'middle qi',
    'hiddenResidual': 'residual qi',
    'structuralSame':
        '{stem} {dayElement} is the Day Master. {dominantAction} recurs through the structure; force starts readily from the self, with a risk of one tendency becoming habitual.',
    'structuralOther':
        '{stem} {dayElement} is the Day Master, meeting the world through {dayAction}. {dominantElement} speaks more loudly in the structure, making {dominantAction} a frequent participant in choice.',
    'relationBranchCombine':
        'This year’s {current} combines with natal {pillar} branch {natal}',
    'relationBranchOpposite':
        'This year’s {current} opposes natal {pillar} branch {natal}',
    'relationBranchHarm':
        'This year’s {current} harms natal {pillar} branch {natal}',
    'relationStemCombine':
        'This year’s {current} combines with natal {pillar} stem {natal}',
    'fieldSemantics':
        'Five-element relation field, centered on {master}; selected: {element}',
    'modeNatalMark': 'Natal field · birth cross-section',
    'modeYearMark': '{year} · {pillar} enters',
    'center': 'Day Master',
    'timelineLabel': 'CO-CREATION TIMELINE',
    'timelineTitle': 'This project is also becoming.',
    'timelineBody':
        'Disagreement, correction, and implementation are not backstage; they are part of the work.',
    'timelineBadge': 'Project initiator × ChatGPT5.6-sol',
    'timeline1Title': 'From chart to person',
    'timeline1Quote': '“Describe a person from a higher dimension.”',
    'timeline1Outcome': 'The four pillars became a field of relations.',
    'timeline2Title': 'From time to generations',
    'timeline2Quote':
        '“The year is ancestry; the hour is children and one’s destination.”',
    'timeline2Outcome':
        'Linear time opened into a cycle of inheritance and creation.',
    'timeline3Title': 'Keep the question visible',
    'timeline3Quote': '“I am only thinking; then you make it.”',
    'timeline3Outcome': 'Human–AI iteration became an open creative method.',
    'timeline4Title': 'Let qi begin to move',
    'timeline4Quote': '“It is too plain; it lacks Eastern vitality.”',
    'timeline4Outcome':
        'Generation, restraint, time, and position gained distinct motion.',
  },
  AppLanguage.french: {
    'appTitle': 'Guanwo · Portrait temporel',
    'brand': 'Guanwo',
    'brandTagline': 'Une personne dans le temps',
    'localOnly': 'Calcul local',
    'language': 'Langue',
    'openingEyebrow': 'ENTRE CIEL ET TERRE',
    'openingTitle': 'Voir comment une personne advient.',
    'openingBody':
        'Une personne n’est pas un ensemble fixe de traits. La naissance est une coordonnée temporelle ; ce portrait observe comment les forces se rencontrent, circulent et vous recomposent à chaque présent.',
    'pickBirthDate': 'Choisir la date de naissance',
    'pickBirthTime': 'Choisir l’heure de naissance',
    'cancel': 'Annuler',
    'confirm': 'Confirmer',
    'errorDate': 'Une date de naissance est nécessaire.',
    'errorInvalid':
        'Ces informations ne permettent pas de former le portrait. Vérifiez la date et l’heure.',
    'chooseDate': 'Choisir une date',
    'birthDateGregorian': 'Naissance · calendrier grégorien',
    'localTime': 'Heure locale',
    'generate': 'Créer le portrait',
    'timeZone': 'Fuseau du lieu de naissance',
    'zoneChina': 'Chine · UTC+8',
    'zoneJapan': 'Japon · UTC+9',
    'zoneBangkok': 'Bangkok · UTC+7',
    'zoneUtc': 'Temps universel · UTC+0',
    'unformed': 'Image non formée',
    'unformedSub': 'Le temps n’est pas fixé ; les relations circulent encore',
    'dayMaster': '{yinYang} {element} · Maître du jour {stem}',
    'natal': 'Champ natal',
    'currentYear': '{year} Présent',
    'structure': 'Dans la structure',
    'structureNatalTitle':
        'Non pas combien de chaque,\nmais comment les cinq se répondent.',
    'structureYearTitle':
        'Le temps entre dans la structure,\net la personne réapparaît.',
    'yearOverlay':
        '{pillar} ne réécrit pas le natal. Il amplifie certaines relations cette année ; le courant doré montre son entrée.',
    'viewElement': 'Voir {element} dans la structure',
    'yangVisible': 'Yang exprimé',
    'rhythm': 'Rythme général',
    'pillars': 'Quatre positions',
    'pillarsIntro': 'Une même force change de sens selon sa position.',
    'pillarYear': 'Année · Ancêtres',
    'pillarMonth': 'Mois · Parents / foyer',
    'pillarDay': 'Jour · Soi / partenaire',
    'pillarHour': 'Heure · Enfants / destination',
    'pillarYearShort': 'A',
    'pillarMonthShort': 'M',
    'pillarDayShort': 'J',
    'pillarHourShort': 'H',
    'realms': 'Ciel, Terre, Humain',
    'heaven': '天',
    'heavenTitle': 'Manifesté au-dehors',
    'heavenNote':
        'Les troncs célestes sont les forces les plus visibles et exprimées.',
    'earth': '地',
    'earthTitle': 'Inscrit dans une situation',
    'earthNote':
        'Les branches terrestres donnent lieu, saison et condition vécue.',
    'human': '人',
    'humanTitle': 'Caché, en attente',
    'humanNote':
        'Les troncs cachés forment une polyphonie révélée par les relations et les événements.',
    'timeTitle':
        'Le temps n’est pas un décor. Il entre dans la structure humaine.',
    'timeNoRelation':
        'Aucune combinaison, opposition ou nuisance directe n’apparaît cette année. Le changement existe pourtant et ne doit pas être réduit à une seule relation.',
    'relationsNotFortune':
        '{relations}. Ce sont des relations structurelles, pas des verdicts de fortune.',
    'methodNote':
        'Les faits calendaires sont calculés par tyme4dart. Le diagramme pondère troncs, troncs cachés et commande du mois pour observer les relations, non pour décider de la force ou des éléments favorables. Un portrait n’est pas un verdict. Toutes les données restent locales.',
    'elementWood': 'Bois',
    'elementFire': 'Feu',
    'elementEarth': 'Terre',
    'elementMetal': 'Métal',
    'elementWater': 'Eau',
    'actionWood': 'croissance, extension et direction',
    'actionFire': 'éclairage, expression et manifestation',
    'actionEarth': 'soutien, intégration et ordre',
    'actionMetal': 'discernement, clôture et limites',
    'actionWater': 'perception, mouvement et potentiel conservé',
    'yin': 'Yin',
    'yang': 'Yang',
    'rhythmOut': 'Ouvert et rapide',
    'rhythmIn': 'Intérieur et durable',
    'rhythmBalanced': 'Mouvement et repos accordés',
    'hiddenMain': 'qi principal',
    'hiddenMiddle': 'qi médian',
    'hiddenResidual': 'qi résiduel',
    'structuralSame':
        '{stem} {dayElement} est le Maître du jour. {dominantAction} revient dans la structure ; la force part facilement de soi, avec le risque qu’une tendance devienne habitude.',
    'structuralOther':
        '{stem} {dayElement} est le Maître du jour et répond au monde par {dayAction}. {dominantElement} parle plus fort ; {dominantAction} participe souvent aux choix.',
    'relationBranchCombine':
        'Le {current} annuel se combine avec la branche {pillar} {natal}',
    'relationBranchOpposite':
        'Le {current} annuel s’oppose à la branche {pillar} {natal}',
    'relationBranchHarm':
        'Le {current} annuel nuit à la branche {pillar} {natal}',
    'relationStemCombine':
        'Le {current} annuel se combine avec le tronc {pillar} {natal}',
    'fieldSemantics':
        'Champ des cinq éléments, centré sur {master} ; sélection : {element}',
    'modeNatalMark': 'Champ natal · coupe de naissance',
    'modeYearMark': '{year} · entrée de {pillar}',
    'center': 'Maître du jour',
    'timelineLabel': 'CHRONOLOGIE DE COCRÉATION',
    'timelineTitle': 'Ce projet aussi est en devenir.',
    'timelineBody':
        'Désaccords, corrections et réalisations font partie de l’œuvre.',
    'timelineBadge': 'Initiateur du projet × ChatGPT5.6-sol',
    'timeline1Title': 'Du thème à la personne',
    'timeline1Quote':
        '« Décrire une personne depuis une dimension plus haute. »',
    'timeline1Outcome':
        'Les quatre piliers sont devenus un champ de relations.',
    'timeline2Title': 'Du temps aux générations',
    'timeline2Quote':
        '« L’année est l’ascendance ; l’heure, les enfants et la destination. »',
    'timeline2Outcome':
        'Le temps linéaire est devenu un cycle de transmission et de création.',
    'timeline3Title': 'Garder la question visible',
    'timeline3Quote': '« Je réfléchis seulement ; ensuite, tu construis. »',
    'timeline3Outcome':
        'L’itération humain–IA est devenue une méthode ouverte.',
    'timeline4Title': 'Mettre le qi en mouvement',
    'timeline4Quote':
        '« C’est trop sobre ; il manque une vitalité orientale. »',
    'timeline4Outcome':
        'Génération, contrainte, temps et position ont acquis leur mouvement.',
  },
  AppLanguage.german: {
    'appTitle': 'Guanwo · Zeitliches Porträt',
    'brand': 'Guanwo',
    'brandTagline': 'Der Mensch in Zeit und Beziehung',
    'localOnly': 'Nur lokal',
    'language': 'Sprache',
    'openingEyebrow': 'ZWISCHEN HIMMEL UND ERDE',
    'openingTitle': 'Sehen, wie ein Mensch entsteht.',
    'openingBody':
        'Ein Mensch ist keine feste Sammlung von Eigenschaften. Die Geburt ist eine Koordinate in der Zeit; dieses Bild zeigt, wie Kräfte einander begegnen, fließen und dich in jedem Augenblick neu hervorbringen.',
    'pickBirthDate': 'Geburtsdatum wählen',
    'pickBirthTime': 'Geburtszeit wählen',
    'cancel': 'Abbrechen',
    'confirm': 'Bestätigen',
    'errorDate': 'Ein Geburtsdatum wird benötigt.',
    'errorInvalid':
        'Aus diesen Angaben konnte kein Bild entstehen. Bitte Datum und Uhrzeit prüfen.',
    'chooseDate': 'Datum wählen',
    'birthDateGregorian': 'Geburt · Gregorianisch',
    'localTime': 'Ortszeit',
    'generate': 'Bild erzeugen',
    'timeZone': 'Zeitzone des Geburtsorts',
    'zoneChina': 'China · UTC+8',
    'zoneJapan': 'Japan · UTC+9',
    'zoneBangkok': 'Bangkok · UTC+7',
    'zoneUtc': 'Weltzeit · UTC+0',
    'unformed': 'Noch ungeformt',
    'unformedSub': 'Die Zeit ist noch offen; Beziehungen sind in Bewegung',
    'dayMaster': '{yinYang} {element} · Tagesmeister {stem}',
    'natal': 'Geburtsfeld',
    'currentYear': '{year} Jetzt',
    'structure': 'In der Struktur',
    'structureNatalTitle':
        'Nicht wie viel von jedem,\nsondern wie die fünf sich begegnen.',
    'structureYearTitle':
        'Zeit tritt in die Struktur,\nund der Mensch erscheint neu.',
    'yearOverlay':
        '{pillar} überschreibt das Geburtsfeld nicht. Es verstärkt in diesem Jahr einige Beziehungen; der goldene Strom zeigt seinen Eintritt.',
    'viewElement': '{element} in der Struktur ansehen',
    'yangVisible': 'Sichtbares Yang',
    'rhythm': 'Gesamtrhythmus',
    'pillars': 'Vier Positionen',
    'pillarsIntro':
        'Dieselbe Kraft bedeutet an einer anderen Position etwas anderes.',
    'pillarYear': 'Jahr · Ahnen',
    'pillarMonth': 'Monat · Eltern / Haus',
    'pillarDay': 'Tag · Selbst / Partner',
    'pillarHour': 'Stunde · Kinder / Bestimmung',
    'pillarYearShort': 'J',
    'pillarMonthShort': 'M',
    'pillarDayShort': 'T',
    'pillarHourShort': 'S',
    'realms': 'Himmel, Erde, Mensch',
    'heaven': '天',
    'heavenTitle': 'Nach außen sichtbar',
    'heavenNote':
        'Himmelsstämme sind leichter sichtbare und ausgedrückte Kräfte.',
    'earth': '地',
    'earthTitle': 'In die Lage eingebettet',
    'earthNote':
        'Erdzweige geben Kräften Ort, Jahreszeit und gelebte Bedingung.',
    'human': '人',
    'humanTitle': 'Verborgen, bereit zu wirken',
    'humanNote':
        'Verborgene Stämme sind eine innere Vielstimmigkeit, die Beziehungen und Ereignisse zeigen.',
    'timeTitle':
        'Zeit ist kein Hintergrund. Sie tritt in die Struktur eines Menschen.',
    'timeNoRelation':
        'Dieses Jahr zeigt keine direkte Kombination, Opposition oder Schädigung mit den vier Säulen. Wandel geschieht dennoch und sollte nicht durch eine einzige Beziehung benannt werden.',
    'relationsNotFortune':
        '{relations}. Dies sind strukturelle Beziehungen, keine direkten Glücksurteile.',
    'methodNote':
        'Kalenderdaten berechnet tyme4dart. Das Diagramm gewichtet Stämme, verborgene Stämme und Monatskommando, um Beziehungen zu sehen, nicht Stärke oder günstige Elemente festzulegen. Ein Porträt ist kein Urteil. Alle Daten bleiben lokal.',
    'elementWood': 'Holz',
    'elementFire': 'Feuer',
    'elementEarth': 'Erde',
    'elementMetal': 'Metall',
    'elementWater': 'Wasser',
    'actionWood': 'Wachstum, Ausdehnung und Richtung',
    'actionFire': 'Erhellung, Ausdruck und Sichtbarwerden',
    'actionEarth': 'Tragen, Verbinden und Ordnen',
    'actionMetal': 'Unterscheiden, Abschließen und Begrenzen',
    'actionWater': 'Wahrnehmen, Fließen und Bewahren von Potenzial',
    'yin': 'Yin',
    'yang': 'Yang',
    'rhythmOut': 'Offen und schnell',
    'rhythmIn': 'Nach innen und anhaltend',
    'rhythmBalanced': 'Bewegung und Ruhe vereint',
    'hiddenMain': 'Haupt-Qi',
    'hiddenMiddle': 'Mittleres Qi',
    'hiddenResidual': 'Rest-Qi',
    'structuralSame':
        '{stem} {dayElement} ist der Tagesmeister. {dominantAction} kehrt in der Struktur wieder; Kraft beginnt leicht im Selbst, kann aber zur Gewohnheit werden.',
    'structuralOther':
        '{stem} {dayElement} ist der Tagesmeister und begegnet der Welt durch {dayAction}. {dominantElement} spricht lauter; {dominantAction} wirkt häufig in Entscheidungen.',
    'relationBranchCombine':
        'Jahres-{current} verbindet sich mit {pillar}-Zweig {natal}',
    'relationBranchOpposite':
        'Jahres-{current} steht dem {pillar}-Zweig {natal} entgegen',
    'relationBranchHarm':
        'Jahres-{current} schädigt den {pillar}-Zweig {natal}',
    'relationStemCombine':
        'Jahres-{current} verbindet sich mit {pillar}-Stamm {natal}',
    'fieldSemantics':
        'Feld der fünf Elemente, Zentrum {master}; gewählt: {element}',
    'modeNatalMark': 'Geburtsfeld · Geburtsquerschnitt',
    'modeYearMark': '{year} · {pillar} tritt ein',
    'center': 'Tagesmeister',
    'timelineLabel': 'ZEITLINIE DER KOKREATION',
    'timelineTitle': 'Auch dieses Projekt entsteht.',
    'timelineBody': 'Widerspruch, Korrektur und Umsetzung gehören zum Werk.',
    'timelineBadge': 'Projektinitiator × ChatGPT5.6-sol',
    'timeline1Title': 'Vom Chart zum Menschen',
    'timeline1Quote':
        '„Einen Menschen aus einer höheren Dimension beschreiben.“',
    'timeline1Outcome': 'Die vier Säulen wurden zu einem Beziehungsfeld.',
    'timeline2Title': 'Von Zeit zu Generationen',
    'timeline2Quote':
        '„Das Jahr sind die Ahnen; die Stunde sind Kinder und Bestimmung.“',
    'timeline2Outcome':
        'Lineare Zeit wurde zum Kreislauf von Erbe und Schöpfung.',
    'timeline3Title': 'Die Frage sichtbar halten',
    'timeline3Quote': '„Ich denke nur; dann setzt du es um.“',
    'timeline3Outcome': 'Mensch–KI-Iteration wurde zur offenen Methode.',
    'timeline4Title': 'Das Qi in Bewegung bringen',
    'timeline4Quote': '„Es ist zu schlicht; die östliche Lebendigkeit fehlt.“',
    'timeline4Outcome':
        'Erzeugung, Begrenzung, Zeit und Position erhielten eigene Bewegung.',
  },
  AppLanguage.korean: {
    'appTitle': '관아 · 사람의 시공간 명상',
    'brand': '관아',
    'brandTagline': '시간과 관계 속의 사람',
    'localOnly': '기기 내 계산',
    'language': '언어',
    'openingEyebrow': '하늘과 땅 사이',
    'openingTitle': '한 사람이 어떻게 생성되는지 바라보다.',
    'openingBody':
        '사람은 고정된 성격의 집합이 아닙니다. 출생은 시간 속 좌표이며, 이 명상은 힘들이 만나고 흐르며 매 순간 다시 당신이 되는 과정을 봅니다.',
    'pickBirthDate': '출생일 선택',
    'pickBirthTime': '출생 시간 선택',
    'cancel': '취소',
    'confirm': '확인',
    'errorDate': '시공간의 단면을 정하려면 출생일이 필요합니다.',
    'errorInvalid': '이 출생 정보로 명상을 만들 수 없습니다. 날짜와 시간을 확인하세요.',
    'chooseDate': '날짜 선택',
    'birthDateGregorian': '출생일 · 양력',
    'localTime': '현지 시간',
    'generate': '명상 생성',
    'timeZone': '출생지 시간대',
    'zoneChina': '중국 · UTC+8',
    'zoneJapan': '일본 · UTC+9',
    'zoneBangkok': '방콕 · UTC+7',
    'zoneUtc': '세계시 · UTC+0',
    'unformed': '아직 정해지지 않은 상',
    'unformedSub': '시간은 아직 내려앉지 않았고 관계는 흐르고 있습니다',
    'dayMaster': '{yinYang} {element} · {stem} 일간',
    'natal': '본상',
    'currentYear': '{year} 올해',
    'structure': '구조 안에서',
    'structureNatalTitle': '다섯이 얼마나 있는지가 아니라,\n서로 어떻게 관계하는가.',
    'structureYearTitle': '시간이 구조 안으로 들어오며,\n사람은 다시 드러납니다.',
    'yearOverlay':
        '{pillar}은 본명을 다시 쓰지 않습니다. 올해 기존 관계의 목소리를 키우며, 금빛 흐름이 들어오는 위치를 표시합니다.',
    'viewElement': '구조 속 {element} 보기',
    'yangVisible': '드러난 양',
    'rhythm': '전체 리듬',
    'pillars': '네 자리',
    'pillarsIntro': '같은 힘도 놓인 자리에 따라 의미가 달라집니다.',
    'pillarYear': '연 · 조상',
    'pillarMonth': '월 · 부모 / 집안',
    'pillarDay': '일 · 자신 / 배우자',
    'pillarHour': '시 · 자녀 / 귀착',
    'pillarYearShort': '연',
    'pillarMonthShort': '월',
    'pillarDayShort': '일',
    'pillarHourShort': '시',
    'realms': '천지인',
    'heaven': '天',
    'heavenTitle': '밖으로 드러남',
    'heavenNote': '천간은 비교적 쉽게 보이고 표현되는 힘입니다.',
    'earth': '地',
    'earthTitle': '상황에 놓임',
    'earthNote': '지지는 힘에 자리와 계절, 현실 조건을 부여합니다.',
    'human': '人',
    'humanTitle': '숨어서 때를 기다림',
    'humanNote': '지장간은 관계와 사건을 통해 드러나는 내면의 다성성입니다.',
    'timeTitle': '시간은 배경이 아니라 사람의 구조 안으로 들어옵니다.',
    'timeNoRelation':
        '올해와 네 기둥 사이에 직접적인 합·충·해가 보이지 않습니다. 변화는 계속되지만 한 관계만으로 이름 붙이지 않는 편이 좋습니다.',
    'relationsNotFortune': '{relations}. 이는 구조적 관계이며 길흉의 직접 판정이 아닙니다.',
    'methodNote':
        '역법 사실은 tyme4dart로 계산합니다. 도표의 비율은 천간·지장간·월령을 가중해 관계를 관찰하며 강약이나 희기를 판정하지 않습니다. 명상은 결론이 아니며 경험과 환경, 선택을 대신할 수 없습니다. 모든 데이터는 기기 안에서 처리됩니다.',
    'elementWood': '목',
    'elementFire': '화',
    'elementEarth': '토',
    'elementMetal': '금',
    'elementWater': '수',
    'actionWood': '성장, 확장, 방향 세우기',
    'actionFire': '비춤, 표현, 드러나게 하기',
    'actionEarth': '받침, 통합, 질서 유지',
    'actionMetal': '분별, 수렴, 경계 세우기',
    'actionWater': '감지, 흐름, 잠재력 보존',
    'yin': '음',
    'yang': '양',
    'rhythmOut': '밖으로 빠르게',
    'rhythmIn': '안으로 길게',
    'rhythmBalanced': '움직임과 고요가 함께',
    'hiddenMain': '본기',
    'hiddenMiddle': '중기',
    'hiddenResidual': '여기',
    'structuralSame':
        '{stem} {dayElement}이 일간입니다. {dominantAction}가 구조에 반복되며 힘이 자신에게서 쉽게 시작되지만 한 경향이 습관이 되는 점을 살펴야 합니다.',
    'structuralOther':
        '{stem} {dayElement}이 일간이며 {dayAction}로 세계에 응답합니다. 구조에서는 {dominantElement}의 목소리가 더 커서 {dominantAction}가 선택에 자주 참여합니다.',
    'relationBranchCombine': '올해 {current}이 {pillar}지 {natal}과 합',
    'relationBranchOpposite': '올해 {current}이 {pillar}지 {natal}과 충',
    'relationBranchHarm': '올해 {current}이 {pillar}지 {natal}과 해',
    'relationStemCombine': '올해 {current}이 {pillar}간 {natal}과 합',
    'fieldSemantics': '오행 관계장, 중심 {master}, 현재 선택 {element}',
    'modeNatalMark': '본상 · 출생 시공간 단면',
    'modeYearMark': '{year} · {pillar} 진입',
    'center': '일간',
    'timelineLabel': '공동 창작 시간선',
    'timelineTitle': '이 프로젝트도 생성 중입니다.',
    'timelineBody': '차이, 수정, 구현은 뒷이야기가 아니라 작품의 일부입니다.',
    'timelineBadge': '프로젝트 제안자 × ChatGPT5.6-sol',
    'timeline1Title': '명식에서 사람으로',
    'timeline1Quote': '“더 높은 차원에서 한 사람을 그리고 싶다.”',
    'timeline1Outcome': '네 기둥이 결과표에서 관계장으로 바뀌었습니다.',
    'timeline2Title': '시간에서 세대로',
    'timeline2Quote': '“연주는 조상, 시주는 자녀이자 자신의 귀착이다.”',
    'timeline2Outcome': '직선 시간이 계승과 생성의 순환으로 열렸습니다.',
    'timeline3Title': '질문을 작품에 남기기',
    'timeline3Quote': '“나는 생각하고, 너는 만들어 줘.”',
    'timeline3Outcome': '인간과 AI의 왕복이 공개된 창작 방법이 되었습니다.',
    'timeline4Title': '기의 흐름을 시작하기',
    'timeline4Quote': '“너무 담백하고 동양적인 생동감이 부족하다.”',
    'timeline4Outcome': '생극, 시간, 자리마다 고유한 움직임을 얻었습니다.',
  },
  AppLanguage.japanese: {
    'appTitle': '観我 · 人の時空命象',
    'brand': '観我',
    'brandTagline': '時間と関係の中の人',
    'localOnly': '端末内で推演',
    'language': '言語',
    'openingEyebrow': '天地のあいだ',
    'openingTitle': '人が天地の間で生成する姿を見る。',
    'openingBody':
        '人は固定された性格の集合ではありません。出生は時間の座標であり、命象は力が出会い、流れ、今この瞬間に再びあなたとなる過程を映します。',
    'pickBirthDate': '生年月日を選択',
    'pickBirthTime': '出生時刻を選択',
    'cancel': 'キャンセル',
    'confirm': '決定',
    'errorDate': '時空の断面を定めるには生年月日が必要です。',
    'errorInvalid': 'この出生情報から命象を作れません。日付と時刻を確認してください。',
    'chooseDate': '日付を選択',
    'birthDateGregorian': '生年月日 · 西暦',
    'localTime': '現地時刻',
    'generate': '命象を生成',
    'timeZone': '出生地の時間帯',
    'zoneChina': '中国 · UTC+8',
    'zoneJapan': '日本 · UTC+9',
    'zoneBangkok': 'バンコク · UTC+7',
    'zoneUtc': '世界時 · UTC+0',
    'unformed': '未定の象',
    'unformedSub': '時はまだ定まらず、関係は流れています',
    'dayMaster': '{yinYang}{element} · {stem}日主',
    'natal': '本象',
    'currentYear': '{year} 今年',
    'structure': '構造の内側',
    'structureNatalTitle': '五つの量ではなく、\n五者がどう関わるか。',
    'structureYearTitle': '時間が構造へ入り、\n人は新たに現れます。',
    'yearOverlay': '{pillar}は本命を書き換えません。今年、既存の関係の声を強め、金色の流れが入る位置を示します。',
    'viewElement': '構造の中の{element}を見る',
    'yangVisible': '表れた陽',
    'rhythm': '全体の律動',
    'pillars': '四つの位置',
    'pillarsIntro': '同じ力でも、置かれた位置によって意味が変わります。',
    'pillarYear': '年 · 祖脈',
    'pillarMonth': '月 · 両親 / 家門',
    'pillarDay': '日 · 自分 / 配偶者',
    'pillarHour': '時 · 子女 / 帰着',
    'pillarYearShort': '年',
    'pillarMonthShort': '月',
    'pillarDayShort': '日',
    'pillarHourShort': '時',
    'realms': '天地人',
    'heaven': '天',
    'heavenTitle': '外に現れる',
    'heavenNote': '天干は比較的見えやすく、表現されやすい力です。',
    'earth': '地',
    'earthTitle': '状況に置かれる',
    'earthNote': '地支は力に場所、季節、現実の条件を与えます。',
    'human': '人',
    'humanTitle': '隠れて発現を待つ',
    'humanNote': '蔵干は関係や出来事の中で現れる内なる多声性です。',
    'timeTitle': '時間は背景ではなく、人の構造へ入ります。',
    'timeNoRelation':
        '今年と四柱の間に直接の合・冲・害は見られません。変化は起こりますが、一つの関係だけで名付けるべきではありません。',
    'relationsNotFortune': '{relations}。これは構造上の関係で、吉凶の直接判断ではありません。',
    'methodNote':
        '暦の事実は tyme4dart で計算します。図の比率は天干・蔵干・月令を重み付けして関係を見るもので、強弱や喜忌を決めるものではありません。命象は結論ではなく、経験・環境・選択に代わるものでもありません。データはすべて端末内で処理されます。',
    'elementWood': '木',
    'elementFire': '火',
    'elementEarth': '土',
    'elementMetal': '金',
    'elementWater': '水',
    'actionWood': '成長、伸展、方向づけ',
    'actionFire': '照らす、表現、顕現を促す',
    'actionEarth': '支える、統合、秩序を保つ',
    'actionMetal': '見分ける、収束、境界を作る',
    'actionWater': '感じる、流れる、可能性を蓄える',
    'yin': '陰',
    'yang': '陽',
    'rhythmOut': '外向きで迅速',
    'rhythmIn': '内向きで持続的',
    'rhythmBalanced': '動と静が共にある',
    'hiddenMain': '本気',
    'hiddenMiddle': '中気',
    'hiddenResidual': '余気',
    'structuralSame':
        '{stem}{dayElement}が日主です。{dominantAction}が構造に繰り返し現れ、力は自己から始まりやすい一方、同じ傾向が習慣化する点に注意が必要です。',
    'structuralOther':
        '{stem}{dayElement}が日主で、{dayAction}によって世界に応じます。構造では{dominantElement}の声が大きく、{dominantAction}が選択にたびたび関わります。',
    'relationBranchCombine': '今年の{current}と{pillar}支{natal}が合',
    'relationBranchOpposite': '今年の{current}と{pillar}支{natal}が冲',
    'relationBranchHarm': '今年の{current}と{pillar}支{natal}が害',
    'relationStemCombine': '今年の{current}と{pillar}干{natal}が合',
    'fieldSemantics': '五行命象の関係図。中心は{master}、選択中は{element}',
    'modeNatalMark': '本象 · 出生時空の断面',
    'modeYearMark': '{year} · {pillar}が入る',
    'center': '日主',
    'timelineLabel': '共創タイムライン',
    'timelineTitle': 'このプロジェクトも生成しています。',
    'timelineBody': '相違、修正、実装は舞台裏ではなく、作品そのものの一部です。',
    'timelineBadge': 'プロジェクト発起人 × ChatGPT5.6-sol',
    'timeline1Title': '命式から「人」へ',
    'timeline1Quote': '「より高い次元から一人の人を描きたい。」',
    'timeline1Outcome': '四柱は結果表から関係の場になりました。',
    'timeline2Title': '時間から世代へ',
    'timeline2Quote': '「年柱は祖先、時柱は子女であり、自分の帰着でもある。」',
    'timeline2Outcome': '直線の時間が継承と生成の循環へ開かれました。',
    'timeline3Title': '問いを作品に残す',
    'timeline3Quote': '「私は考える。あとはあなたが作る。」',
    'timeline3Outcome': '人とAIの往復が公開された創作方法になりました。',
    'timeline4Title': '気を流れ始めさせる',
    'timeline4Quote': '「素朴すぎて、東洋の躍動感が足りない。」',
    'timeline4Outcome': '生克、時間、位置にそれぞれの動きが生まれました。',
  },
};
