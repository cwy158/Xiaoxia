import 'package:flutter/material.dart';

import '../core/widgets.dart';

const _bases = <int, String>{2: '二进制', 8: '八进制', 10: '十进制', 16: '十六进制'};

class BaseConvertTool extends StatefulWidget {
  const BaseConvertTool({super.key});

  @override
  State<BaseConvertTool> createState() => _BaseConvertToolState();
}

class _BaseConvertToolState extends State<BaseConvertTool> {
  final _controller = TextEditingController(text: '255');
  int _base = 10;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final input = _controller.text.replaceAll(RegExp(r'\s+'), '');
    // BigInt 没有 2^53 的上限。
    final number = input.isEmpty ? null : BigInt.tryParse(input, radix: _base);
    final invalid = input.isNotEmpty && number == null;
    return toolList([
      ChipRow<int>(
        options: _bases,
        selected: _base,
        onSelected: (b) => setState(() => _base = b),
      ),
      gap16,
      TextField(
        controller: _controller,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        autocorrect: false,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入数值'),
      ),
      if (invalid)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('输入里有当前进制不支持的字符', style: TextStyle(fontSize: 14, color: kError)),
        ),
      gap16,
      for (final e in _bases.entries)
        ResultRow(
          label: '${e.value} (${e.key})',
          value: number == null ? '—' : number.toRadixString(e.key).toUpperCase(),
        ),
    ]);
  }
}
