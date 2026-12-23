import 'package:flutter/material.dart';

import '../core/widgets.dart';

const _digits = ['零', '壹', '贰', '叁', '肆', '伍', '陆', '柒', '捌', '玖'];
const _units = ['拾', '佰', '仟'];
const _bigUnits = ['', '万', '亿', '万亿'];

/// 把 0..9999 转成大写，不带“万、亿”。
String _group(int n) {
  final s = n.toString().padLeft(4, '0');
  var out = '';
  var zero = false;
  for (var i = 0; i < 4; i++) {
    final c = int.parse(s[i]);
    if (c == 0) {
      zero = true;
    } else {
      if (zero && out.isNotEmpty) out += '零';
      zero = false;
      out += _digits[c];
      final unitIndex = 3 - i; // 0 个位，1 拾，2 佰，3 仟
      if (unitIndex > 0) out += _units[unitIndex - 1];
    }
  }
  return out;
}

/// 返回空字符串表示输入不合法。
String toRmbUpper(String input) {
  final text = input.trim();
  if (!RegExp(r'^\d{1,15}(\.\d{1,2})?$').hasMatch(text)) return '';
  final parts = text.split('.');
  final whole = int.parse(parts[0]);
  final frac = (parts.length > 1 ? parts[1] : '').padRight(2, '0');
  final jiao = int.parse(frac[0]);
  final fen = int.parse(frac[1]);

  var out = '';
  if (whole == 0) {
    if (jiao == 0 && fen == 0) return '零元整';
  } else {
    final groups = <int>[];
    var rest = whole;
    while (rest > 0) {
      groups.add(rest % 10000);
      rest ~/= 10000;
    }
    for (var g = groups.length - 1; g >= 0; g--) {
      final v = groups[g];
      if (v == 0) continue;
      if (out.isNotEmpty && v < 1000) out += '零';
      out += _group(v) + _bigUnits[g];
    }
    out += '元';
  }

  if (jiao == 0 && fen == 0) return '$out整';
  if (jiao > 0) out += '${_digits[jiao]}角';
  if (fen > 0) {
    if (jiao == 0 && whole > 0) out += '零';
    out += '${_digits[fen]}分';
  }
  return out;
}

class RmbUpperTool extends StatefulWidget {
  const RmbUpperTool({super.key});

  @override
  State<RmbUpperTool> createState() => _RmbUpperToolState();
}

class _RmbUpperToolState extends State<RmbUpperTool> {
  final _controller = TextEditingController(text: '10086.50');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text.trim();
    final result = toRmbUpper(text);
    return toolList([
      TextField(
        controller: _controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入金额，最多两位小数', suffix: '元'),
      ),
      if (text.isNotEmpty && result.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('请输入不超过 15 位整数、最多两位小数的金额', style: TextStyle(fontSize: 14, color: kError)),
        ),
      gap16,
      ResultRow(label: '大写', value: result.isEmpty ? '—' : result),
      const Text('点按结果即可复制', style: TextStyle(fontSize: 13, color: kMuted)),
    ]);
  }
}
