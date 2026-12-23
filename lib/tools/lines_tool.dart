import 'package:flutter/material.dart';

import '../core/widgets.dart';

class LinesTool extends StatefulWidget {
  const LinesTool({super.key});

  @override
  State<LinesTool> createState() => _LinesToolState();
}

class _LinesToolState extends State<LinesTool> {
  final _controller = TextEditingController(text: 'banana\napple\n\nbanana\ncherry\n');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply(List<String> Function(List<String>) f) {
    final lines = _controller.text.split('\n');
    setState(() => _controller.text = f(lines).join('\n'));
  }

  @override
  Widget build(BuildContext context) {
    final lines = _controller.text.isEmpty ? <String>[] : _controller.text.split('\n');
    final nonEmpty = lines.where((l) => l.trim().isNotEmpty).length;
    return toolList([
      TextField(
        controller: _controller,
        minLines: 8,
        maxLines: 8,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('每行一条内容'),
      ),
      gap8,
      Text('共 ${lines.length} 行，其中 $nonEmpty 行非空', style: const TextStyle(fontSize: 13, color: kMuted)),
      gap16,
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ActionChip(label: const Text('去重'), onPressed: () => _apply((l) => l.toSet().toList())),
          ActionChip(label: const Text('排序'), onPressed: () => _apply((l) => [...l]..sort())),
          ActionChip(label: const Text('去空行'), onPressed: () => _apply((l) => l.where((e) => e.trim().isNotEmpty).toList())),
          ActionChip(label: const Text('去首尾空格'), onPressed: () => _apply((l) => l.map((e) => e.trim()).toList())),
          ActionChip(label: const Text('反转行序'), onPressed: () => _apply((l) => l.reversed.toList())),
        ],
      ),
      gap16,
      FilledButton(
        onPressed: () => copyText(context, _controller.text),
        child: const Text('复制结果'),
      ),
    ]);
  }
}
