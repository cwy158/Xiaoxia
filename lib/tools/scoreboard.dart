import 'package:flutter/material.dart';

import '../core/widgets.dart';

class ScoreboardTool extends StatefulWidget {
  const ScoreboardTool({super.key});

  @override
  State<ScoreboardTool> createState() => _ScoreboardToolState();
}

class _ScoreboardToolState extends State<ScoreboardTool> {
  final _names = ['甲队', '乙队'];
  final _scores = [0, 0];

  @override
  Widget build(BuildContext context) {
    return toolList([
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < 2; i++) ...[
            if (i == 1) const SizedBox(width: 12),
            Expanded(child: _team(i)),
          ],
        ],
      ),
      gap16,
      OutlinedButton(
        onPressed: () => setState(() {
          _scores[0] = 0;
          _scores[1] = 0;
        }),
        child: const Text('全部清零'),
      ),
    ]);
  }

  Widget _team(int i) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kLine),
      ),
      child: Column(
        children: [
          Text(_names[i], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Text(
            '${_scores[i]}',
            style: const TextStyle(
              fontSize: 64,
              height: 1,
              fontWeight: FontWeight.w700,
              color: kAccent,
            ),
          ),
          const SizedBox(height: 14),
          Semantics(
            label: '${_names[i]}加一分',
            child: FilledButton(
              onPressed: () => setState(() => _scores[i]++),
              child: const Text('+1'),
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            label: '${_names[i]}减一分',
            child: OutlinedButton(
              onPressed: () => setState(() => _scores[i]--),
              child: const Text('−1'),
            ),
          ),
        ],
      ),
    );
  }
}
