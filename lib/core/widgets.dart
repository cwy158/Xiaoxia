import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

const kPaper = Color(0xFFF6F3EC);
const kInk = Color(0xFF1F2A2E);
const kMuted = Color(0xFF5B6663);
const kAccent = Color(0xFF1F6F5C);
const kAccentBg = Color(0xFFDCEFE8);
const kLine = Color(0xFFE4DFD2);
const kField = Color(0xFFCFC8B8);
const kStar = Color(0xFFB7791F);
const kError = Color(0xFFA8321F);

const gap8 = SizedBox(height: 8);
const gap16 = SizedBox(height: 16);

/// 每个工具页的外层滚动容器。
Widget toolList(List<Widget> children) {
  return ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
    children: children,
  );
}

InputDecoration fieldDecoration(String hint, {String? suffix}) {
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c, width: w),
      );
  return InputDecoration(
    hintText: hint,
    suffixText: suffix,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border(kField),
    enabledBorder: border(kField),
    focusedBorder: border(kAccent, 2),
  );
}

Future<void> copyText(BuildContext context, String text) async {
  await Clipboard.setData(ClipboardData(text: text));
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('已复制'), duration: Duration(seconds: 1)));
}

/// 一行“标签 + 结果”，默认点按复制结果。
class ResultRow extends StatelessWidget {
  const ResultRow({
    super.key,
    required this.label,
    required this.value,
    this.onTap,
    this.highlight = false,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            color: highlight ? kAccentBg : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: highlight ? kAccent : kLine),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap ?? (value == '—' ? null : () => copyText(context, value)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: kMuted)),
          Text(
            value,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: kAccent),
          ),
        ],
      ),
    );
  }
}

/// 一排单选标签。
class ChipRow<T> extends StatelessWidget {
  const ChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in options.entries)
          ChoiceChip(
            label: Text(e.value),
            selected: e.key == selected,
            showCheckmark: false,
            selectedColor: kAccent,
            backgroundColor: Colors.white,
            side: BorderSide(color: e.key == selected ? kAccent : kField),
            labelStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: e.key == selected ? Colors.white : kInk,
            ),
            shape: const StadiumBorder(),
            onSelected: (_) => onSelected(e.key),
          ),
      ],
    );
  }
}

/// 从相册选一张图，返回原始字节；取消则返回 null。
Future<Uint8List?> pickImageBytes() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  return file.readAsBytes();
}
