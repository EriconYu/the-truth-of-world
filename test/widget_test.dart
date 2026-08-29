import 'package:flutter_test/flutter_test.dart';
import 'package:bazi_calendar/main.dart';
import 'package:bazi_calendar/app_localizations.dart';
import 'package:bazi_calendar/bazi_profile.dart';
import 'package:flutter/material.dart';
import 'package:tyme/tyme.dart';

void main() {
  testWidgets('shows the unformed person field and birth controls', (
    tester,
  ) async {
    await tester.pumpWidget(const BaziApp());
    expect(find.text('观我'), findsOneWidget);
    expect(find.text('观一个人，如何在天地间生成。'), findsOneWidget);
    expect(find.text('生成命象'), findsOneWidget);
    expect(find.text('未定之象'), findsOneWidget);
  });

  testWidgets('creates the full person field on a mobile viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BaziApp());
    await tester.tap(find.text('选择日期'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('选择出生日期'), findsOneWidget);

    await tester.tap(find.text('确定'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('生成命象'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('本象'), findsOneWidget);
    expect(find.text('结构之中'), findsOneWidget);
    expect(find.text('四时有位'), findsOneWidget);
    expect(find.text('天地人'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester
        .widget<SegmentedButton<bool>>(find.byType(SegmentedButton<bool>))
        .onSelectionChanged!({true});
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('时间进入结构，\n人也随之显现。'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('builds a normalized five-element profile from four pillars', () {
    final chart = SolarTime.fromYmdHms(
      1990,
      1,
      1,
      12,
      0,
      0,
    ).getLunarHour().getEightChar();
    final profile = BaziProfile.fromChart(chart);

    expect(profile.elements, hasLength(5));
    expect(
      profile.elements.fold<double>(0, (sum, item) => sum + item.ratio),
      closeTo(1, 0.0001),
    );
    expect(profile.pillars, hasLength(4));
    expect(profile.element(profile.dayMasterElement).score, greaterThan(0));
  });

  test('all supported languages contain the complete translation key set', () {
    for (final entry in AppText.missingTranslationKeys.entries) {
      expect(entry.value, isEmpty, reason: '${entry.key}: ${entry.value}');
    }
  });

  testWidgets('switches between English and Traditional Chinese', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const BaziApp());
    tester
        .widget<PopupMenuButton<AppLanguage>>(
          find.byKey(const ValueKey('language-menu')),
        )
        .onSelected!(AppLanguage.english);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Generate portrait'), findsOneWidget);
    expect(find.text('See how a person comes into being.'), findsOneWidget);

    tester
        .widget<PopupMenuButton<AppLanguage>>(
          find.byKey(const ValueKey('language-menu')),
        )
        .onSelected!(AppLanguage.traditional);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('觀我'), findsOneWidget);
    expect(find.text('生成命象'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
