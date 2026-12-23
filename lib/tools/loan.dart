import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/widgets.dart';

String _money(double x) {
  final s = x.toStringAsFixed(2);
  final parts = s.split('.');
  final grouped = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');
  return '$grouped.${parts[1]} 元';
}

class LoanTool extends StatefulWidget {
  const LoanTool({super.key});

  @override
  State<LoanTool> createState() => _LoanToolState();
}

class _LoanToolState extends State<LoanTool> {
  final _amount = TextEditingController(text: '100');
  final _rate = TextEditingController(text: '3.5');
  final _years = TextEditingController(text: '30');
  int _method = 0;

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _years.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String hint, String suffix, {bool decimal = true}) {
    return TextField(
      controller: c,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      onChanged: (_) => setState(() {}),
      decoration: fieldDecoration(hint, suffix: suffix),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = double.tryParse(_amount.text.trim());
    final rate = double.tryParse(_rate.text.trim());
    final years = int.tryParse(_years.text.trim());
    final valid = amount != null && amount > 0 && rate != null && rate >= 0 && years != null && years > 0;

    final rows = <(String, String)>[];
    if (valid) {
      final p = amount! * 10000;
      final n = years! * 12;
      final r = rate! / 1200;
      if (_method == 0) {
        final monthly = r == 0 ? p / n : p * r * math.pow(1 + r, n).toDouble() / (math.pow(1 + r, n).toDouble() - 1);
        final total = monthly * n;
        rows.addAll([
          ('每月还款', _money(monthly)),
          ('总利息', _money(total - p)),
          ('还款总额', _money(total)),
        ]);
      } else {
        final principal = p / n;
        final interest = p * r * (n + 1) / 2;
        rows.addAll([
          ('首月还款', _money(principal + p * r)),
          ('末月还款', _money(principal * (1 + r))),
          ('每月递减', _money(principal * r)),
          ('总利息', _money(interest)),
          ('还款总额', _money(p + interest)),
        ]);
      }
    }

    return toolList([
      ChipRow<int>(
        options: const {0: '等额本息', 1: '等额本金'},
        selected: _method,
        onSelected: (m) => setState(() => _method = m),
      ),
      gap16,
      _field(_amount, '贷款总额', '万元'),
      gap8,
      _field(_rate, '年利率', '%'),
      gap8,
      _field(_years, '贷款年限', '年', decimal: false),
      gap16,
      if (!valid)
        const Text('请填写大于 0 的贷款总额和年限，利率不能为负', style: TextStyle(fontSize: 14, color: kError)),
      for (final r in rows) ResultRow(label: r.$1, value: r.$2),
    ]);
  }
}
