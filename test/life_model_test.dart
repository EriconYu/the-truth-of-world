import 'package:flutter_test/flutter_test.dart';

import 'package:guanwo/life_model.dart';
import 'package:guanwo/ziwei_lens.dart';

void main() {
  test('compares structural shape separately from phase timing', () {
    final first = StructuralField(
      lens: ChartLensKind.bazi,
      nodes: const [
        LifeNode(
          id: 'self',
          domain: LifeDomain.self,
          label: '自身',
          intensity: 0.8,
        ),
        LifeNode(
          id: 'encounter',
          domain: LifeDomain.encounter,
          label: '相遇',
          intensity: 0.5,
        ),
      ],
      links: const [],
      phases: [
        LifePhase(
          id: 'phase-a',
          label: '相位 A',
          start: DateTime(2020),
          end: DateTime(2030),
          offsetYears: 0,
        ),
      ],
    );
    final second = StructuralField(
      lens: ChartLensKind.ziwei,
      nodes: const [
        LifeNode(
          id: 'self',
          domain: LifeDomain.self,
          label: '自身',
          intensity: 0.8,
        ),
        LifeNode(
          id: 'encounter',
          domain: LifeDomain.encounter,
          label: '相遇',
          intensity: 0.5,
        ),
      ],
      links: const [],
      phases: [
        LifePhase(
          id: 'phase-b',
          label: '相位 B',
          start: DateTime(2025),
          end: DateTime(2035),
          offsetYears: 5,
        ),
      ],
    );

    expect(first.shapeSimilarity(second), closeTo(1, 0.0001));
    expect(second.phases.single.offsetYears, 5);
    expect(first.lens, ChartLensKind.bazi);
    expect(second.lens, ChartLensKind.ziwei);
  });

  test(
    'keeps hidden forces in the field without presenting them as visible',
    () {
      const node = LifeNode(
        id: 'belonging',
        domain: LifeDomain.belonging,
        label: '归属',
        intensity: 0.4,
        visible: false,
      );

      expect(node.intensity, 0.4);
      expect(node.visible, isFalse);
    },
  );

  test('projects a local dart_iztro chart into the shared field', () async {
    final field = await ZiweiLens().calculate(
      birth: DateTime(1990, 1, 1, 12),
      gender: 'male',
    );

    expect(field.lens, ChartLensKind.ziwei);
    expect(field.nodes, hasLength(12));
    expect(field.nodes.every((node) => node.intensity > 0), isTrue);
  });
}
