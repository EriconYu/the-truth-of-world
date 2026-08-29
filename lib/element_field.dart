import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_localizations.dart';
import 'bazi_profile.dart';

const elementColors = <String, Color>{
  '木': Color(0xff4f8f6b),
  '火': Color(0xffd65f45),
  '土': Color(0xffc59a52),
  '金': Color(0xffaab7b8),
  '水': Color(0xff4d7896),
};

class ElementField extends StatelessWidget {
  const ElementField({
    super.key,
    required this.profile,
    required this.influence,
    required this.strings,
    required this.showCurrentYear,
    required this.selectedElement,
    required this.animation,
    required this.onElementSelected,
  });

  final BaziProfile profile;
  final YearInfluence influence;
  final AppText strings;
  final bool showCurrentYear;
  final String selectedElement;
  final Animation<double> animation;
  final ValueChanged<String> onElementSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return Semantics(
        label: strings.t('fieldSemantics', {
          'master': profile.dayMaster.getName(),
          'element': strings.elementName(selectedElement),
        }),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (details) {
            final hit = _hitTest(size, details.localPosition);
            if (hit != null) onElementSelected(hit);
          },
          child: CustomPaint(
            painter: ElementFieldPainter(
              profile: profile,
              influence: influence,
              strings: strings,
              showCurrentYear: showCurrentYear,
              selectedElement: selectedElement,
              animation: animation,
            ),
            size: Size.infinite,
          ),
        ),
      );
    },
  );

  String? _hitTest(Size size, Offset tap) {
    final geometry = FieldGeometry(size);
    String? closest;
    var closestDistance = double.infinity;
    for (var index = 0; index < elementOrder.length; index++) {
      final distance = (tap - geometry.elementPoint(index)).distance;
      if (distance < 54 && distance < closestDistance) {
        closest = elementOrder[index];
        closestDistance = distance;
      }
    }
    return closest;
  }
}

class FieldGeometry {
  FieldGeometry(this.size)
    : center = Offset(size.width / 2, size.height / 2),
      orbitRadius = math.min(size.width, size.height) * 0.305;

  final Size size;
  final Offset center;
  final double orbitRadius;

  Offset elementPoint(int index) {
    final angle = -math.pi / 2 + index * math.pi * 2 / 5;
    return center + Offset(math.cos(angle), math.sin(angle)) * orbitRadius;
  }
}

class ElementFieldPainter extends CustomPainter {
  ElementFieldPainter({
    required this.profile,
    required this.influence,
    required this.strings,
    required this.showCurrentYear,
    required this.selectedElement,
    required this.animation,
  }) : super(repaint: animation);

  final BaziProfile profile;
  final YearInfluence influence;
  final AppText strings;
  final bool showCurrentYear;
  final String selectedElement;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = FieldGeometry(size);
    final center = geometry.center;
    final orbit = geometry.orbitRadius;
    final phase = animation.value;
    final pulse = (math.sin(phase * math.pi * 2) + 1) / 2;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xff13231f),
    );
    _drawAtmosphere(canvas, size, center, orbit, phase);
    _drawTemporalRings(canvas, geometry, phase);
    _drawCycles(canvas, geometry, phase);
    _drawRestraints(canvas, geometry);
    _drawCenterConnections(canvas, geometry, phase);
    if (showCurrentYear) {
      _drawCurrentYear(canvas, size, geometry, phase);
    }
    _drawPillarMarkers(canvas, geometry, phase);
    _drawElements(canvas, geometry, pulse, phase);
    _drawCenter(canvas, center, pulse);
    _drawModeMark(canvas, size);
  }

  void _drawAtmosphere(
    Canvas canvas,
    Size size,
    Offset center,
    double orbit,
    double phase,
  ) {
    final wash = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xff29463e).withValues(alpha: 0.52),
          const Color(0xff13231f).withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: orbit * 1.65));
    canvas.drawCircle(center, orbit * 1.65, wash);

    final currentColors = [
      const Color(0xff5f9980),
      const Color(0xff527c92),
      const Color(0xffb87b55),
    ];
    for (var index = 0; index < currentColors.length; index++) {
      final shift = math.sin(phase * math.pi * 2 + index * 1.7) * 24;
      final path = Path()
        ..moveTo(-30, size.height * (0.72 - index * 0.16) + shift)
        ..cubicTo(
          size.width * 0.25,
          size.height * (0.28 + index * 0.08) - shift,
          size.width * 0.68,
          size.height * (0.85 - index * 0.18) + shift,
          size.width + 30,
          size.height * (0.2 + index * 0.12) - shift,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = currentColors[index].withValues(alpha: 0.08)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8 + index * 0.35,
      );
    }

    final ringPaint = Paint()
      ..color = const Color(0xffd9ddd1).withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final scale in [0.48, 0.92, 1.32]) {
      canvas.drawCircle(center, orbit * scale, ringPaint);
    }

    final crossPaint = Paint()
      ..color = const Color(0xffd9ddd1).withValues(alpha: 0.045)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(center.dx, 18),
      Offset(center.dx, size.height - 18),
      crossPaint,
    );
    canvas.drawLine(
      Offset(18, center.dy),
      Offset(size.width - 18, center.dy),
      crossPaint,
    );
  }

  void _drawTemporalRings(Canvas canvas, FieldGeometry geometry, double phase) {
    for (var ring = 0; ring < 3; ring++) {
      final radius = geometry.orbitRadius * (0.62 + ring * 0.34);
      final rect = Rect.fromCircle(center: geometry.center, radius: radius);
      final direction = ring.isEven ? 1.0 : -1.0;
      final baseAngle = phase * math.pi * 2 * direction + ring * 0.9;
      final paint = Paint()
        ..color = const Color(0xffd8ddd3).withValues(alpha: 0.12 - ring * 0.018)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = ring == 1 ? 1.4 : 0.8;
      for (var segment = 0; segment < 5; segment++) {
        final start = baseAngle + segment * math.pi * 2 / 5;
        canvas.drawArc(rect, start, 0.28 + ring * 0.04, false, paint);
      }
    }
  }

  void _drawCycles(Canvas canvas, FieldGeometry geometry, double phase) {
    final paint = Paint()
      ..color = const Color(0xffcdd8cd).withValues(alpha: 0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path();
    for (var index = 0; index < elementOrder.length; index++) {
      final point = geometry.elementPoint(index);
      if (index == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    for (var index = 0; index < elementOrder.length; index++) {
      final start = geometry.elementPoint(index);
      final end = geometry.elementPoint((index + 1) % elementOrder.length);
      for (var particle = 0; particle < 2; particle++) {
        final progress = (phase + index * 0.137 + particle * 0.5) % 1;
        final point = Offset.lerp(start, end, progress)!;
        final color = elementColors[elementOrder[index]]!;
        canvas.drawCircle(
          point,
          5,
          Paint()..color = color.withValues(alpha: 0.1),
        );
        canvas.drawCircle(
          point,
          1.7,
          Paint()..color = color.withValues(alpha: 0.86),
        );
      }
    }
  }

  void _drawRestraints(Canvas canvas, FieldGeometry geometry) {
    final paint = Paint()
      ..color = const Color(0xffd4a970).withValues(alpha: 0.13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var index = 0; index < elementOrder.length; index++) {
      canvas.drawLine(
        geometry.elementPoint(index),
        geometry.elementPoint((index + 2) % 5),
        paint,
      );
    }
  }

  void _drawCenterConnections(
    Canvas canvas,
    FieldGeometry geometry,
    double phase,
  ) {
    for (var index = 0; index < elementOrder.length; index++) {
      final presence = profile.elements[index];
      final isSelected = presence.name == selectedElement;
      final paint = Paint()
        ..color = elementColors[presence.name]!.withValues(
          alpha: isSelected ? 0.7 : 0.18,
        )
        ..strokeWidth = 0.8 + presence.ratio * (isSelected ? 10 : 5);
      canvas.drawLine(geometry.center, geometry.elementPoint(index), paint);
      if (isSelected) {
        final progress = 0.18 + ((phase * 1.6) % 1) * 0.68;
        final point = Offset.lerp(
          geometry.center,
          geometry.elementPoint(index),
          progress,
        )!;
        canvas.drawCircle(
          point,
          3.2,
          Paint()..color = elementColors[presence.name]!.withValues(alpha: 0.9),
        );
      }
    }
  }

  void _drawCurrentYear(
    Canvas canvas,
    Size size,
    FieldGeometry geometry,
    double phase,
  ) {
    final start = Offset(size.width * 0.82, -18);
    final control = Offset(size.width * 0.96, size.height * 0.34);
    final end = geometry.center;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xffe1b85f).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (var index = 0; index < 3; index++) {
      final progress = (phase * 0.72 + index / 3) % 1;
      final point = _quadraticPoint(start, control, end, progress);
      canvas.drawCircle(
        point,
        4.5,
        Paint()..color = const Color(0xffe1b85f).withValues(alpha: 0.12),
      );
      canvas.drawCircle(
        point,
        1.8,
        Paint()..color = const Color(0xffe1b85f).withValues(alpha: 0.9),
      );
    }
  }

  Offset _quadraticPoint(Offset start, Offset control, Offset end, double t) {
    final inverse = 1 - t;
    return Offset(
      inverse * inverse * start.dx +
          2 * inverse * t * control.dx +
          t * t * end.dx,
      inverse * inverse * start.dy +
          2 * inverse * t * control.dy +
          t * t * end.dy,
    );
  }

  void _drawPillarMarkers(Canvas canvas, FieldGeometry geometry, double phase) {
    final pillarRadius = geometry.orbitRadius * 1.28;
    for (var index = 0; index < profile.pillars.length; index++) {
      final angle = math.pi / 4 + index * math.pi / 2;
      final point =
          geometry.center +
          Offset(math.cos(angle), math.sin(angle)) * pillarRadius;
      final breath =
          (math.sin(phase * math.pi * 2 + index * math.pi / 2) + 1) / 2;
      canvas.drawCircle(
        point,
        14 + breath * 2,
        Paint()..color = const Color(0xffecede5).withValues(alpha: 0.08),
      );
      canvas.drawCircle(
        point,
        15 + breath * 3,
        Paint()
          ..color = const Color(
            0xffecede5,
          ).withValues(alpha: 0.13 + breath * 0.12)
          ..style = PaintingStyle.stroke,
      );
      _text(
        canvas,
        '${strings.pillarShort(index)} ${profile.pillars[index].getName()}',
        point + const Offset(0, 24),
        const TextStyle(color: Color(0xffaebbb3), fontSize: 10),
      );
    }
  }

  void _drawElements(
    Canvas canvas,
    FieldGeometry geometry,
    double pulse,
    double phase,
  ) {
    for (var index = 0; index < elementOrder.length; index++) {
      final presence = profile.elements[index];
      final point = geometry.elementPoint(index);
      final selected = presence.name == selectedElement;
      final current = influence.elementScores[presence.name] ?? 0;
      final nodeBreath = math.sin(phase * math.pi * 2 + index * 1.12) * 1.8;
      final radius = 18 + presence.ratio * 72 + nodeBreath;

      if (showCurrentYear && current > 0) {
        canvas.drawCircle(
          point,
          radius + 7 + pulse * 4,
          Paint()
            ..color = const Color(0xffe1b85f).withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1 + current * 0.7,
        );
      }
      if (selected) {
        canvas.drawCircle(
          point,
          radius + 8 + pulse * 5,
          Paint()
            ..color = elementColors[presence.name]!.withValues(
              alpha: 0.18 + pulse * 0.16,
            )
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      canvas.drawCircle(
        point,
        radius,
        Paint()..color = elementColors[presence.name]!.withValues(alpha: 0.88),
      );
      canvas.drawCircle(
        point - Offset(radius * 0.2, radius * 0.25),
        radius * 0.56,
        Paint()..color = Colors.white.withValues(alpha: 0.07),
      );
      _text(
        canvas,
        presence.name,
        point,
        TextStyle(
          color: Colors.white,
          fontFamily: 'SourceHanSansCN',
          fontSize: 15 + radius * 0.22,
          fontWeight: FontWeight.w600,
        ),
      );
      _text(
        canvas,
        '${(presence.ratio * 100).round()}%',
        point + Offset(0, radius + 13),
        const TextStyle(color: Color(0xffaebbb3), fontSize: 10),
      );
    }
  }

  void _drawCenter(Canvas canvas, Offset center, double pulse) {
    final color = elementColors[profile.dayMasterElement]!;
    canvas.drawCircle(
      center,
      40 + pulse * 2,
      Paint()..color = const Color(0xff0c1815),
    );
    canvas.drawCircle(
      center,
      40 + pulse * 2,
      Paint()
        ..color = color.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    _text(
      canvas,
      profile.dayMaster.getName(),
      center - const Offset(0, 4),
      const TextStyle(
        color: Color(0xfff4f0df),
        fontFamily: 'SourceHanSansCN',
        fontSize: 28,
        fontWeight: FontWeight.w600,
      ),
    );
    _text(
      canvas,
      strings.t('center'),
      center + const Offset(0, 22),
      const TextStyle(color: Color(0xff8da098), fontSize: 9),
    );
  }

  void _drawModeMark(Canvas canvas, Size size) {
    final text = showCurrentYear
        ? strings.t('modeYearMark', {
            'year': DateTime.now().year,
            'pillar': influence.pillar.getName(),
          })
        : strings.t('modeNatalMark');
    _text(
      canvas,
      text,
      Offset(size.width / 2, 20),
      TextStyle(
        color: showCurrentYear
            ? const Color(0xffe1b85f)
            : const Color(0xff93a69e),
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant ElementFieldPainter oldDelegate) =>
      oldDelegate.profile != profile ||
      oldDelegate.influence != influence ||
      oldDelegate.strings.language != strings.language ||
      oldDelegate.showCurrentYear != showCurrentYear ||
      oldDelegate.selectedElement != selectedElement;
}
