import 'package:flutter/material.dart';
import 'package:tyme/tyme.dart';

void main() => runApp(const BaziApp());

class BaziApp extends StatelessWidget {
  const BaziApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '时序 · 四柱',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xfff7f6f2),
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff176b68)),
          fontFamily: 'sans',
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xffd8d9d4))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xffd8d9d4))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(6), borderSide: const BorderSide(color: Color(0xff176b68), width: 1.5)),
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

class _BaziPageState extends State<BaziPage> {
  DateTime? birthDate;
  TimeOfDay birthTime = const TimeOfDay(hour: 12, minute: 0);
  int timezone = 8;
  EightChar? chart;
  String? error;

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: birthDate ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime(2099, 12, 31),
      helpText: '选择出生日期', cancelText: '取消', confirmText: '确定',
    );
    if (picked != null) setState(() => birthDate = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: birthTime, helpText: '选择出生时间', cancelText: '取消', confirmText: '确定');
    if (picked != null) setState(() => birthTime = picked);
  }

  void calculate() {
    final date = birthDate;
    if (date == null) {
      setState(() => error = '请先选择出生日期。');
      return;
    }
    try {
      // tyme follows the civil clock supplied here; the selected zone documents that local time.
      final solar = SolarTime.fromYmdHms(date.year, date.month, date.day, birthTime.hour, birthTime.minute, 0);
      setState(() { chart = solar.getLunarHour().getEightChar(); error = null; });
    } catch (_) {
      setState(() => error = '无法解析这组出生信息，请检查日期和时间。');
    }
  }

  String dateText() => birthDate == null ? '请选择出生日期' : '${birthDate!.year}年${birthDate!.month}月${birthDate!.day}日';
  String timeText() => '${birthTime.hour.toString().padLeft(2, '0')}:${birthTime.minute.toString().padLeft(2, '0')}';
  String zoneText() => timezone >= 0 ? 'UTC+$timezone' : 'UTC$timezone';

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 54),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const _TopBar(),
                  const SizedBox(height: 40),
                  const _Intro(),
                  const SizedBox(height: 28),
                  LayoutBuilder(builder: (context, constraints) {
                    final form = _FormPanel(dateText: dateText(), timeText: timeText(), timezone: timezone, onDate: pickDate, onTime: pickTime, onZone: (v) => setState(() => timezone = v), onSubmit: calculate, error: error);
                    final result = _ResultPanel(chart: chart, birthDate: birthDate, birthTime: birthTime, zoneText: zoneText());
                    if (constraints.maxWidth < 760) return Column(children: [form, const SizedBox(height: 20), result]);
                    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 350, child: form), const SizedBox(width: 22), Expanded(child: result)]);
                  }),
                  const SizedBox(height: 34),
                  const Center(child: Text('历法算法参考 6tail/tyme4dart · 结果仅作传统文化研究参考', style: TextStyle(color: Color(0xff68717b), fontSize: 12))),
                ]),
              ),
            ),
          ),
        ),
      );
}

class _TopBar extends StatelessWidget {
  const _TopBar();
  @override
  Widget build(BuildContext context) => Wrap(alignment: WrapAlignment.spaceBetween, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.center, children: [
        Row(children: [Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(color: const Color(0xff176b68), borderRadius: BorderRadius.circular(12)), child: const Text('命', style: TextStyle(color: Colors.white, fontFamily: 'serif', fontSize: 20))), const SizedBox(width: 11), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('时序 · 四柱', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: .3)), Text('传统历法排盘工具', style: TextStyle(color: Color(0xff68717b), fontSize: 12))])]),
        const Row(children: [Icon(Icons.circle, size: 7, color: Color(0xffb9883c)), SizedBox(width: 7), Text('依据 tyme4dart 的历法口径', style: TextStyle(color: Color(0xff68717b), fontSize: 13))]),
      ]);
}

class _Intro extends StatelessWidget {
  const _Intro();
  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('BAZI CALCULATOR', style: TextStyle(color: Color(0xff176b68), fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 2)), SizedBox(height: 8), Text('输入时间，查看你的四柱。', style: TextStyle(fontFamily: 'serif', fontSize: 46, height: 1.1, fontWeight: FontWeight.w600)), SizedBox(height: 12), SizedBox(width: 600, child: Text('以出生地当地时间为准，排出年柱、月柱、日柱与时柱。月柱按节气切换，立春为岁首。', style: TextStyle(color: Color(0xff68717b), fontSize: 16))) ]);
}

class _FormPanel extends StatelessWidget {
  final String dateText, timeText;
  final int timezone;
  final VoidCallback onDate, onTime, onSubmit;
  final ValueChanged<int> onZone;
  final String? error;
  const _FormPanel({required this.dateText, required this.timeText, required this.timezone, required this.onDate, required this.onTime, required this.onZone, required this.onSubmit, required this.error});
  @override
  Widget build(BuildContext context) => _Panel(child: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text('出生信息', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)), Text('公历', style: TextStyle(color: Color(0xff68717b), fontSize: 12))]), const SizedBox(height: 21), const Text('出生日期', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(height: 7), _Picker(text: dateText, icon: Icons.calendar_today_outlined, onTap: onDate), const SizedBox(height: 7), const Text('日期范围：1900–2099 年', style: TextStyle(color: Color(0xff68717b), fontSize: 12)), const SizedBox(height: 17), const Text('出生时间', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(height: 7), _Picker(text: timeText, icon: Icons.schedule_outlined, onTap: onTime), const SizedBox(height: 7), const Text('子时从 23:00 起算', style: TextStyle(color: Color(0xff68717b), fontSize: 12)), const SizedBox(height: 17), const Text('时区', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)), const SizedBox(height: 7), DropdownButtonFormField<int>(initialValue: timezone, decoration: const InputDecoration(), items: const [DropdownMenuItem(value: 8, child: Text('中国标准时间（UTC+8）')), DropdownMenuItem(value: 9, child: Text('日本标准时间（UTC+9）')), DropdownMenuItem(value: 7, child: Text('曼谷时间（UTC+7）')), DropdownMenuItem(value: 0, child: Text('协调世界时（UTC+0）'))], onChanged: (value) { if (value != null) onZone(value); }), const SizedBox(height: 21), SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: onSubmit, child: const Text('排出八字  →', style: TextStyle(fontWeight: FontWeight.w700)))), if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: const TextStyle(color: Color(0xffc75d4e), fontSize: 12))), const SizedBox(height: 16), const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.check, size: 16, color: Color(0xff176b68)), SizedBox(width: 7), Expanded(child: Text('所有计算均在本地完成，不会上传你的出生信息。', style: TextStyle(color: Color(0xff68717b), fontSize: 12)))])])));
}

class _Picker extends StatelessWidget {
  final String text; final IconData icon; final VoidCallback onTap;
  const _Picker({required this.text, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(6), child: InputDecorator(decoration: InputDecoration(prefixIcon: Icon(icon, size: 19, color: const Color(0xff68717b)), suffixIcon: const Icon(Icons.expand_more, size: 20)), child: Text(text, style: const TextStyle(fontSize: 15))));
}

class _Panel extends StatelessWidget {
  final Widget child;
  const _Panel({required this.child});
  @override
  Widget build(BuildContext context) => Container(decoration: BoxDecoration(color: const Color(0xfffffefa), border: Border.all(color: const Color(0xffe4e3de)), borderRadius: BorderRadius.circular(8), boxShadow: const [BoxShadow(color: Color(0x19283537), blurRadius: 35, offset: Offset(0, 14))]), child: child);
}

class _ResultPanel extends StatelessWidget {
  final EightChar? chart; final DateTime? birthDate; final TimeOfDay birthTime; final String zoneText;
  const _ResultPanel({required this.chart, required this.birthDate, required this.birthTime, required this.zoneText});
  @override
  Widget build(BuildContext context) {
    if (chart == null) return const _Panel(child: Padding(padding: EdgeInsets.all(26), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('准备好了吗？', style: TextStyle(fontFamily: 'serif', fontSize: 21, fontWeight: FontWeight.w600)), SizedBox(height: 6), Text('填写左侧出生信息后，这里会显示你的四柱排盘。', style: TextStyle(color: Color(0xff68717b), fontSize: 14))])));
    final pillars = [chart!.getYear(), chart!.getMonth(), chart!.getDay(), chart!.getHour()];
    final labels = ['年柱', '月柱', '日柱', '时柱'];
    final colors = [const Color(0xffb9883c), const Color(0xffc75d4e), const Color(0xff176b68), const Color(0xff718c9d)];
    final date = '${birthDate!.year}年${birthDate!.month}月${birthDate!.day}日 ${birthTime.hour.toString().padLeft(2, '0')}:${birthTime.minute.toString().padLeft(2, '0')}';
    return _Panel(child: Column(children: [Padding(padding: const EdgeInsets.fromLTRB(26, 24, 26, 19), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Flexible(child: Text(pillars.map((p) => p.getName()).join('　'), style: const TextStyle(fontFamily: 'serif', fontSize: 25, fontWeight: FontWeight.w600)),), const Text('tyme4dart\n已完成排盘', textAlign: TextAlign.right, style: TextStyle(color: Color(0xff68717b), fontSize: 12))]), const SizedBox(height: 8), Wrap(spacing: 4, children: [Chip(label: Text(date, style: const TextStyle(fontSize: 11)), backgroundColor: const Color(0xffe3f0ed), side: BorderSide.none, padding: EdgeInsets.zero), Chip(label: Text(zoneText, style: const TextStyle(fontSize: 11)), backgroundColor: const Color(0xffe3f0ed), side: BorderSide.none, padding: EdgeInsets.zero)])])), const Divider(height: 1), Padding(padding: const EdgeInsets.fromLTRB(26, 22, 26, 25), child: Row(children: List.generate(4, (i) => Expanded(child: Padding(padding: EdgeInsets.only(left: i == 0 ? 0 : 5, right: i == 3 ? 0 : 5), child: _PillarCard(pillar: pillars[i], label: labels[i], color: colors[i])))))), const Divider(height: 1), Padding(padding: const EdgeInsets.fromLTRB(26, 18, 26, 23), child: Wrap(spacing: 32, runSpacing: 16, children: [_Detail(label: '生肖', value: pillars[0].getEarthBranch().getZodiac().getName()), _Detail(label: '日主五行', value: pillars[2].getHeavenStem().getElement().getName()), _Detail(label: '日柱纳音', value: pillars[2].getSound().getName()), _Detail(label: '年柱纳音', value: pillars[0].getSound().getName()), _Detail(label: '月柱纳音', value: pillars[1].getSound().getName()), _Detail(label: '时柱纳音', value: pillars[3].getSound().getName())])), const Divider(height: 1), Padding(padding: const EdgeInsets.fromLTRB(26, 18, 26, 22), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('地支藏干', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)), const SizedBox(height: 13), Row(children: List.generate(4, (i) => Expanded(child: _HiddenStems(pillar: pillars[i]))))]))]));
  }
}

class _PillarCard extends StatelessWidget {
  final SixtyCycle pillar; final String label; final Color color;
  const _PillarCard({required this.pillar, required this.label, required this.color});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 3), decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xffe4e3de)), borderRadius: BorderRadius.circular(7)), child: Column(children: [Container(width: 32, height: 3, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))), const SizedBox(height: 11), Text(label, style: const TextStyle(color: Color(0xff68717b), fontSize: 12)), const SizedBox(height: 8), Text(pillar.getName(), style: const TextStyle(fontFamily: 'serif', fontSize: 31, height: 1.1)), const SizedBox(height: 5), Text('${pillar.getHeavenStem().getElement().getName()} · ${pillar.getEarthBranch().getElement().getName()}', style: const TextStyle(color: Color(0xff68717b), fontSize: 11))]));
}

class _HiddenStems extends StatelessWidget {
  final SixtyCycle pillar;
  const _HiddenStems({required this.pillar});
  @override
  Widget build(BuildContext context) => Column(children: [Text(pillar.getEarthBranch().getName(), style: const TextStyle(fontFamily: 'serif', fontSize: 18, fontWeight: FontWeight.w600)), const SizedBox(height: 4), ...pillar.getEarthBranch().getHideHeavenStems().map((s) => Text('${s.getName()} ${s.getType().getName()}', style: const TextStyle(color: Color(0xff68717b), fontSize: 11)))]);
}

class _Detail extends StatelessWidget {
  final String label, value;
  const _Detail({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => SizedBox(width: 105, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(color: Color(0xff68717b), fontSize: 12)), const SizedBox(height: 3), Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))]));
}
