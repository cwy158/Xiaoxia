import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/widgets.dart';

class DrawTool extends StatefulWidget {
  const DrawTool({super.key});

  @override
  State<DrawTool> createState() => _DrawToolState();
}

class _DrawToolState extends State<DrawTool> {
  final _controller = TextEditingController(text: '火锅\n拉面\n沙拉\n盖饭');
  final _random = Random();
  String? _picked;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<String> get _options =>
      _controller.text.split('\n').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

  void _draw() {
    final options = _options;
    if (options.isEmpty) return;
    HapticFeedback.selectionClick();
    setState(() => _picked = options[_random.nextInt(options.length)]);
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    return toolList([
      Text('每行一个选项，共 ${options.length} 个', style: const TextStyle(fontSize: 14, color: kMuted)),
      gap8,
      TextField(
        controller: _controller,
        minLines: 5,
        maxLines: 5,
        onChanged: (_) => setState(() => _picked = null),
        decoration: fieldDecoration('抽签选项，每行一个'),
      ),
      gap16,
      FilledButton(
        onPressed: options.isEmpty ? null : _draw,
        child: const Text('抽一个'),
      ),
      if (_picked != null) ...[
        gap16,
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kLine),
          ),
          child: Column(
            children: [
              const Text('抽中了', style: TextStyle(fontSize: 14, color: kMuted)),
              const SizedBox(height: 8),
              Text(
                _picked!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: kAccent),
              ),
            ],
          ),
        ),
      ],
    ]);
  }
}
