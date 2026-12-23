import 'package:flutter/material.dart';

import '../core/favorites.dart';
import '../core/registry.dart';
import '../core/tool.dart';
import '../core/widgets.dart';
import 'settings_page.dart';
import 'tool_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: const [
            ToolListPage(),
            ToolListPage(favoritesOnly: true),
            SettingsPage(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.apps_outlined),
            selectedIcon: Icon(Icons.apps),
            label: '工具',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: '收藏',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune),
            selectedIcon: Icon(Icons.tune),
            label: '设置',
          ),
        ],
      ),
    );
  }
}

/// 工具列表。favoritesOnly 为 true 时就是“收藏”页。
class ToolListPage extends StatefulWidget {
  const ToolListPage({super.key, this.favoritesOnly = false});

  final bool favoritesOnly;

  @override
  State<ToolListPage> createState() => _ToolListPageState();
}

class _ToolListPageState extends State<ToolListPage> {
  String _query = '';
  ToolCategory? _category;

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesScope.of(context);
    final q = _query.trim().toLowerCase();
    final tools = allTools.where((t) {
      if (widget.favoritesOnly) return favs.has(t.id);
      if (_category != null && t.category != _category) return false;
      if (q.isEmpty) return true;
      return t.name.toLowerCase().contains(q) || t.desc.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Text(
          widget.favoritesOnly ? '收藏' : '小匣',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          widget.favoritesOnly
              ? '已收藏 ${favs.count} 个工具'
              : '你的随身工具箱 · ${allTools.length} 个工具',
          style: const TextStyle(fontSize: 14, color: kMuted),
        ),
        gap16,
        if (!widget.favoritesOnly) ...[
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: fieldDecoration('搜索工具'),
          ),
          const SizedBox(height: 12),
          ChipRow<ToolCategory?>(
            options: {
              null: '全部',
              for (final c in ToolCategory.values) c: c.label,
            },
            selected: _category,
            onSelected: (c) => setState(() => _category = c),
          ),
          gap16,
        ],
        for (final t in tools) ToolTile(tool: t),
        if (tools.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
            child: Text(
              widget.favoritesOnly ? '还没有收藏。在工具列表里点星标，常用的工具会出现在这里。' : '没有找到相关工具',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.6, color: kMuted),
            ),
          ),
      ],
    );
  }
}

class ToolTile extends StatelessWidget {
  const ToolTile({super.key, required this.tool});

  final Tool tool;

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesScope.of(context);
    final fav = favs.has(tool.id);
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
        contentPadding: const EdgeInsets.fromLTRB(10, 4, 4, 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tool.category.bg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            tool.glyph,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: tool.category.fg,
            ),
          ),
        ),
        title: Text(tool.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(tool.desc),
        trailing: IconButton(
          tooltip: fav ? '取消收藏 ${tool.name}' : '收藏 ${tool.name}',
          icon: Icon(
            fav ? Icons.star : Icons.star_border,
            color: fav ? kStar : kMuted,
          ),
          onPressed: () => favs.toggle(tool.id),
        ),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => ToolPage(tool: tool)),
        ),
      ),
    );
  }
}
