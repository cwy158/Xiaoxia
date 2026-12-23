import 'package:flutter/material.dart';

enum ToolCategory {
  text('文本', Color(0xFF1F6F5C), Color(0xFFDCEFE8)),
  calc('计算', Color(0xFF3A4A9A), Color(0xFFE1E5F7)),
  life('生活', Color(0xFF8A4F0B), Color(0xFFF5E6CF)),
  image('图像', Color(0xFF7A3568), Color(0xFFF1DFEA));

  const ToolCategory(this.label, this.fg, this.bg);

  final String label;
  final Color fg;
  final Color bg;
}

/// 一个工具 = 一条注册信息 + 一个页面。新增工具只需要在 registry.dart 里加一项。
class Tool {
  const Tool({
    required this.id,
    required this.name,
    required this.desc,
    required this.glyph,
    required this.category,
    required this.builder,
  });

  final String id;
  final String name;
  final String desc;
  final String glyph;
  final ToolCategory category;
  final WidgetBuilder builder;
}
