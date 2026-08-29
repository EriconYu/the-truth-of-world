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
}

enum YearRelationKind { branchCombine, branchOpposite, branchHarm, stemCombine }

class YearRelation {
  const YearRelation({
    required this.kind,
    required this.pillarIndex,
    required this.current,
    required this.natal,
  });

  final YearRelationKind kind;
  final int pillarIndex;
  final String current;
  final String natal;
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

    final relations = <YearRelation>[];
    final currentBranch = pillar.getEarthBranch();
    final currentStem = pillar.getHeavenStem();
    for (var index = 0; index < profile.pillars.length; index++) {
      final natal = profile.pillars[index];
      if (natal.getEarthBranch().getCombine() == currentBranch) {
        relations.add(
          YearRelation(
            kind: YearRelationKind.branchCombine,
            pillarIndex: index,
            current: currentBranch.getName(),
            natal: natal.getEarthBranch().getName(),
          ),
        );
      }
      if (natal.getEarthBranch().getOpposite() == currentBranch) {
        relations.add(
          YearRelation(
            kind: YearRelationKind.branchOpposite,
            pillarIndex: index,
            current: currentBranch.getName(),
            natal: natal.getEarthBranch().getName(),
          ),
        );
      }
      if (natal.getEarthBranch().getHarm() == currentBranch) {
        relations.add(
          YearRelation(
            kind: YearRelationKind.branchHarm,
            pillarIndex: index,
            current: currentBranch.getName(),
            natal: natal.getEarthBranch().getName(),
          ),
        );
      }
      if (natal.getHeavenStem().getCombine() == currentStem) {
        relations.add(
          YearRelation(
            kind: YearRelationKind.stemCombine,
            pillarIndex: index,
            current: currentStem.getName(),
            natal: natal.getHeavenStem().getName(),
          ),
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
  final List<YearRelation> relations;
}
