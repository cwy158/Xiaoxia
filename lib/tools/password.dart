import 'dart:math';

import 'package:flutter/material.dart';

import '../core/widgets.dart';

const _lower = 'abcdefghijklmnopqrstuvwxyz';
const _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
const _digits = '0123456789';
const _symbols = r'!@#$%^&*()-_=+[]{};:,.?';

class PasswordTool extends StatefulWidget {
  const PasswordTool({super.key});

  @override
  State<PasswordTool> createState() => _PasswordToolState();
}

class _PasswordToolState extends State<PasswordTool> {
  final _random = Random.secure();
  double _length = 16;
  bool _useUpper = true;
  bool _useLower = true;
  bool _useDigits = true;
  bool _useSymbols = false;
  String _password = '';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  void _generate() {
    final pools = <String>[
      if (_useLower) _lower,
      if (_useUpper) _upper,
      if (_useDigits) _digits,
      if (_useSymbols) _symbols,
    ];
    if (pools.isEmpty) {
      _password = '';
      return;
    }
    final length = _length.round();
    final all = pools.join();
    // 每类字符至少出现一次，其余随机，最后打乱顺序。
    final chars = <String>[
      for (final p in pools) p[_random.nextInt(p.length)],
      for (var i = pools.length; i < length; i++) all[_random.nextInt(all.length)],
    ]..shuffle(_random);
    _password = chars.join();
  }

  void _toggle(void Function() change) {
    setState(() {
      change();
      _generate();
    });
  }

  FilterChip _chip(String label, bool value, void Function(bool) set) {
    return FilterChip(
      label: Text(label),
      selected: value,
      showCheckmark: false,
      selectedColor: kAccentBg,
      backgroundColor: Colors.white,
      side: BorderSide(color: value ? kAccent : kField),
      labelStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: value ? kAccent : kInk),
      shape: const StadiumBorder(),
      onSelected: (v) => _toggle(() => set(v)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return toolList([
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine),
        ),
        child: SelectableText(
          _password.isEmpty ? '请至少选择一类字符' : _password,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
            color: _password.isEmpty ? kMuted : kInk,
          ),
        ),
      ),
      gap16,
      Text('长度 ${_length.round()}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
      Slider(
        value: _length,
        min: 6,
        max: 32,
        divisions: 26,
        label: '${_length.round()}',
        activeColor: kAccent,
        onChanged: (v) => _toggle(() => _length = v),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _chip('大写字母', _useUpper, (v) => _useUpper = v),
          _chip('小写字母', _useLower, (v) => _useLower = v),
          _chip('数字', _useDigits, (v) => _useDigits = v),
          _chip('符号', _useSymbols, (v) => _useSymbols = v),
        ],
      ),
      gap16,
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(_generate),
              child: const Text('换一个'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _password.isEmpty ? null : () => copyText(context, _password),
              child: const Text('复制'),
            ),
          ),
        ],
      ),
      gap8,
      const Text('密码只在本机生成，不会上传', style: TextStyle(fontSize: 13, color: kMuted)),
    ]);
  }
}
