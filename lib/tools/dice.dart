import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/widgets.dart';

class DiceTool extends StatefulWidget {
  const DiceTool({super.key});

  @override
  State<DiceTool> createState() => _DiceToolState();
}

class _DiceToolState extends State<DiceTool> {
  final _random = Random();
  final _min = TextEditingController(text: '1');
  final _max = TextEditingController(text: '100');
  int _mode = 0; // 0 骰子 1 硬币 2 随机数
  int _count = 1;
  List<int> _dice = const [];
  String? _coin;
  int? _number;
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _roll() {
    HapticFeedback.selectionClick();
    setState(() {
      _error = null;
      switch (_mode) {
        case 0:
          _dice = [for (var i = 0; i < _count; i++) _random.nextInt(6) + 1];
        case 1:
          _coin = _random.nextBool() ? '正面' : '反面';
        default:
          final lo = int.tryParse(_min.text.trim());
          final hi = int.tryParse(_max.text.trim());
          if (lo == null || hi == null || lo > hi || hi - lo >= 1000000000) {
            _error = '请填写两个整数，且最小值不大于最大值';
            _number = null;
          } else {
            _number = lo + _random.nextInt(hi - lo + 1);
          }
      }
    });
  }

  Widget _bigBox(String text) {
    return Container(
      width: 84,
      height: 84,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Text(text, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, color: kAccent)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return toolList([
      ChipRow<int>(
        options: const {0: '骰子', 1: '硬币', 2: '随机数'},
        selected: _mode,
        onSelected: (m) => setState(() => _mode = m),
      ),
      gap16,
      if (_mode == 0) ...[
        ChipRow<int>(
          options: const {1: '1 个', 2: '2 个', 3: '3 个'},
          selected: _count,
          onSelected: (c) => setState(() {
            _count = c;
            _dice = const [];
          }),
        ),
        gap16,
      ],
      if (_mode == 2) ...[
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _min,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                decoration: fieldDecoration('最小值'),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('到', style: TextStyle(fontSize: 16)),
            ),
            Expanded(
              child: TextField(
                controller: _max,
                keyboardType: const TextInputType.numberWithOptions(signed: true),
                decoration: fieldDecoration('最大值'),
              ),
            ),
          ],
        ),
        gap16,
      ],
      FilledButton(
        onPressed: _roll,
        child: Text(_mode == 0 ? '掷骰子' : (_mode == 1 ? '抛硬币' : '生成')),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: const TextStyle(fontSize: 14, color: kError)),
        ),
      gap16,
      if (_mode == 0 && _dice.isNotEmpty)
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [for (final d in _dice) _bigBox('$d')],
        ),
      if (_mode == 0 && _dice.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(
            '合计 ${_dice.fold<int>(0, (a, b) => a + b)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      if (_mode == 1 && _coin != null)
        Center(
          child: Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: kAccentBg,
              shape: BoxShape.circle,
              border: Border.all(color: kAccent, width: 3),
            ),
            child: Text(_coin!, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: kAccent)),
          ),
        ),
      if (_mode == 2 && _number != null)
        Center(
          child: Text(
            '$_number',
            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w700, color: kAccent),
          ),
        ),
    ]);
  }
}
