import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:tyme/tyme.dart';

import 'bazi_profile.dart';
import 'element_field.dart';

void main() => runApp(const BaziApp());

class BaziApp extends StatelessWidget {
  const BaziApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: '观我 · 人的时空命象',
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
    home: const BaziPage(),
  );
}

class BaziPage extends StatefulWidget {
  const BaziPage({super.key});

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
  String? error;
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
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime(2099, 12, 31),
      helpText: '选择出生日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null) setState(() => birthDate = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: birthTime,
      helpText: '选择出生时间',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null) setState(() => birthTime = picked);
  }

  void calculate() {
    final date = birthDate;
    if (date == null) {
      setState(() => error = '需要一个出生日期，才能确定时空截面。');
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
        error = null;
      });
    } catch (_) {
      setState(() => error = '这组出生信息无法形成命象，请检查日期和时间。');
    }
  }

  String get dateText => birthDate == null
      ? '选择日期'
      : '${birthDate!.year}.${birthDate!.month.toString().padLeft(2, '0')}.${birthDate!.day.toString().padLeft(2, '0')}';

  String get timeText =>
      '${birthTime.hour.toString().padLeft(2, '0')}:${birthTime.minute.toString().padLeft(2, '0')}';

  String get zoneText => timezone >= 0 ? 'UTC+$timezone' : 'UTC$timezone';

  @override
  Widget build(BuildContext context) => Scaffold(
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
                  const _IdentityHeader(),
                  const _Opening(),
                  const SizedBox(height: 30),
                  _BirthBand(
                    dateText: dateText,
                    timeText: timeText,
                    timezone: timezone,
                    error: error,
                    onDate: pickDate,
                    onTime: pickTime,
                    onZone: (value) => setState(() => timezone = value),
                    onSubmit: calculate,
                  ),
                  const SizedBox(height: 26),
                  if (profile == null)
                    _UnformedField(animation: fieldAnimation)
                  else
                    _ProfileView(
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
                  const SizedBox(height: 30),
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

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xff13231f),
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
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
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '观我',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            Text(
              '人的时空命象',
              style: TextStyle(color: Color(0xff6a756f), fontSize: 11),
            ),
          ],
        ),
        const Spacer(),
        const Icon(Icons.lock_outline, size: 15, color: Color(0xff6a756f)),
        const SizedBox(width: 6),
        const Text(
          '本地推演',
          style: TextStyle(color: Color(0xff6a756f), fontSize: 12),
        ),
      ],
    ),
  );
}

class _Opening extends StatelessWidget {
  const _Opening();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 700;
      return Padding(
        padding: EdgeInsets.only(top: compact ? 20 : 38),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '天地之间',
              style: TextStyle(
                color: Color(0xffb34f3f),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '观一个人，如何在天地间生成。',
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
              child: const Text(
                '人并非一组固定的性格。出生是进入时序的坐标，命象呈现的是力量如何相遇、流动，并在每一个当下重新成为你。',
                style: TextStyle(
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
  Widget build(BuildContext context) => Container(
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
            label: '出生日期 · 公历',
            value: dateText,
            icon: Icons.calendar_today_outlined,
            onTap: onDate,
          ),
          _BirthField(
            label: '当地时间',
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
            label: const Text(
              '生成命象',
              style: TextStyle(fontWeight: FontWeight.w700),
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
  Widget build(BuildContext context) => Column(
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

class _ZoneField extends StatelessWidget {
  const _ZoneField({required this.timezone, required this.onChanged});

  final int timezone;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        '出生地时区',
        style: TextStyle(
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
        items: const [
          DropdownMenuItem(value: 8, child: Text('中国 · UTC+8')),
          DropdownMenuItem(value: 9, child: Text('日本 · UTC+9')),
          DropdownMenuItem(value: 7, child: Text('曼谷 · UTC+7')),
          DropdownMenuItem(value: 0, child: Text('世界时 · UTC+0')),
        ],
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    ],
  );
}

class _UnformedField extends StatelessWidget {
  const _UnformedField({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => Container(
    height: 440,
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(4)),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: _UnformedPainter(animation)),
        const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '未定之象',
                style: TextStyle(
                  color: Color(0xffeef0e7),
                  fontFamily: 'SourceHanSansCN',
                  fontSize: 30,
                ),
              ),
              SizedBox(height: 9),
              Text(
                '时间尚未落下，关系仍在流动',
                style: TextStyle(color: Color(0xff91a29a), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final title = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${profile.dayMasterYinYang}${profile.dayMasterElement} · ${profile.dayMaster.getName()}日主',
            style: const TextStyle(
              fontFamily: 'SourceHanSansCN',
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${birthDate.year}年${birthDate.month}月${birthDate.day}日  '
            '${birthTime.hour.toString().padLeft(2, '0')}:${birthTime.minute.toString().padLeft(2, '0')}  ·  $zoneText  ·  '
            '${profile.pillars.map((pillar) => pillar.getName()).join(' ')}',
            style: const TextStyle(color: Color(0xff68736d), fontSize: 12),
          ),
        ],
      );
      final modes = SegmentedButton<bool>(
        segments: [
          const ButtonSegment(
            value: false,
            icon: Icon(Icons.fingerprint, size: 17),
            label: Text('本象'),
          ),
          ButtonSegment(
            value: true,
            icon: const Icon(Icons.timelapse, size: 17),
            label: Text('${DateTime.now().year} 今岁'),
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
    final selected = profile.element(selectedElement);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(index: '01', text: '结构之中'),
        const SizedBox(height: 14),
        Text(
          showCurrentYear ? '时间进入结构，\n人也随之显现。' : '不是五种多少，\n而是五者如何相待。',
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
              ? '${influence.pillar.getName()}并不改写本命，只是让某些既有关系在今年获得更大的声量。金色波纹标出了今岁参与的位置。'
              : profile.structuralReading,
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
                      '$selectedElement · ${(selected.ratio * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.elementVerb(selectedElement),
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
            _Metric(
              value: '${(profile.yangRatio * 100).round()}%',
              label: '阳性显露',
            ),
            const SizedBox(width: 28),
            _Metric(value: profile.rhythmLabel, label: '整体节律'),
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
  Widget build(BuildContext context) => Tooltip(
    message: '查看${presence.name}在结构中的位置',
    child: InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.all(Radius.circular(3)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? const Color(0xff18231f) : Colors.transparent,
          border: Border.all(
            color: selected ? const Color(0xff18231f) : const Color(0xffc4cac4),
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
              presence.name,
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
    final labels = ['年 · 祖脉', '月 · 父母 / 家门', '日 · 自身 / 配偶', '时 · 子息 / 归宿'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel(index: '02', text: '四时有位'),
        const SizedBox(height: 14),
        const Text(
          '同一种力量，落在不同位置，意义便不相同。',
          style: TextStyle(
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
                              '${pillar.getHeavenStem().getYinYang().getName()}${pillar.getHeavenStem().getElement().getName()}  /  '
                              '${pillar.getEarthBranch().getYinYang().getName()}${pillar.getEarthBranch().getElement().getName()}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              pillar
                                  .getEarthBranch()
                                  .getHideHeavenStems()
                                  .map(
                                    (hidden) =>
                                        '${hidden.getName()}${hidden.getType().getName()}',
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _SectionLabel(index: '03', text: '天地人'),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          final realms = [
            _Realm(
              character: '天',
              title: '显露于外',
              body: profile.pillars
                  .map((p) => p.getHeavenStem().getName())
                  .join(' · '),
              note: '天干是较容易被看见、被表达的力量。',
            ),
            _Realm(
              character: '地',
              title: '落入情境',
              body: profile.pillars
                  .map((p) => p.getEarthBranch().getName())
                  .join(' · '),
              note: '地支让力量有了位置、季节与现实处境。',
            ),
            _Realm(
              character: '人',
              title: '藏而待发',
              body: profile.pillars
                  .expand((p) => p.getEarthBranch().getHideHeavenStems())
                  .map((hidden) => hidden.getName())
                  .join(' · '),
              note: '藏干是内在的复调，常在关系与事件中显现。',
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
  Widget build(BuildContext context) => Container(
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
                style: const TextStyle(color: Color(0xff748079), fontSize: 11),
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
            const Text(
              '时间不是背景，它会进入一个人的结构。',
              style: TextStyle(
                fontFamily: 'SourceHanSansCN',
                fontSize: 21,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              influence.relations.isEmpty
                  ? '今岁与四柱未见直接的合、冲、害。变化仍会发生，只是不宜仅凭一种关系为它命名。'
                  : '${influence.relations.join('；')}。这些是结构关系，不直接等同于吉凶。',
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
      child: const Text(
        '历法事实由 tyme4dart 推算。图中比例采用天干、藏干与月令加权的结构观察法，用于看见关系，不用于判定强弱喜忌。命象不是结论，也不能替代人的经历、环境与选择。所有数据仅在本地处理。',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xff748079), fontSize: 10, height: 1.7),
      ),
    ),
  );
}
