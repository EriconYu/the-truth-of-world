import 'dart:math' as math;

/// The shared language used by every chart lens in Guanwo.
///
/// A Bazi or Ziwei chart is a projection of a person, not the person itself.
/// Lens adapters should translate chart-specific facts into this model before
/// the UI, comparison tools, or AI explanations consume them.

enum LifeDomain {
  ancestry,
  household,
  self,
  encounter,
  vocation,
  resources,
  movement,
  creation,
  belonging,
  innerLife,
}

enum ForceKind {
  nourish,
  restrain,
  attract,
  collide,
  transform,
  reveal,
  conceal,
}

enum ChartLensKind { bazi, ziwei }

class LifeNode {
  const LifeNode({
    required this.id,
    required this.domain,
    required this.label,
    required this.intensity,
    this.visible = true,
  });

  final String id;
  final LifeDomain domain;
  final String label;

  /// A relative value in the [0, 1] range. It is not a prediction score.
  final double intensity;

  /// False means the force exists in the model but is currently in shadow.
  final bool visible;
}

class LifeLink {
  const LifeLink({
    required this.from,
    required this.to,
    required this.kind,
    required this.strength,
  });

  final String from;
  final String to;
  final ForceKind kind;

  /// A relative relationship strength in the [0, 1] range.
  final double strength;
}

class LifePhase {
  const LifePhase({
    required this.id,
    required this.label,
    required this.start,
    required this.end,
    this.offsetYears = 0,
  });

  final String id;
  final String label;
  final DateTime start;
  final DateTime end;

  /// Used when comparing two people whose structurally similar phases do not
  /// occur at the same age. Positive values mean this phase arrives later.
  final int offsetYears;
}

class LifeObservation {
  const LifeObservation({
    required this.id,
    required this.occurredAt,
    required this.title,
    required this.note,
    this.domains = const <LifeDomain>[],
    this.source = ObservationSource.user,
  });

  final String id;
  final DateTime occurredAt;
  final String title;
  final String note;
  final List<LifeDomain> domains;
  final ObservationSource source;
}

enum ObservationSource { user, imported, aiSuggested }

class StructuralField {
  const StructuralField({
    required this.lens,
    required this.nodes,
    required this.links,
    this.phases = const <LifePhase>[],
  });

  final ChartLensKind lens;
  final List<LifeNode> nodes;
  final List<LifeLink> links;
  final List<LifePhase> phases;

  /// Compares shape, not current time. This is the value used to find
  /// structurally similar people before applying a phase offset.
  double shapeSimilarity(StructuralField other) {
    final left = _domainVector();
    final right = other._domainVector();
    var dot = 0.0;
    var leftLength = 0.0;
    var rightLength = 0.0;
    for (final domain in LifeDomain.values) {
      final a = left[domain] ?? 0;
      final b = right[domain] ?? 0;
      dot += a * b;
      leftLength += a * a;
      rightLength += b * b;
    }
    if (leftLength == 0 || rightLength == 0) return 0;
    return dot / (math.sqrt(leftLength) * math.sqrt(rightLength));
  }

  Map<LifeDomain, double> _domainVector() {
    final vector = {for (final domain in LifeDomain.values) domain: 0.0};
    for (final node in nodes) {
      vector[node.domain] = vector[node.domain]! + node.intensity;
    }
    return vector;
  }
}

class PersonField {
  const PersonField({
    required this.id,
    required this.name,
    required this.projections,
    this.observations = const <LifeObservation>[],
  });

  final String id;
  final String name;
  final Map<ChartLensKind, StructuralField> projections;
  final List<LifeObservation> observations;

  StructuralField? projectionFor(ChartLensKind lens) => projections[lens];
}
