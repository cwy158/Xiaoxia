import 'package:flutter/material.dart';

import '../core/favorites.dart';
import '../core/tool.dart';
import '../core/widgets.dart';

/// 所有工具共用的外壳：标题栏 + 收藏星标 + 工具本体。
class ToolPage extends StatelessWidget {
  const ToolPage({super.key, required this.tool});

  final Tool tool;

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesScope.of(context);
    final fav = favs.has(tool.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(tool.name, style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: fav ? '取消收藏' : '收藏',
            icon: Icon(fav ? Icons.star : Icons.star_border, color: fav ? kStar : kInk),
            onPressed: () => favs.toggle(tool.id),
          ),
        ],
      ),
      body: SafeArea(child: tool.builder(context)),
    );
  }
}
