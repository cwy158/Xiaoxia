import 'dart:convert';

import 'package:flutter/material.dart';

import '../core/widgets.dart';

String? _base64Decode(String s) {
  try {
    var t = s.trim().replaceAll(RegExp(r'\s'), '').replaceAll('-', '+').replaceAll('_', '/');
    while (t.length % 4 != 0) {
      t += '=';
    }
    return utf8.decode(base64Decode(t));
  } catch (_) {
    return null;
  }
}

String? _urlDecode(String s) {
  try {
    return Uri.decodeComponent(s);
  } catch (_) {
    return null;
  }
}

class CodecTool extends StatefulWidget {
  const CodecTool({super.key});

  @override
  State<CodecTool> createState() => _CodecToolState();
}

class _CodecToolState extends State<CodecTool> {
  final _controller = TextEditingController(text: '你好，小匣');
  int _mode = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    final String encoded;
    final String? decoded;
    if (_mode == 0) {
      encoded = base64Encode(utf8.encode(text));
      decoded = _base64Decode(text);
    } else {
      encoded = Uri.encodeComponent(text);
      decoded = _urlDecode(text);
    }
    return toolList([
      ChipRow<int>(
        options: const {0: 'Base64', 1: 'URL'},
        selected: _mode,
        onSelected: (m) => setState(() => _mode = m),
      ),
      gap16,
      TextField(
        controller: _controller,
        minLines: 4,
        maxLines: 4,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入要编码或解码的文本'),
      ),
      gap16,
      ResultRow(label: '编码结果', value: text.isEmpty ? '—' : encoded),
      ResultRow(label: '解码结果', value: text.isEmpty ? '—' : (decoded ?? '—')),
      if (text.isNotEmpty && decoded == null)
        const Text('这段文本不是有效的编码，无法解码', style: TextStyle(fontSize: 14, color: kError)),
      const SizedBox(height: 8),
      const Text('点按结果即可复制', style: TextStyle(fontSize: 13, color: kMuted)),
    ]);
  }
}
