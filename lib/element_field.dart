import 'dart:math' as math;

import 'package:flutter/material.dart';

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
    required this.showCurrentYear,
    required this.selectedElement,
    required this.animation,
    required this.onElementSelected,
  });

  final BaziProfile profile;
  final YearInfluence influence;
  final bool showCurrentYear;
  final String selectedElement;
  final Animation<double> animation;
  final ValueChanged<String> onElementSelected;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return Semantics(
        label: '五行命象关系图，中心为${profile.dayMaster.getName()}，当前选择$selectedElement',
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
    required this.showCurrentYear,
    required this.selectedElement,
    required this.animation,
  }) : super(repaint: animation);

  final BaziProfile profile;
  final YearInfluence influence;
  final bool showCurrentYear;
  final String selectedElement;
  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final geometry = FieldGeometry(size);
    final center = geometry.center;
    final orbit = geometry.orbitRadius;
    final pulse = (math.sin(animation.value * math.pi * 2) + 1) / 2;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xff13231f),
    );
    _drawAtmosphere(canvas, size, center, orbit);
    _drawCycles(canvas, geometry);
    _drawRestraints(canvas, geometry);
    _drawCenterConnections(canvas, geometry);
    _drawPillarMarkers(canvas, geometry);
    _drawElements(canvas, geometry, pulse);
    _drawCenter(canvas, center, pulse);
    _drawModeMark(canvas, size);
  }

  void _drawAtmosphere(Canvas canvas, Size size, Offset center, double orbit) {
    final wash = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xff29463e).withValues(alpha: 0.52),
          const Color(0xff13231f).withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: orbit * 1.65));
    canvas.drawCircle(center, orbit * 1.65, wash);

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

  void _drawCycles(Canvas canvas, FieldGeometry geometry) {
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

  void _drawCenterConnections(Canvas canvas, FieldGeometry geometry) {
    for (var index = 0; index < elementOrder.length; index++) {
      final presence = profile.elements[index];
      final isSelected = presence.name == selectedElement;
      final paint = Paint()
        ..color = elementColors[presence.name]!.withValues(
          alpha: isSelected ? 0.7 : 0.18,
        )
        ..strokeWidth = 0.8 + presence.ratio * (isSelected ? 10 : 5);
      canvas.drawLine(geometry.center, geometry.elementPoint(index), paint);
    }
  }

  void _drawPillarMarkers(Canvas canvas, FieldGeometry geometry) {
    final labels = ['年', '月', '日', '时'];
    final pillarRadius = geometry.orbitRadius * 1.28;
    for (var index = 0; index < profile.pillars.length; index++) {
      final angle = math.pi / 4 + index * math.pi / 2;
      final point =
          geometry.center +
          Offset(math.cos(angle), math.sin(angle)) * pillarRadius;
      canvas.drawCircle(
        point,
        15,
        Paint()..color = const Color(0xffecede5).withValues(alpha: 0.08),
      );
      canvas.drawCircle(
        point,
        15,
        Paint()
          ..color = const Color(0xffecede5).withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke,
      );
      _text(
        canvas,
        '${labels[index]} ${profile.pillars[index].getName()}',
        point + const Offset(0, 24),
        const TextStyle(color: Color(0xffaebbb3), fontSize: 10),
      );
    }
  }

  void _drawElements(Canvas canvas, FieldGeometry geometry, double pulse) {
    for (var index = 0; index < elementOrder.length; index++) {
      final presence = profile.elements[index];
      final point = geometry.elementPoint(index);
      final selected = presence.name == selectedElement;
      final current = influence.elementScores[presence.name] ?? 0;
      final radius = 18 + presence.ratio * 72;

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
          radius + 9,
          Paint()
            ..color = elementColors[presence.name]!.withValues(alpha: 0.28)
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
      '日主',
      center + const Offset(0, 22),
      const TextStyle(color: Color(0xff8da098), fontSize: 9),
    );
  }

  void _drawModeMark(Canvas canvas, Size size) {
    final text = showCurrentYear
        ? '${DateTime.now().year} · ${influence.pillar.getName()}入场'
        : '本象 · 出生时空截面';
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
      oldDelegate.showCurrentYear != showCurrentYear ||
      oldDelegate.selectedElement != selectedElement;
}
