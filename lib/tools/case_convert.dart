import 'package:flutter/material.dart';

import '../core/widgets.dart';

/// 把文本拆成单词：按空白、下划线、短横线拆，也按驼峰边界拆。
List<String> splitWords(String text) {
  return text
      .trim()
      .split(RegExp(r'[\s_\-]+|(?<=[a-z0-9])(?=[A-Z])'))
      .where((w) => w.isNotEmpty)
      .toList();
}

String _cap(String w) => w[0].toUpperCase() + w.substring(1).toLowerCase();

class CaseConvertTool extends StatefulWidget {
  const CaseConvertTool({super.key});

  @override
  State<CaseConvertTool> createState() => _CaseConvertToolState();
}

class _CaseConvertToolState extends State<CaseConvertTool> {
  final _controller = TextEditingController(text: 'hello world foo_bar');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    final words = splitWords(text);
    final rows = <(String, String)>[
      ('全大写', text.toUpperCase()),
      ('全小写', text.toLowerCase()),
      ('首字母大写', words.map(_cap).join(' ')),
      (
        '驼峰 camelCase',
        [for (var i = 0; i < words.length; i++) i == 0 ? words[i].toLowerCase() : _cap(words[i])].join(),
      ),
      ('下划线 snake_case', words.map((w) => w.toLowerCase()).join('_')),
      ('短横线 kebab-case', words.map((w) => w.toLowerCase()).join('-')),
    ];
    return toolList([
      TextField(
        controller: _controller,
        minLines: 3,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入英文文本'),
      ),
      gap8,
      const Text('点按结果即可复制', style: TextStyle(fontSize: 13, color: kMuted)),
      gap8,
      for (final r in rows) ResultRow(label: r.$1, value: r.$2.isEmpty ? '—' : r.$2),
    ]);
  }
}
