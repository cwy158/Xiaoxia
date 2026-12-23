import 'package:flutter/material.dart';

import '../core/widgets.dart';

class _Unit {
  const _Unit(this.name, [this.factor = 1]);

  final String name;

  /// 换算到基准单位（米 / 千克）的系数。温度不用这个字段。
  final double factor;
}

const _units = <String, List<_Unit>>{
  '长度': [
    _Unit('米'),
    _Unit('千米', 1000),
    _Unit('厘米', 0.01),
    _Unit('英寸', 0.0254),
    _Unit('英尺', 0.3048),
    _Unit('英里', 1609.344),
  ],
  '重量': [
    _Unit('千克'),
    _Unit('克', 0.001),
    _Unit('斤', 0.5),
    _Unit('磅', 0.45359237),
    _Unit('盎司', 0.028349523125),
  ],
  '温度': [
    _Unit('摄氏度 °C'),
    _Unit('华氏度 °F'),
    _Unit('开尔文 K'),
  ],
};

class UnitConvertTool extends StatefulWidget {
  const UnitConvertTool({super.key});

  @override
  State<UnitConvertTool> createState() => _UnitConvertToolState();
}

class _UnitConvertToolState extends State<UnitConvertTool> {
  final _controller = TextEditingController(text: '100');
  String _category = '长度';
  int _from = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _convert(double v, int to) {
    final list = _units[_category]!;
    if (_category == '温度') {
      final c = switch (_from) {
        0 => v,
        1 => (v - 32) * 5 / 9,
        _ => v - 273.15,
      };
      return switch (to) {
        0 => c,
        1 => c * 9 / 5 + 32,
        _ => c + 273.15,
      };
    }
    return v * list[_from].factor / list[to].factor;
  }

  String _format(double x) {
    final r = double.parse(x.toStringAsPrecision(8));
    if (r == r.roundToDouble() && r.abs() < 1e15) return r.toInt().toString();
    return r.toString();
  }

  @override
  Widget build(BuildContext context) {
    final list = _units[_category]!;
    final value = double.tryParse(_controller.text.trim());
    return toolList([
      ChipRow<String>(
        options: {for (final k in _units.keys) k: k},
        selected: _category,
        onSelected: (c) => setState(() {
          _category = c;
          _from = 0;
        }),
      ),
      gap16,
      TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入数值', suffix: list[_from].name),
      ),
      gap8,
      const Text('点选下方任意一行，把它设为输入单位', style: TextStyle(fontSize: 13, color: kMuted)),
      gap8,
      for (var i = 0; i < list.length; i++)
        ResultRow(
          label: list[i].name,
          value: value == null ? '—' : _format(_convert(value, i)),
          highlight: i == _from,
          onTap: () => setState(() => _from = i),
        ),
    ]);
  }
}
