import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/widgets.dart';

/// 居中裁成正方形，再切成 3×3。放在后台 isolate 里跑，避免卡界面。
List<Uint8List> _cutIntoNine(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return const [];
  final src = img.bakeOrientation(decoded);
  final side = math.min(src.width, src.height);
  final x0 = (src.width - side) ~/ 2;
  final y0 = (src.height - side) ~/ 2;
  final cell = side ~/ 3;
  final pieces = <Uint8List>[];
  for (var row = 0; row < 3; row++) {
    for (var col = 0; col < 3; col++) {
      final piece = img.copyCrop(
        src,
        x: x0 + col * cell,
        y: y0 + row * cell,
        width: cell,
        height: cell,
      );
      pieces.add(Uint8List.fromList(img.encodeJpg(piece, quality: 95)));
    }
  }
  return pieces;
}

class GridCutTool extends StatefulWidget {
  const GridCutTool({super.key});

  @override
  State<GridCutTool> createState() => _GridCutToolState();
}

class _GridCutToolState extends State<GridCutTool> {
  List<Uint8List> _pieces = const [];
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final bytes = await pickImageBytes();
    if (bytes == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final pieces = await compute(_cutIntoNine, bytes);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _pieces = pieces;
      if (pieces.isEmpty) _error = '这张图片无法读取，换一张试试';
    });
  }

  Future<void> _share() async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final files = <XFile>[];
    for (var i = 0; i < _pieces.length; i++) {
      final file = File('${dir.path}/xiaoxia_${stamp}_${i + 1}.jpg');
      await file.writeAsBytes(_pieces[i]);
      files.add(XFile(file.path));
    }
    await Share.shareXFiles(files);
  }

  @override
  Widget build(BuildContext context) {
    return toolList([
      FilledButton(
        onPressed: _busy ? null : _pick,
        child: Text(_pieces.isEmpty ? '选择图片' : '换一张图片'),
      ),
      if (_busy)
        const Padding(
          padding: EdgeInsets.only(top: 24),
          child: Center(child: CircularProgressIndicator()),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: const TextStyle(fontSize: 14, color: kError)),
        ),
      if (_pieces.length == 9) ...[
        gap16,
        const Text('居中裁成正方形后切成 9 张', style: TextStyle(fontSize: 13, color: kMuted)),
        gap8,
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          children: [for (final p in _pieces) Image.memory(p, fit: BoxFit.cover)],
        ),
        gap16,
        OutlinedButton(onPressed: _share, child: const Text('保存或分享 9 张图')),
      ],
    ]);
  }
}
