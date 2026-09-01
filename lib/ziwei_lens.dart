import 'package:dart_iztro/dart_iztro.dart';
import 'package:get/get.dart';

import 'life_model.dart';

/// Converts dart_iztro's chart facts into Guanwo's shared life model.
///
/// The adapter deliberately keeps the source package's map-shaped response at
/// this boundary. UI code only receives semantic nodes and phases, so a future
/// chart engine can be added without changing the person model.
class ZiweiLens {
  ZiweiLens({DartIztro? engine}) : _engine = engine ?? DartIztro();

  final DartIztro _engine;
  static bool _translationsReady = false;

  Future<StructuralField> calculate({
    required DateTime birth,
    required String gender,
    bool isLunar = false,
    bool isLeap = true,
  }) async {
    _ensureTranslations();
    final chart = await _engine.calculateChart(
      year: birth.year,
      month: birth.month,
      day: birth.day,
      hour: birth.hour,
      minute: birth.minute,
      isLunar: isLunar,
      isLeap: isLeap,
      gender: gender,
    );

    final rawPalaces = chart['palaces'];
    if (rawPalaces is! List) {
      throw const FormatException('Ziwei chart did not contain palaces.');
    }

    final nodes = <LifeNode>[];
    for (final rawPalace in rawPalaces) {
      if (rawPalace is! Map) continue;
      final name = '${rawPalace['name'] ?? ''}';
      final domain = _domainForPalace(name);
      final majorStars = _listLength(rawPalace['majorStars']);
      final minorStars = _listLength(rawPalace['minorStars']);
      final adjectiveStars = _listLength(rawPalace['adjectiveStars']);

      // Density is a visualization input, not a fate or quality score.
      final intensity =
          (majorStars * 0.18 + minorStars * 0.06 + adjectiveStars * 0.02)
              .clamp(0.08, 1.0)
              .toDouble();
      nodes.add(
        LifeNode(
          id: 'ziwei-$name',
          domain: domain,
          label: name,
          intensity: intensity,
        ),
      );
    }

    return StructuralField(
      lens: ChartLensKind.ziwei,
      nodes: nodes,
      links: const <LifeLink>[],
    );
  }

  static void _ensureTranslations() {
    if (_translationsReady) return;
    IztroTranslationService.init(initialLocale: 'zh_CN');
    Get.addTranslations(IztroTranslationService().keys);
    _translationsReady = true;
  }

  static int _listLength(Object? value) => value is List ? value.length : 0;

  static LifeDomain _domainForPalace(String name) {
    if (_containsAny(name, const ['命', '身'])) return LifeDomain.self;
    if (_containsAny(name, const ['兄弟', '父母', '田宅'])) {
      return LifeDomain.household;
    }
    if (_containsAny(name, const ['夫妻', '子女', '仆役', '交友'])) {
      return LifeDomain.encounter;
    }
    if (_containsAny(name, const ['官禄', '事业'])) return LifeDomain.vocation;
    if (_containsAny(name, const ['财帛'])) return LifeDomain.resources;
    if (_containsAny(name, const ['福德'])) return LifeDomain.innerLife;
    if (_containsAny(name, const ['迁移'])) return LifeDomain.movement;
    if (_containsAny(name, const ['疾厄'])) return LifeDomain.belonging;
    return LifeDomain.creation;
  }

  static bool _containsAny(String value, List<String> candidates) =>
      candidates.any(value.contains);
}
