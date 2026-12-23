import 'package:flutter/material.dart';

import '../core/widgets.dart';

/// 递归下降解析：支持 + − × ÷ 括号 负号 百分号。
class _Parser {
  _Parser(this.s);

  final String s;
  int i = 0;
  static final _digit = RegExp(r'[0-9.]');

  double parse() {
    final v = _expr();
    if (i != s.length) throw const FormatException('多余的字符');
    return v;
  }

  double _expr() {
    var v = _term();
    while (i < s.length && (s[i] == '+' || s[i] == '−')) {
      final op = s[i++];
      final r = _term();
      v = op == '+' ? v + r : v - r;
    }
    return v;
  }

  double _term() {
    var v = _factor();
    while (i < s.length && (s[i] == '×' || s[i] == '÷')) {
      final op = s[i++];
      final r = _factor();
      v = op == '×' ? v * r : v / r;
    }
    return v;
  }

  double _factor() {
    if (i < s.length && s[i] == '−') {
      i++;
      return -_factor();
    }
    var v = _atom();
    while (i < s.length && s[i] == '%') {
      i++;
      v /= 100;
    }
    return v;
  }

  double _atom() {
    if (i < s.length && s[i] == '(') {
      i++;
      final v = _expr();
      if (i >= s.length || s[i] != ')') throw const FormatException('括号不匹配');
      i++;
      return v;
    }
    final start = i;
    while (i < s.length && _digit.hasMatch(s[i])) {
      i++;
    }
    if (start == i) throw const FormatException('缺少数字');
    return double.parse(s.substring(start, i));
  }
}

String _format(double x) {
  if (x.isNaN || x.isInfinite) return '错误';
  final r = double.parse(x.toStringAsPrecision(12));
  if (r == r.roundToDouble() && r.abs() < 1e15) return r.toInt().toString();
  return r.toString();
}

/// 返回 null 表示表达式还不完整；返回“错误”表示除以零等。
String? _evaluate(String expr) {
  if (expr.isEmpty) return null;
  var e = expr;
  final open = '('.allMatches(e).length - ')'.allMatches(e).length;
  if (open > 0) e += ')' * open;
  try {
    return _format(_Parser(e).parse());
  } on FormatException {
    return null;
  }
}

class CalculatorTool extends StatefulWidget {
  const CalculatorTool({super.key});

  @override
  State<CalculatorTool> createState() => _CalculatorToolState();
}

class _CalculatorToolState extends State<CalculatorTool> {
  String _expr = '';

  static const _keys = [
    'C', '⌫', '(', ')',
    '7', '8', '9', '÷',
    '4', '5', '6', '×',
    '1', '2', '3', '−',
    '0', '.', '%', '+',
  ];

  void _tap(String k) {
    setState(() {
      switch (k) {
        case 'C':
          _expr = '';
        case '⌫':
          if (_expr.isNotEmpty) _expr = _expr.substring(0, _expr.length - 1);
        default:
          _expr += k;
      }
    });
  }

  void _equals() {
    final r = _evaluate(_expr);
    if (r == null || r == '错误' || r.contains('e')) return;
    setState(() => _expr = r.replaceAll('-', '−'));
  }

  @override
  Widget build(BuildContext context) {
    final result = _evaluate(_expr);
    final showResult = result != null && result != _expr;
    return toolList([
      Container(
        height: 120,
        padding: const EdgeInsets.all(16),
        alignment: Alignment.bottomRight,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _expr.isEmpty ? '0' : _expr,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w600),
            ),
            if (showResult)
              Text(
                '= $result',
                style: const TextStyle(fontSize: 18, color: kMuted),
              ),
          ],
        ),
      ),
      gap16,
      GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.4,
        children: [for (final k in _keys) _Key(label: k, onTap: () => _tap(k))],
      ),
      gap16,
      FilledButton(onPressed: _equals, child: const Text('=')),
    ]);
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOp = '÷×−+%()C⌫'.contains(label);
    return Semantics(
      button: true,
      label: label == '⌫' ? '退格' : (label == 'C' ? '清空' : label),
      excludeSemantics: true,
      child: Material(
        color: isOp ? kAccentBg : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isOp ? kAccentBg : kLine),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: isOp ? kAccent : kInk,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
