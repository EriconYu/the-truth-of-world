import 'package:tyme/tyme.dart';

const elementOrder = ['木', '火', '土', '金', '水'];

class ElementPresence {
  const ElementPresence({
    required this.name,
    required this.score,
    required this.ratio,
  });

  final String name;
  final double score;
  final double ratio;
}

class BaziProfile {
  BaziProfile._({
    required this.chart,
    required this.elements,
    required this.yangRatio,
  });

  factory BaziProfile.fromChart(EightChar chart) {
    final scores = {for (final name in elementOrder) name: 0.0};
    final pillars = [
      chart.getYear(),
      chart.getMonth(),
      chart.getDay(),
      chart.getHour(),
    ];
    var yangCount = 0;

    for (var index = 0; index < pillars.length; index++) {
      final pillar = pillars[index];
      final stem = pillar.getHeavenStem();
      final branch = pillar.getEarthBranch();
      scores[stem.getElement().getName()] =
          scores[stem.getElement().getName()]! + 1;
      if (stem.getYinYang() == YinYang.YANG) yangCount++;
      if (branch.getYinYang() == YinYang.YANG) yangCount++;

      // The month branch carries the seasonal context, so its hidden stems
      // receive a little more weight in this visual sampling model.
      final seasonalWeight = index == 1 ? 1.35 : 1.0;
      for (final hidden in branch.getHideHeavenStems()) {
        final hiddenWeight = switch (hidden.getType()) {
          HideHeavenStemType.MAIN => 1.0,
          HideHeavenStemType.MIDDLE => 0.55,
          HideHeavenStemType.RESIDUAL => 0.3,
        };
        final name = hidden.getHeavenStem().getElement().getName();
        scores[name] = scores[name]! + hiddenWeight * seasonalWeight;
      }
    }

    final total = scores.values.fold<double>(0, (sum, value) => sum + value);
    return BaziProfile._(
      chart: chart,
      elements: [
        for (final name in elementOrder)
          ElementPresence(
            name: name,
            score: scores[name]!,
            ratio: scores[name]! / total,
          ),
      ],
      yangRatio: yangCount / 8,
    );
  }

  final EightChar chart;
  final List<ElementPresence> elements;
  final double yangRatio;

  List<SixtyCycle> get pillars => [
    chart.getYear(),
    chart.getMonth(),
    chart.getDay(),
    chart.getHour(),
  ];

  HeavenStem get dayMaster => chart.getDay().getHeavenStem();
  String get dayMasterElement => dayMaster.getElement().getName();
  String get dayMasterYinYang => dayMaster.getYinYang().getName();

  ElementPresence get dominant {
    final sorted = [...elements]..sort((a, b) => b.score.compareTo(a.score));
    return sorted.first;
  }

  ElementPresence get quiet {
    final sorted = [...elements]..sort((a, b) => a.score.compareTo(b.score));
    return sorted.first;
  }

  ElementPresence element(String name) =>
      elements.firstWhere((element) => element.name == name);

  String get rhythmLabel {
    if (yangRatio >= 0.7) return '外放而迅捷';
    if (yangRatio <= 0.3) return '内敛而绵长';
    return '动静相参';
  }

  String elementVerb(String name) => switch (name) {
    '木' => '生长、伸展与建立方向',
    '火' => '照见、表达与推动显化',
    '土' => '承载、整合与维持秩序',
    '金' => '分辨、收束与形成边界',
    '水' => '感知、流动与保存潜能',
    _ => '',
  };

  String get structuralReading {
    final dominantText = elementVerb(dominant.name);
    final masterText = elementVerb(dayMasterElement);
    if (dominant.name == dayMasterElement) {
      return '${dayMaster.getName()}$dayMasterElement为日主，$dominantText在结构中反复出现。力量容易从自身发动，也需要留意同一种倾向持续加深后的惯性。';
    }
    return '${dayMaster.getName()}$dayMasterElement为日主，以$masterText回应世界；结构中${dominant.name}的声量更大，$dominantText会成为一股经常参与选择的力量。';
  }

  String get quietReading =>
      '${quiet.name}在这张结构图中较少显现。它不等于“缺失”或“不好”，更像一种不常自动启动的能力：${elementVerb(quiet.name)}，需要在具体环境与行动中被唤起。';
}

class YearInfluence {
  YearInfluence._({
    required this.pillar,
    required this.elementScores,
    required this.relations,
  });

  factory YearInfluence.forDate(BaziProfile profile, DateTime date) {
    final yearChart = SolarTime.fromYmdHms(
      date.year,
      date.month,
      date.day,
      12,
      0,
      0,
    ).getLunarHour().getEightChar();
    final pillar = yearChart.getYear();
    final scores = {for (final name in elementOrder) name: 0.0};
    final stemElement = pillar.getHeavenStem().getElement().getName();
    scores[stemElement] = scores[stemElement]! + 1;
    for (final hidden in pillar.getEarthBranch().getHideHeavenStems()) {
      final weight = switch (hidden.getType()) {
        HideHeavenStemType.MAIN => 1.0,
        HideHeavenStemType.MIDDLE => 0.55,
        HideHeavenStemType.RESIDUAL => 0.3,
      };
      final name = hidden.getHeavenStem().getElement().getName();
      scores[name] = scores[name]! + weight;
    }

    final relations = <String>[];
    final labels = ['年', '月', '日', '时'];
    final currentBranch = pillar.getEarthBranch();
    final currentStem = pillar.getHeavenStem();
    for (var index = 0; index < profile.pillars.length; index++) {
      final natal = profile.pillars[index];
      if (natal.getEarthBranch().getCombine() == currentBranch) {
        relations.add(
          '今岁${currentBranch.getName()}与${labels[index]}支${natal.getEarthBranch().getName()}相合',
        );
      }
      if (natal.getEarthBranch().getOpposite() == currentBranch) {
        relations.add(
          '今岁${currentBranch.getName()}与${labels[index]}支${natal.getEarthBranch().getName()}相冲',
        );
      }
      if (natal.getEarthBranch().getHarm() == currentBranch) {
        relations.add(
          '今岁${currentBranch.getName()}与${labels[index]}支${natal.getEarthBranch().getName()}相害',
        );
      }
      if (natal.getHeavenStem().getCombine() == currentStem) {
        relations.add(
          '今岁${currentStem.getName()}与${labels[index]}干${natal.getHeavenStem().getName()}相合',
        );
      }
    }

    return YearInfluence._(
      pillar: pillar,
      elementScores: scores,
      relations: relations,
    );
  }

  final SixtyCycle pillar;
  final Map<String, double> elementScores;
  final List<String> relations;
}
