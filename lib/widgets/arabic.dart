import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';

const kMatnFont = 'Amiri';
const kArabicUiFont = 'NotoNaskhArabic';

final _harakat = RegExp('[ً-ٰٟۖ-ۭ]');
const _arChars = '؀-ۿݐ-ݿﭐ-﷿ﹰ-﻿';
final _arabicRun = RegExp('[$_arChars]+(?:[\\s،؛:]+[$_arChars]+)*');

/// Removes harakat (short vowels, tanwin, shadda, sukun and the like).
String stripHarakat(String s) => s.replaceAll(_harakat, '');

/// Applies the learner's harakat setting.
String withHarakatSetting(BuildContext context, String s) =>
    AppScope.of(context).showHarakat ? s : stripHarakat(s);

/// A block of Arabic text, always laid out right to left.
class ArabicText extends StatelessWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.size = 24,
    this.matn = false,
    this.bold = false,
    this.align = TextAlign.right,
    this.color,
  });

  final String text;
  final double size;
  final bool matn;
  final bool bold;
  final TextAlign align;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Text(
      withHarakatSetting(context, text),
      textDirection: TextDirection.rtl,
      textAlign: align,
      style: TextStyle(
        fontFamily: matn ? kMatnFont : kArabicUiFont,
        fontSize: size * state.textScale,
        // Generous line height so harakat above and below never collide.
        height: matn ? 2.1 : 1.8,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: color,
      ),
    );
  }
}

/// English text that may contain Arabic words. Arabic runs get the Arabic
/// font at a slightly larger size so harakat stay readable.
class MixedText extends StatelessWidget {
  const MixedText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scale = AppScope.of(context).textScale;
    final baseSize = (base.fontSize ?? 15) * scale;
    final spans = <TextSpan>[];
    var last = 0;
    for (final m in _arabicRun.allMatches(text)) {
      if (m.start > last) {
        spans.add(TextSpan(text: text.substring(last, m.start)));
      }
      spans.add(
        TextSpan(
          text: withHarakatSetting(context, m.group(0)!),
          style: TextStyle(
            fontFamily: kArabicUiFont,
            fontSize: baseSize * 1.2,
            height: 1.5,
          ),
        ),
      );
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return Text.rich(
      TextSpan(children: spans),
      style: base.copyWith(fontSize: baseSize, height: 1.55),
    );
  }
}
