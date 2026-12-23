import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/widgets.dart';

class QrCodeTool extends StatefulWidget {
  const QrCodeTool({super.key});

  @override
  State<QrCodeTool> createState() => _QrCodeToolState();
}

class _QrCodeToolState extends State<QrCodeTool> {
  final _controller = TextEditingController(text: 'https://example.com');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _controller.text;
    return toolList([
      TextField(
        controller: _controller,
        minLines: 3,
        maxLines: 3,
        onChanged: (_) => setState(() {}),
        decoration: fieldDecoration('输入文本或链接'),
      ),
      gap16,
      Container(
        height: 280,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
        ),
        child: text.isEmpty
            ? const Text('输入内容后会在这里生成二维码', style: TextStyle(color: kMuted))
            : QrImageView(
                data: text,
                size: 240,
                backgroundColor: Colors.white,
                // 超出二维码容量时给出提示，而不是抛异常。
                errorStateBuilder: (_, __) => const Text('内容太长，放不进二维码', style: TextStyle(color: kError)),
              ),
      ),
    ]);
  }
}
