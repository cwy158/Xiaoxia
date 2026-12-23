import 'package:flutter/material.dart';

import '../core/widgets.dart';

class WordCountTool extends StatefulWidget {
  const WordCountTool({super.key});

  @override
  State<WordCountTool> createState() => _WordCountToolState();
}

class _WordCountToolState extends State<WordCountTool> {
  final _controller = TextEditingController(text: '小匣把常用的小工具收在一起。\nHello, Xiaoxia!');

  static final _han = RegExp(r'[\u4e00-\u9fff]');
  static final _word = RegExp(r"[A-Za-z0-9]+(?:['’-][A-Za-z0-9]+)*");

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = _controller.text;
    final stats = <(String, int)>[
      ('字符', t.runes.length),
      ('汉字', _han.allMatches(t).length),
      ('英文单词', _word.allMatches(t).length),
      ('行数', t.isEmpty ? 0 : t.split('\n').length),
    ];
    return toolList([
      TextField(
        controller: _controller,
        minLines: 6,
        maxLines: 6,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入或粘贴文本'),
      ),
      gap16,
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: [
          for (final s in stats) StatTile(label: s.$1, value: '${s.$2}'),
        ],
      ),
    ]);
  }
}
