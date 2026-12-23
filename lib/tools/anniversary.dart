import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/widgets.dart';

const _prefsKey = 'anniversaries';

class _Event {
  _Event(this.name, this.date);

  final String name;
  final DateTime date;

  Map<String, String> toJson() => {'n': name, 'd': date.toIso8601String().substring(0, 10)};
}

String _two(int n) => n.toString().padLeft(2, '0');

String _fmtDate(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

int _daysBetween(DateTime a, DateTime b) {
  return DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

class AnniversaryTool extends StatefulWidget {
  const AnniversaryTool({super.key});

  @override
  State<AnniversaryTool> createState() => _AnniversaryToolState();
}

class _AnniversaryToolState extends State<AnniversaryTool> {
  final List<_Event> _events = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_prefsKey) ?? const <String>[];
    final events = <_Event>[];
    for (final s in saved) {
      try {
        final m = jsonDecode(s) as Map<String, dynamic>;
        events.add(_Event(m['n'] as String, DateTime.parse(m['d'] as String)));
      } catch (_) {
        // 跳过损坏的记录
      }
    }
    events.sort((a, b) => a.date.compareTo(b.date));
    if (!mounted) return;
    setState(() {
      _events
        ..clear()
        ..addAll(events);
      _loaded = true;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsKey, _events.map((e) => jsonEncode(e.toJson())).toList());
  }

  Future<void> _add() async {
    final nameController = TextEditingController();
    var date = _today();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          title: const Text('添加日子'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                decoration: fieldDecoration('名称，例如“生日”'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  final p = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2200),
                  );
                  if (p != null) setDialog(() => date = p);
                },
                child: Text(_fmtDate(date)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('取消')),
            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('添加')),
          ],
        ),
      ),
    );
    final name = nameController.text.trim();
    if (ok != true || name.isEmpty || !mounted) return;
    setState(() {
      _events.add(_Event(name, date));
      _events.sort((a, b) => a.date.compareTo(b.date));
    });
    await _save();
  }

  Future<void> _remove(_Event e) async {
    setState(() => _events.remove(e));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final today = _today();
    return toolList([
      FilledButton(onPressed: _add, child: const Text('添加日子')),
      gap16,
      if (_loaded && _events.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24, horizontal: 8),
          child: Text(
            '还没有记录。添加生日、纪念日或考试日，这里会显示还有多少天。',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.6, color: kMuted),
          ),
        ),
      for (final e in _events) _row(e, _daysBetween(today, e.date)),
    ]);
  }

  Widget _row(_Event e, int diff) {
    final String label;
    final Color color;
    if (diff > 0) {
      label = '还有 $diff 天';
      color = kAccent;
    } else if (diff == 0) {
      label = '就是今天';
      color = kStar;
    } else {
      label = '已过 ${-diff} 天';
      color = kMuted;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: kLine),
      ),
      child: ListTile(
        title: Text(e.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(_fmtDate(e.date)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
            IconButton(
              tooltip: '删除 ${e.name}',
              icon: const Icon(Icons.delete_outline, color: kMuted),
              onPressed: () => _remove(e),
            ),
          ],
        ),
      ),
    );
  }
}
