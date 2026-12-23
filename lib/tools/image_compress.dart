import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/widgets.dart';

class _Job {
  const _Job(this.bytes, this.quality, this.maxSide);

  final Uint8List bytes;
  final int quality;

  /// 长边上限；0 表示不缩放。
  final int maxSide;
}

/// 解码、按需缩小、重新编码为 JPEG。放在后台 isolate 里跑。
Uint8List _compress(_Job job) {
  final decoded = img.decodeImage(job.bytes);
  if (decoded == null) return Uint8List(0);
  var image = img.bakeOrientation(decoded);
  if (job.maxSide > 0 && math.max(image.width, image.height) > job.maxSide) {
    image = image.width >= image.height
        ? img.copyResize(image, width: job.maxSide)
        : img.copyResize(image, height: job.maxSide);
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: job.quality));
}

String _size(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / 1024 / 1024).toStringAsFixed(2)} MB';
}

class ImageCompressTool extends StatefulWidget {
  const ImageCompressTool({super.key});

  @override
  State<ImageCompressTool> createState() => _ImageCompressToolState();
}

class _ImageCompressToolState extends State<ImageCompressTool> {
  Uint8List? _original;
  Uint8List? _result;
  double _quality = 75;
  int _maxSide = 0;
  bool _busy = false;
  String? _error;

  Future<void> _pick() async {
    final bytes = await pickImageBytes();
    if (bytes == null) return;
    setState(() {
      _original = bytes;
      _result = null;
      _error = null;
    });
  }

  Future<void> _run() async {
    final original = _original;
    if (original == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final out = await compute(_compress, _Job(original, _quality.round(), _maxSide));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = out.isEmpty ? null : out;
      if (out.isEmpty) _error = '这张图片无法读取，换一张试试';
    });
  }

  Future<void> _share() async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/xiaoxia_${DateTime.now().millisecondsSinceEpoch}.jpg');
    await file.writeAsBytes(_result!);
    await Share.shareXFiles([XFile(file.path)]);
  }

  @override
  Widget build(BuildContext context) {
    final original = _original;
    final result = _result;
    return toolList([
      FilledButton(
        onPressed: _busy ? null : _pick,
        child: Text(original == null ? '选择图片' : '换一张图片'),
      ),
      if (original != null) ...[
        gap16,
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: Image.memory(result ?? original, fit: BoxFit.contain),
          ),
        ),
        gap16,
        Text('画质 ${_quality.round()}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        Slider(
          value: _quality,
          min: 10,
          max: 95,
          divisions: 17,
          label: '${_quality.round()}',
          activeColor: kAccent,
          onChanged: (v) => setState(() => _quality = v),
        ),
        const Text('长边上限', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        gap8,
        ChipRow<int>(
          options: const {0: '不缩放', 2048: '2048 px', 1080: '1080 px'},
          selected: _maxSide,
          onSelected: (v) => setState(() => _maxSide = v),
        ),
        gap16,
        FilledButton(onPressed: _busy ? null : _run, child: Text(_busy ? '压缩中…' : '开始压缩')),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: const TextStyle(fontSize: 14, color: kError)),
          ),
        if (result != null) ...[
          gap16,
          ResultRow(label: '原图', value: _size(original.length), onTap: () {}),
          ResultRow(
            label: '压缩后',
            value: '${_size(result.length)}（${(result.length / original.length * 100).round()}%）',
            highlight: true,
            onTap: () {},
          ),
          gap8,
          OutlinedButton(onPressed: _share, child: const Text('保存或分享')),
        ],
      ],
    ]);
  }
}
