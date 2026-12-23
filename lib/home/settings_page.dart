import 'package:flutter/material.dart';

import '../core/favorites.dart';
import '../core/widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = FavoritesScope.of(context);
    const lines = ['没有广告，没有推送', '不常驻后台，不自行唤醒', '文件只在本机处理，不上传'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        const Text('设置', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        gap16,
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kLine),
          ),
          child: Column(
            children: [
              for (var i = 0; i < lines.length; i++)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    border: i == lines.length - 1
                        ? null
                        : const Border(bottom: BorderSide(color: Color(0xFFEEEADF))),
                  ),
                  child: Text(lines[i], style: const TextStyle(fontSize: 16)),
                ),
            ],
          ),
        ),
        gap16,
        OutlinedButton(
          onPressed: favs.count == 0 ? null : favs.clear,
          child: const Text('清空收藏'),
        ),
        const SizedBox(height: 24),
        const Center(
          child: Text('小匣 v0.1.0', style: TextStyle(fontSize: 13, color: kMuted)),
        ),
      ],
    );
  }
}
