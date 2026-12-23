import 'package:flutter/material.dart';

import '../core/widgets.dart';

const _weekdays = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];

String _two(int n) => n.toString().padLeft(2, '0');

String _fmt(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)} ${_weekdays[d.weekday - 1]}';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

int _daysBetween(DateTime a, DateTime b) {
  return DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

class DateCalcTool extends StatefulWidget {
  const DateCalcTool({super.key});

  @override
  State<DateCalcTool> createState() => _DateCalcToolState();
}

class _DateCalcToolState extends State<DateCalcTool> {
  int _mode = 0;
  DateTime _a = _today();
  DateTime _b = DateTime(_today().year, _today().month, _today().day + 30);
  final _days = TextEditingController(text: '100');

  @override
  void dispose() {
    _days.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
  }

  @override
  Widget build(BuildContext context) {
    return toolList([
      ChipRow<int>(
        options: const {0: '间隔天数', 1: '日期加减'},
        selected: _mode,
        onSelected: (m) => setState(() => _mode = m),
      ),
      gap16,
      OutlinedButton(
        onPressed: () async {
          final p = await _pick(_a);
          if (p != null) setState(() => _a = p);
        },
        child: Text('${_mode == 0 ? '开始' : '起始'}日期　${_fmt(_a)}'),
      ),
      gap8,
      if (_mode == 0) ..._rangeMode() else ..._addMode(),
    ]);
  }

  List<Widget> _rangeMode() {
    final n = _daysBetween(_a, _b);
    final abs = n.abs();
    return [
      OutlinedButton(
        onPressed: () async {
          final p = await _pick(_b);
          if (p != null) setState(() => _b = p);
        },
        child: Text('结束日期　${_fmt(_b)}'),
      ),
      gap16,
      ResultRow(label: '相隔', value: '$abs 天'),
      ResultRow(label: '含首尾两天', value: '${abs + 1} 天'),
      ResultRow(label: '约合', value: '${abs ~/ 7} 周 ${abs % 7} 天'),
    ];
  }

  List<Widget> _addMode() {
    final n = int.tryParse(_days.text.trim());
    final result = n == null ? null : DateTime(_a.year, _a.month, _a.day + n);
    return [
      TextField(
        controller: _days,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('天数，负数表示往前推', suffix: '天'),
      ),
      gap16,
      ResultRow(label: '结果日期', value: result == null ? '—' : _fmt(result)),
    ];
  }
}
