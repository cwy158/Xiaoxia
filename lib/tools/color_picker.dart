import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/widgets.dart';

class ColorPickerTool extends StatefulWidget {
  const ColorPickerTool({super.key});

  @override
  State<ColorPickerTool> createState() => _ColorPickerToolState();
}

class _ColorPickerToolState extends State<ColorPickerTool> {
  Uint8List? _bytes;
  ByteData? _rgba;
  int _w = 1;
  int _h = 1;
  Color? _color;

  Future<void> _pick() async {
    final bytes = await pickImageBytes();
    if (bytes == null) return;
    final image = await decodeImageFromList(bytes);
    final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _rgba = rgba;
      _w = image.width;
      _h = image.height;
      _color = null;
    });
  }

  /// 把点击位置换算成图片像素，读出颜色。图片以 BoxFit.fill 铺满与它同比例的框。
  void _sample(Offset p, Size box) {
    final data = _rgba;
    if (data == null || box.width == 0 || box.height == 0) return;
    final x = (p.dx / box.width * _w).floor().clamp(0, _w - 1).toInt();
    final y = (p.dy / box.height * _h).floor().clamp(0, _h - 1).toInt();
    final i = (y * _w + x) * 4;
    setState(() {
      _color = Color.fromARGB(255, data.getUint8(i), data.getUint8(i + 1), data.getUint8(i + 2));
    });
  }

  String _hex(Color c) {
    String h(double v) => (v * 255).round().toRadixString(16).padLeft(2, '0').toUpperCase();
    return '#${h(c.r)}${h(c.g)}${h(c.b)}';
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    return toolList([
      FilledButton(onPressed: _pick, child: Text(_bytes == null ? '选择图片' : '换一张图片')),
      if (_bytes != null) ...[
        gap16,
        const Text('点按或拖动图片取色', style: TextStyle(fontSize: 13, color: kMuted)),
        gap8,
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: _w / _h,
            child: LayoutBuilder(
              builder: (context, c) => GestureDetector(
                onTapDown: (d) => _sample(d.localPosition, c.biggest),
                onPanUpdate: (d) => _sample(d.localPosition, c.biggest),
                child: Image.memory(_bytes!, fit: BoxFit.fill),
              ),
            ),
          ),
        ),
        gap16,
        if (color != null) ...[
          Container(
            height: 72,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kLine),
            ),
          ),
          gap8,
          ResultRow(label: 'HEX', value: _hex(color)),
          ResultRow(
            label: 'RGB',
            value: '${(color.r * 255).round()}, ${(color.g * 255).round()}, ${(color.b * 255).round()}',
          ),
        ] else
          const Text('还没有取色', style: TextStyle(fontSize: 14, color: kMuted)),
      ],
    ]);
  }
}
