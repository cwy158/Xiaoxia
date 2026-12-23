import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../core/widgets.dart';

String _fmt(Duration d) {
  final mm = d.inMinutes.toString().padLeft(2, '0');
  final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
  final cs = ((d.inMilliseconds % 1000) ~/ 10).toString().padLeft(2, '0');
  return '$mm:$ss.$cs';
}

class StopwatchTool extends StatefulWidget {
  const StopwatchTool({super.key});

  @override
  State<StopwatchTool> createState() => _StopwatchToolState();
}

class _StopwatchToolState extends State<StopwatchTool> {
  final _sw = Stopwatch();
  final List<Duration> _laps = []; // 最新的在最前
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_sw.isRunning) {
      _sw.stop();
      _timer?.cancel();
      _timer = null;
    } else {
      _sw.start();
      _timer = Timer.periodic(const Duration(milliseconds: 40), (_) => setState(() {}));
    }
    setState(() {});
  }

  void _lap() {
    if (_sw.isRunning) setState(() => _laps.insert(0, _sw.elapsed));
  }

  void _reset() {
    _sw.stop();
    _sw.reset();
    _timer?.cancel();
    _timer = null;
    setState(_laps.clear);
  }

  @override
  Widget build(BuildContext context) {
    return toolList([
      Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
        ),
        child: Text(
          _fmt(_sw.elapsed),
          style: const TextStyle(
            fontSize: 56,
            height: 1,
            fontWeight: FontWeight.w700,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ),
      gap16,
      Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _sw.isRunning ? _lap : null,
              child: const Text('计次'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: FilledButton(
              onPressed: _toggle,
              child: Text(_sw.isRunning ? '暂停' : (_sw.elapsed == Duration.zero ? '开始' : '继续')),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton(onPressed: _reset, child: const Text('重置')),
          ),
        ],
      ),
      gap16,
      for (var i = 0; i < _laps.length; i++)
        ResultRow(
          label: '第 ${_laps.length - i} 次',
          value: '${_fmt(_laps[i])}　+${_fmt(_laps[i] - (i + 1 < _laps.length ? _laps[i + 1] : Duration.zero))}',
          onTap: () {},
        ),
    ]);
  }
}
