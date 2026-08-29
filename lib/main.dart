import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:tyme/tyme.dart';

import 'app_localizations.dart';
import 'bazi_profile.dart';
import 'element_field.dart';

void main() => runApp(const BaziApp());

class BaziApp extends StatefulWidget {
  const BaziApp({super.key});

  @override
  State<BaziApp> createState() => _BaziAppState();
}

class _BaziAppState extends State<BaziApp> {
  AppLanguage language = AppLanguage.simplified;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: language.locale,
    supportedLocales: AppLanguage.values.map((item) => item.locale),
    localizationsDelegates: const [
      AppText.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    onGenerateTitle: (context) => AppText.of(context).t('appTitle'),
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xffeef0eb),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff315f50),
        primary: const Color(0xff315f50),
        surface: const Color(0xfff7f8f4),
      ),
      fontFamily: 'SourceHanSansCN',
      textTheme: const TextTheme(
        bodyMedium: TextStyle(color: Color(0xff26302c), height: 1.65),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Color(0xfff7f8f4),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: Color(0xffcdd2cc)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: Color(0xffcdd2cc)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
          borderSide: BorderSide(color: Color(0xff315f50), width: 1.5),
        ),
      ),
    ),
    home: BaziPage(
      language: language,
      onLanguageChanged: (value) => setState(() => language = value),
    ),
  );
}

class BaziPage extends StatefulWidget {
  const BaziPage({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  State<BaziPage> createState() => _BaziPageState();
}

class _BaziPageState extends State<BaziPage>
    with SingleTickerProviderStateMixin {
  DateTime? birthDate;
  TimeOfDay birthTime = const TimeOfDay(hour: 12, minute: 0);
  int timezone = 8;
  BaziProfile? profile;
  YearInfluence? influence;
  String? errorKey;
  String selectedElement = '木';
  bool showCurrentYear = false;
  late final AnimationController fieldAnimation;

  @override
  void initState() {
    super.initState();
    fieldAnimation = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();
  }

  @override
  void dispose() {
    fieldAnimation.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final text = AppText.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime(2099, 12, 31),
      helpText: text.t('pickBirthDate'),
      cancelText: text.t('cancel'),
      confirmText: text.t('confirm'),
    );
    if (picked != null) setState(() => birthDate = picked);
  }

  Future<void> pickTime() async {
    final text = AppText.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: birthTime,
      helpText: text.t('pickBirthTime'),
      cancelText: text.t('cancel'),
      confirmText: text.t('confirm'),
    );
    if (picked != null) setState(() => birthTime = picked);
  }

  void calculate() {
    final date = birthDate;
    if (date == null) {
      setState(() => errorKey = 'errorDate');
      return;
    }
    try {
      final solar = SolarTime.fromYmdHms(
        date.year,
        date.month,
        date.day,
        birthTime.hour,
        birthTime.minute,
        0,
      );
      final nextProfile = BaziProfile.fromChart(
        solar.getLunarHour().getEightChar(),
      );
      setState(() {
        profile = nextProfile;
        influence = YearInfluence.forDate(nextProfile, DateTime.now());
        selectedElement = nextProfile.dominant.name;
        showCurrentYear = false;
        errorKey = null;
      });
    } catch (_) {
      setState(() => errorKey = 'errorInvalid');
    }
  }

  String get zoneText => timezone >= 0 ? 'UTC+$timezone' : 'UTC$timezone';

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final material = MaterialLocalizations.of(context);
    final dateText = birthDate == null
        ? text.t('chooseDate')
        : material.formatMediumDate(birthDate!);
    final timeText = material.formatTimeOfDay(birthTime);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _IdentityHeader(
                      animation: fieldAnimation,
                      language: widget.language,
                      onLanguageChanged: widget.onLanguageChanged,
                    ),
                    const _Opening(),
                    const SizedBox(height: 30),
                    _BirthBand(
                      dateText: dateText,
                      timeText: timeText,
                      timezone: timezone,
                      error: errorKey == null ? null : text.t(errorKey!),
                      onDate: pickDate,
                      onTime: pickTime,
                      onZone: (value) => setState(() => timezone = value),
                      onSubmit: calculate,
                    ),
                    const SizedBox(height: 26),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 780),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.035),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                      child: profile == null
                          ? KeyedSubtree(
                              key: const ValueKey('unformed-field'),
                              child: _UnformedField(animation: fieldAnimation),
                            )
                          : KeyedSubtree(
                              key: const ValueKey('formed-field'),
                              child: _ProfileView(
                                profile: profile!,
                                influence: influence!,
                                birthDate: birthDate!,
                                birthTime: birthTime,
                                zoneText: zoneText,
                                selectedElement: selectedElement,
                                showCurrentYear: showCurrentYear,
                                animation: fieldAnimation,
                                onElementSelected: (name) =>
                                    setState(() => selectedElement = name),
                                onModeChanged: (value) =>
                                    setState(() => showCurrentYear = value),
                              ),
                            ),
                    ),
                    const SizedBox(height: 54),
                    _EvolutionTimeline(animation: fieldAnimation),
                    const SizedBox(height: 34),
                    const _MethodNote(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader({
    required this.animation,
    required this.language,
    required this.onLanguageChanged,
  });

  final Animation<double> animation;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 560;
          return Row(
            children: [
              AnimatedBuilder(
                animation: animation,
                builder: (context, child) {
                  final breath =
                      (math.sin(animation.value * math.pi * 2) + 1) / 2;
                  return Transform.rotate(
                    angle: math.sin(animation.value * math.pi * 2) * 0.018,
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xff13231f),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(4),
                        ),
                        border: Border.all(
                          color: const Color(
                            0xffb99a5e,
                          ).withValues(alpha: 0.25 + breath * 0.35),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(
                              0xff315f50,
                            ).withValues(alpha: 0.08 + breath * 0.08),
                            blurRadius: 12 + breath * 8,
                          ),
                        ],
                      ),
                      child: child,
                    ),
                  );
                },
                child: const Text(
                  '观',
                  style: TextStyle(
                    color: Color(0xffedf0e7),
                    fontFamily: 'SourceHanSansCN',
                    fontSize: 22,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      text.t('brand'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!compact)
                      Text(
                        text.t('brandTagline'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xff6a756f),
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
              ),
              if (!compact) ...[
                const Icon(
                  Icons.lock_outline,
                  size: 15,
                  color: Color(0xff6a756f),
                ),
                const SizedBox(width: 6),
                Text(
                  text.t('localOnly'),
                  style: const TextStyle(
                    color: Color(0xff6a756f),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              PopupMenuButton<AppLanguage>(
                key: const ValueKey('language-menu'),
                tooltip: text.t('language'),
                initialValue: language,
                onSelected: onLanguageChanged,
                itemBuilder: (context) => [
                  for (final item in AppLanguage.values)
                    PopupMenuItem(
                      value: item,
                      child: Row(
                        children: [
                          SizedBox(
                            width: 26,
                            child: Text(
                              item.shortName,
                              style: const TextStyle(
                                color: Color(0xffb34f3f),
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Text(item.nativeName),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  height: 36,
                  padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xffc9cec8)),
                    borderRadius: const BorderRadius.all(Radius.circular(4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.language, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        compact ? language.shortName : language.nativeName,
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.expand_more, size: 15),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 700;
        return Padding(
          padding: EdgeInsets.only(top: compact ? 20 : 38),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.t('openingEyebrow'),
                style: const TextStyle(
                  color: Color(0xffb34f3f),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                text.t('openingTitle'),
                style: TextStyle(
                  color: const Color(0xff18221e),
                  fontFamily: 'SourceHanSansCN',
                  fontSize: compact ? 34 : 48,
                  height: 1.16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(
                  text.t('openingBody'),
                  style: const TextStyle(
                    color: Color(0xff606c66),
                    fontSize: 15,
                    height: 1.8,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BirthBand extends StatelessWidget {
  const _BirthBand({
    required this.dateText,
    required this.timeText,
    required this.timezone,
    required this.error,
    required this.onDate,
    required this.onTime,
    required this.onZone,
    required this.onSubmit,
  });

  final String dateText;
  final String timeText;
  final int timezone;
  final String? error;
  final VoidCallback onDate;
  final VoidCallback onTime;
  final ValueChanged<int> onZone;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: Color(0xffc9cec8)),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 760;
          final fields = [
            _BirthField(
              label: text.t('birthDateGregorian'),
              value: dateText,
              icon: Icons.calendar_today_outlined,
              onTap: onDate,
            ),
            _BirthField(
              label: text.t('localTime'),
              value: timeText,
              icon: Icons.schedule_outlined,
              onTap: onTime,
            ),
            _ZoneField(timezone: timezone, onChanged: onZone),
          ];
          final button = SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: onSubmit,
              icon: const Icon(Icons.blur_circular, size: 19),
              label: Text(
                text.t('generate'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xffb34f3f),
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 25),
              ),
            ),
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact)
                Column(
                  children: [
                    for (final field in fields) ...[
                      SizedBox(width: double.infinity, child: field),
                      const SizedBox(height: 11),
                    ],
                    SizedBox(width: double.infinity, child: button),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(flex: 3, child: fields[0]),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: fields[1]),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: fields[2]),
                    const SizedBox(width: 12),
                    button,
                  ],
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 9),
                  child: Text(
                    error!,
                    style: const TextStyle(
                      color: Color(0xffb34f3f),
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BirthField extends StatelessWidget {
  const _BirthField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xff66716b),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          child: InputDecorator(
            decoration: InputDecoration(
              prefixIcon: Icon(icon, size: 18),
              suffixIcon: const Icon(Icons.expand_more, size: 18),
            ),
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ),
      ],
    );
  }
}

class _ZoneField extends StatelessWidget {
  const _ZoneField({required this.timezone, required this.onChanged});

  final int timezone;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text.t('timeZone'),
          style: const TextStyle(
            color: Color(0xff66716b),
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<int>(
          initialValue: timezone,
          isExpanded: true,
          decoration: const InputDecoration(),
          items: [
            DropdownMenuItem(value: 8, child: Text(text.t('zoneChina'))),
            DropdownMenuItem(value: 9, child: Text(text.t('zoneJapan'))),
            DropdownMenuItem(value: 7, child: Text(text.t('zoneBangkok'))),
            DropdownMenuItem(value: 0, child: Text(text.t('zoneUtc'))),
          ],
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ],
    );
  }
}

class _UnformedField extends StatelessWidget {
  const _UnformedField({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Container(
      height: 440,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(painter: _UnformedPainter(animation)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text.t('unformed'),
                  style: const TextStyle(
                    color: Color(0xffeef0e7),
                    fontFamily: 'SourceHanSansCN',
                    fontSize: 30,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  text.t('unformedSub'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xff91a29a),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnformedPainter extends CustomPainter {
  _UnformedPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xff13231f),
    );
    final center = Offset(size.width / 2, size.height / 2);
    final base = math.min(size.width, size.height) * 0.12;
    final motion = animation.value * math.pi * 2;

    for (var index = 0; index < 4; index++) {
      final drift = math.sin(motion + index * 1.3) * 26;
      final path = Path()
        ..moveTo(-40, size.height * (0.18 + index * 0.19) + drift)
        ..cubicTo(
          size.width * 0.24,
          size.height * (0.72 - index * 0.08) - drift,
          size.width * 0.68,
          size.height * (0.12 + index * 0.15) + drift,
          size.width + 40,
          size.height * (0.74 - index * 0.13) - drift,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = [
            const Color(0xff66917e),
            const Color(0xff557e92),
            const Color(0xffa86d51),
            const Color(0xff81967d),
          ][index].withValues(alpha: 0.07)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8 + index * 0.18,
      );
    }

    for (var ring = 0; ring < 5; ring++) {
      final radius = base * (1.05 + ring * 0.5);
      final rect = Rect.fromCircle(center: center, radius: radius);
      final direction = ring.isEven ? 1 : -1;
      final offset = motion * 0.16 * direction + ring * 0.7;
      for (var segment = 0; segment < 6; segment++) {
        canvas.drawArc(
          rect,
          offset + segment * math.pi / 3,
          0.18 + ring * 0.015,
          false,
          Paint()
            ..color = const Color(
              0xffb8c7be,
            ).withValues(alpha: 0.08 + ring * 0.012)
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = ring == 2 ? 1.4 : 0.8,
        );
      }
    }
    for (var index = 0; index < 7; index++) {
      final phase = animation.value * math.pi * 2 + index * 0.8;
      final radius = base + index * 24 + math.sin(phase) * 8;
      canvas.drawCircle(
        center + Offset(math.cos(phase) * 7, math.sin(phase) * 5),
        radius,
        Paint()
          ..color = const Color(
            0xff9bb5aa,
          ).withValues(alpha: 0.20 - index * 0.018)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
    final dots = Paint()
      ..color = const Color(0xffd2a860).withValues(alpha: 0.5);
    for (var index = 0; index < 18; index++) {
      final angle = index * math.pi * 2 / 18 + animation.value * 0.35;
      final radius = base * 2.5 + (index % 3) * 25;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        index % 4 == 0 ? 2.2 : 1.1,
        dots,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _UnformedPainter oldDelegate) => false;
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({
    required this.profile,
    required this.influence,
    required this.birthDate,
    required this.birthTime,
    required this.zoneText,
    required this.selectedElement,
    required this.showCurrentYear,
    required this.animation,
    required this.onElementSelected,
    required this.onModeChanged,
  });

  final BaziProfile profile;
  final YearInfluence influence;
  final DateTime birthDate;
  final TimeOfDay birthTime;
  final String zoneText;
  final String selectedElement;
  final bool showCurrentYear;
  final Animation<double> animation;
  final ValueChanged<String> onElementSelected;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _ProfileHeading(
        profile: profile,
        birthDate: birthDate,
        birthTime: birthTime,
        zoneText: zoneText,
        showCurrentYear: showCurrentYear,
        onModeChanged: onModeChanged,
      ),
      const SizedBox(height: 16),
      LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 880;
          final field = ClipRRect(
            borderRadius: const BorderRadius.all(Radius.circular(4)),
            child: ElementField(
              profile: profile,
              influence: influence,
              strings: AppText.of(context),
              showCurrentYear: showCurrentYear,
              selectedElement: selectedElement,
              animation: animation,
              onElementSelected: onElementSelected,
            ),
          );
          final reading = _ReadingRail(
            profile: profile,
            influence: influence,
            selectedElement: selectedElement,
            showCurrentYear: showCurrentYear,
            onElementSelected: onElementSelected,
          );
          if (compact) {
            return Column(
              children: [
                SizedBox(height: 470, child: field),
                const SizedBox(height: 24),
                reading,
              ],
            );
          }
          return SizedBox(
            height: 520,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 7, child: field),
                const SizedBox(width: 34),
                Expanded(flex: 4, child: reading),
              ],
            ),
          );
        },
      ),
      const SizedBox(height: 42),
      _PillarMatrix(profile: profile),
      const SizedBox(height: 40),
      _ThreeRealms(profile: profile),
      const SizedBox(height: 40),
      _TimeEncounter(influence: influence),
    ],
  );
}

class _ProfileHeading extends StatelessWidget {
  const _ProfileHeading({
    required this.profile,
    required this.birthDate,
    required this.birthTime,
    required this.zoneText,
    required this.showCurrentYear,
    required this.onModeChanged,
  });

  final BaziProfile profile;
  final DateTime birthDate;
  final TimeOfDay birthTime;
  final String zoneText;
  final bool showCurrentYear;
  final ValueChanged<bool> onModeChanged;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final material = MaterialLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text.t('dayMaster', {
                'yinYang': text.yinYang(profile.dayMasterYinYang),
                'element': text.elementName(profile.dayMasterElement),
                'stem': profile.dayMaster.getName(),
              }),
              style: const TextStyle(
                fontFamily: 'SourceHanSansCN',
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${material.formatMediumDate(birthDate)}  '
              '${material.formatTimeOfDay(birthTime)}  ·  $zoneText  ·  '
              '${profile.pillars.map((pillar) => pillar.getName()).join(' ')}',
              style: const TextStyle(color: Color(0xff68736d), fontSize: 12),
            ),
          ],
        );
        final modes = SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.fingerprint, size: 17),
              label: Text(text.t('natal')),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.timelapse, size: 17),
              label: Text(text.t('currentYear', {'year': DateTime.now().year})),
            ),
          ],
          selected: {showCurrentYear},
          onSelectionChanged: (selection) => onModeChanged(selection.first),
          style: const ButtonStyle(
            visualDensity: VisualDensity.compact,
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
              ),
            ),
          ),
        );
        if (constraints.maxWidth < 680) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [title, const SizedBox(height: 14), modes],
          );
        }
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: title),
            const SizedBox(width: 18),
            modes,
          ],
        );
      },
    );
  }
}

class _ReadingRail extends StatelessWidget {
  const _ReadingRail({
    required this.profile,
    required this.influence,
    required this.selectedElement,
    required this.showCurrentYear,
    required this.onElementSelected,
  });

  final BaziProfile profile;
  final YearInfluence influence;
  final String selectedElement;
  final bool showCurrentYear;
  final ValueChanged<String> onElementSelected;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final selected = profile.element(selectedElement);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(index: '01', text: text.t('structure')),
        const SizedBox(height: 14),
        Text(
          text.t(
            showCurrentYear ? 'structureYearTitle' : 'structureNatalTitle',
          ),
          style: const TextStyle(
            fontFamily: 'SourceHanSansCN',
            fontSize: 25,
            height: 1.3,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          showCurrentYear
              ? text.t('yearOverlay', {'pillar': influence.pillar.getName()})
              : text.structuralReading(
                  stem: profile.dayMaster.getName(),
                  dayElement: profile.dayMasterElement,
                  dominantElement: profile.dominant.name,
                  sameElement:
                      profile.dominant.name == profile.dayMasterElement,
                ),
          style: const TextStyle(color: Color(0xff59655f), fontSize: 13),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final element in profile.elements)
              _ElementSelector(
                presence: element,
                selected: element.name == selectedElement,
                onTap: () => onElementSelected(element.name),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.only(top: 16),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0xffcdd2cc))),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 4,
                height: 46,
                color: elementColors[selectedElement],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${text.elementName(selectedElement, includeSymbol: true)} · ${(selected.ratio * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      text.elementAction(selectedElement),
                      style: const TextStyle(
                        color: Color(0xff647069),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: _Metric(
                value: '${(profile.yangRatio * 100).round()}%',
                label: text.t('yangVisible'),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _Metric(
                value: text.rhythm(profile.yangRatio),
                label: text.t('rhythm'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ElementSelector extends StatelessWidget {
  const _ElementSelector({
    required this.presence,
    required this.selected,
    required this.onTap,
  });

  final ElementPresence presence;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Tooltip(
      message: text.t('viewElement', {
        'element': text.elementName(presence.name),
      }),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(3)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? const Color(0xff18231f) : Colors.transparent,
            border: Border.all(
              color: selected
                  ? const Color(0xff18231f)
                  : const Color(0xffc4cac4),
            ),
            borderRadius: const BorderRadius.all(Radius.circular(3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: elementColors[presence.name],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                text.elementName(presence.name, includeSymbol: true),
                style: TextStyle(
                  color: selected ? Colors.white : const Color(0xff26302c),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      Text(
        label,
        style: const TextStyle(color: Color(0xff748079), fontSize: 10),
      ),
    ],
  );
}

class _PillarMatrix extends StatelessWidget {
  const _PillarMatrix({required this.profile});

  final BaziProfile profile;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final labels = [
      text.t('pillarYear'),
      text.t('pillarMonth'),
      text.t('pillarDay'),
      text.t('pillarHour'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(index: '02', text: text.t('pillars')),
        const SizedBox(height: 14),
        Text(
          text.t('pillarsIntro'),
          style: const TextStyle(
            fontFamily: 'SourceHanSansCN',
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: math.max(760, constraints.maxWidth),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xfff7f8f4),
                  border: Border.symmetric(
                    horizontal: BorderSide(color: Color(0xffcbd0ca)),
                  ),
                ),
                child: Row(
                  children: List.generate(profile.pillars.length, (index) {
                    final pillar = profile.pillars[index];
                    return Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 22,
                          horizontal: 16,
                        ),
                        decoration: BoxDecoration(
                          border: index == 0
                              ? null
                              : const Border(
                                  left: BorderSide(color: Color(0xffd9ddd7)),
                                ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              labels[index],
                              style: const TextStyle(
                                color: Color(0xff6a756f),
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 11),
                            Text(
                              pillar.getName(),
                              style: const TextStyle(
                                fontFamily: 'SourceHanSansCN',
                                fontSize: 31,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              '${text.yinYang(pillar.getHeavenStem().getYinYang().getName())}${text.elementName(pillar.getHeavenStem().getElement().getName())}  /  '
                              '${text.yinYang(pillar.getEarthBranch().getYinYang().getName())}${text.elementName(pillar.getEarthBranch().getElement().getName())}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              pillar
                                  .getEarthBranch()
                                  .getHideHeavenStems()
                                  .map(
                                    (hidden) =>
                                        '${hidden.getName()}${text.hiddenType(hidden.getType().getName())}',
                                  )
                                  .join(' · '),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xff748079),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ThreeRealms extends StatelessWidget {
  const _ThreeRealms({required this.profile});

  final BaziProfile profile;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionLabel(index: '03', text: text.t('realms')),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final realms = [
              _Realm(
                character: text.t('heaven'),
                title: text.t('heavenTitle'),
                body: profile.pillars
                    .map((p) => p.getHeavenStem().getName())
                    .join(' · '),
                note: text.t('heavenNote'),
              ),
              _Realm(
                character: text.t('earth'),
                title: text.t('earthTitle'),
                body: profile.pillars
                    .map((p) => p.getEarthBranch().getName())
                    .join(' · '),
                note: text.t('earthNote'),
              ),
              _Realm(
                character: text.t('human'),
                title: text.t('humanTitle'),
                body: profile.pillars
                    .expand((p) => p.getEarthBranch().getHideHeavenStems())
                    .map((hidden) => hidden.getName())
                    .join(' · '),
                note: text.t('humanNote'),
              ),
            ];
            if (constraints.maxWidth < 720) {
              return Column(
                children: [
                  for (var i = 0; i < realms.length; i++) ...[
                    realms[i],
                    if (i != realms.length - 1) const Divider(height: 28),
                  ],
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < realms.length; i++) ...[
                    Expanded(child: realms[i]),
                    if (i != realms.length - 1)
                      const VerticalDivider(width: 42, thickness: 1),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _Realm extends StatelessWidget {
  const _Realm({
    required this.character,
    required this.title,
    required this.body,
    required this.note,
  });

  final String character;
  final String title;
  final String body;
  final String note;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        character,
        style: const TextStyle(
          color: Color(0xffb34f3f),
          fontFamily: 'SourceHanSansCN',
          fontSize: 44,
          height: 1,
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: const TextStyle(
                fontFamily: 'SourceHanSansCN',
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              note,
              style: const TextStyle(color: Color(0xff68736d), fontSize: 11),
            ),
          ],
        ),
      ),
    ],
  );
}

class _TimeEncounter extends StatelessWidget {
  const _TimeEncounter({required this.influence});

  final YearInfluence influence;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final relationText = influence.relations
        .map(text.yearRelation)
        .join(text.isChinese ? '；' : '; ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 26),
      decoration: const BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: Color(0xffcbd0ca)),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final mark = SizedBox(
            width: 126,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateTime.now().year}',
                  style: const TextStyle(
                    color: Color(0xff748079),
                    fontSize: 11,
                  ),
                ),
                Text(
                  influence.pillar.getName(),
                  style: const TextStyle(
                    color: Color(0xffb34f3f),
                    fontFamily: 'SourceHanSansCN',
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text.t('timeTitle'),
                style: const TextStyle(
                  fontFamily: 'SourceHanSansCN',
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                influence.relations.isEmpty
                    ? text.t('timeNoRelation')
                    : text.t('relationsNotFortune', {
                        'relations': relationText,
                      }),
                style: const TextStyle(color: Color(0xff606c66), fontSize: 13),
              ),
            ],
          );
          if (constraints.maxWidth < 620) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [mark, const SizedBox(height: 14), content],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              mark,
              const SizedBox(width: 30),
              Expanded(child: content),
            ],
          );
        },
      ),
    );
  }
}

class _EvolutionTimeline extends StatelessWidget {
  const _EvolutionTimeline({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final entries = List.generate(
      4,
      (index) => _TimelineEntry(
        index: index,
        title: text.t('timeline${index + 1}Title'),
        quote: text.t('timeline${index + 1}Quote'),
        outcome: text.t('timeline${index + 1}Outcome'),
        animation: animation,
      ),
    );
    return Container(
      width: double.infinity,
      color: const Color(0xff182722),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 820;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 18,
                runSpacing: 14,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: compact ? constraints.maxWidth : 590,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.t('timelineLabel'),
                          style: const TextStyle(
                            color: Color(0xffd2a860),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          text.t('timelineTitle'),
                          style: const TextStyle(
                            color: Color(0xfff1f2eb),
                            fontFamily: 'SourceHanSansCN',
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          text.t('timelineBody'),
                          style: const TextStyle(
                            color: Color(0xffa9b6af),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xff5d7168)),
                      borderRadius: const BorderRadius.all(Radius.circular(3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_outlined,
                          size: 14,
                          color: Color(0xffd2a860),
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            text.t('timelineBadge'),
                            style: const TextStyle(
                              color: Color(0xffd9dfda),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              if (compact)
                Column(
                  children: [
                    for (var index = 0; index < entries.length; index++) ...[
                      entries[index],
                      if (index != entries.length - 1)
                        const SizedBox(height: 22),
                    ],
                  ],
                )
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var index = 0; index < entries.length; index++) ...[
                        Expanded(child: entries[index]),
                        if (index != entries.length - 1)
                          const SizedBox(width: 20),
                      ],
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TimelineEntry extends StatelessWidget {
  const _TimelineEntry({
    required this.index,
    required this.title,
    required this.quote,
    required this.outcome,
    required this.animation,
  });

  final int index;
  final String title;
  final String quote;
  final String outcome;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final pulse =
              (math.sin(animation.value * math.pi * 2 + index * 1.4) + 1) / 2;
          return Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xff243b33),
              border: Border.all(
                color: const Color(
                  0xffd2a860,
                ).withValues(alpha: 0.45 + pulse * 0.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xffd2a860,
                  ).withValues(alpha: 0.04 + pulse * 0.09),
                  blurRadius: 5 + pulse * 9,
                ),
              ],
            ),
            child: child,
          );
        },
        child: Text(
          '${index + 1}',
          style: const TextStyle(
            color: Color(0xfff1d294),
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xffeff1e9),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              quote,
              style: const TextStyle(
                color: Color(0xffc0cbc4),
                fontSize: 11,
                height: 1.55,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              outcome,
              style: const TextStyle(
                color: Color(0xff879b91),
                fontSize: 10,
                height: 1.55,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.index, required this.text});

  final String index;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        index,
        style: const TextStyle(
          color: Color(0xffb34f3f),
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(width: 8),
      Text(
        text,
        style: const TextStyle(
          color: Color(0xff67726c),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class _MethodNote extends StatelessWidget {
  const _MethodNote();

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: Text(
        AppText.of(context).t('methodNote'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xff748079),
          fontSize: 10,
          height: 1.7,
        ),
      ),
    ),
  );
}
