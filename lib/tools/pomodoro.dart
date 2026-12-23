import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/widgets.dart';

class PomodoroTool extends StatefulWidget {
  const PomodoroTool({super.key});

  @override
  State<PomodoroTool> createState() => _PomodoroToolState();
}

class _PomodoroToolState extends State<PomodoroTool> {
  int _minutes = 25;
  int? _left; // 剩余秒数；null 表示还没开始，按整段时长算
  Timer? _timer;

  int get _total => _minutes * 60;
  int get _remaining => _left ?? _total;
  bool get _running => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tick() {
    if (_remaining <= 1) {
      _timer?.cancel();
      HapticFeedback.heavyImpact();
      setState(() {
        _timer = null;
        _left = 0;
      });
    } else {
      setState(() => _left = _remaining - 1);
    }
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _timer = null);
      return;
    }
    if (_remaining == 0) _left = null;
    setState(() {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    });
  }

  void _reset([int? minutes]) {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _left = null;
      if (minutes != null) _minutes = minutes;
    });
  }

  String get _label {
    if (_running) return '暂停';
    if (_remaining == 0) return '再来一轮';
    return _remaining == _total ? '开始' : '继续';
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_remaining ~/ 60).toString().padLeft(2, '0');
    final ss = (_remaining % 60).toString().padLeft(2, '0');
    return toolList([
      ChipRow<int>(
        options: const {25: '专注 25 分钟', 5: '休息 5 分钟'},
        selected: _minutes,
        onSelected: _reset,
      ),
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.fromLTRB(16, 36, 16, 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
        ),
        child: Column(
          children: [
            Text(
              '$mm:$ss',
              style: const TextStyle(
                fontSize: 72,
                height: 1,
                fontWeight: FontWeight.w700,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 24),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_total - _remaining) / _total,
                minHeight: 8,
                color: kAccent,
                backgroundColor: const Color(0xFFE9E4D6),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(flex: 2, child: FilledButton(onPressed: _toggle, child: Text(_label))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: () => _reset(), child: const Text('重置'))),
        ],
      ),
    ]);
  }
}
