import 'package:flutter/material.dart';

import '../core/widgets.dart';

String _two(int n) => n.toString().padLeft(2, '0');

String _fmt(DateTime d) =>
    '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}:${_two(d.second)}';

int _nowSeconds() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

class TimestampTool extends StatefulWidget {
  const TimestampTool({super.key});

  @override
  State<TimestampTool> createState() => _TimestampToolState();
}

class _TimestampToolState extends State<TimestampTool> {
  final _controller = TextEditingController(text: '${_nowSeconds()}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final raw = _controller.text.trim();
    final n = int.tryParse(raw);
    // 绝对值达到 1e11 就当作毫秒，否则当作秒。
    final isMs = n != null && n.abs() >= 100000000000;
    final ms = n == null ? null : (isMs ? n : n * 1000);
    final valid = ms != null && ms.abs() <= 8640000000000000;
    final date = valid ? DateTime.fromMillisecondsSinceEpoch(ms!) : null;
    final rows = <(String, String)>[
      ('本地时间', date == null ? '—' : _fmt(date)),
      ('UTC 时间', date == null ? '—' : _fmt(date.toUtc())),
      ('ISO 8601', date == null ? '—' : date.toUtc().toIso8601String()),
      ('单位', date == null ? '—' : (isMs ? '毫秒' : '秒')),
    ];
    return toolList([
      TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入时间戳'),
      ),
      gap8,
      OutlinedButton(
        onPressed: () => setState(() => _controller.text = '${_nowSeconds()}'),
        child: const Text('取当前时间戳'),
      ),
      if (raw.isNotEmpty && date == null)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('请输入 10 位（秒）或 13 位（毫秒）的数字', style: TextStyle(fontSize: 14, color: kError)),
        ),
      gap16,
      for (final r in rows) ResultRow(label: r.$1, value: r.$2),
    ]);
  }
}
