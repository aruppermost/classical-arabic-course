import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import 'quiz_screen.dart';
import 'settings_sheet.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.level, required this.index});

  final Level level;
  final int index;

  Lesson get lesson => level.lessons[index];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('Lesson ${index + 1}'),
        actions: [
          IconButton(
            tooltip: state.showHarakat ? 'Hide harakat' : 'Show harakat',
            isSelected: state.showHarakat,
            icon: const Icon(Icons.format_color_text_outlined),
            selectedIcon: const Icon(Icons.format_color_text),
            onPressed: () => state.showHarakat = !state.showHarakat,
          ),
          IconButton(
            tooltip: state.showTranslation
                ? 'Hide translation'
                : 'Show translation',
            isSelected: state.showTranslation,
            icon: const Icon(Icons.translate_outlined),
            selectedIcon: const Icon(Icons.translate),
            onPressed: () => state.showTranslation = !state.showTranslation,
          ),
          IconButton(
            tooltip: 'Reading settings',
            icon: const Icon(Icons.text_fields),
            onPressed: () => showSettingsSheet(context),
          ),
        ],
      ),
      body: PageBody(
        children: [
          ArabicText(
            lesson.titleAr,
            matn: true,
            size: 34,
            bold: true,
            align: TextAlign.center,
            color: scheme.primary,
          ),
          Text(
            lesson.titleEn,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          const SectionTitle('The text (matn)', icon: Icons.menu_book),
          _MatnCard(lines: lesson.matn),
          if (lesson.explanation.isNotEmpty) ...[
            const SectionTitle('Explanation', icon: Icons.lightbulb_outline),
            for (final p in lesson.explanation)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MixedText(p, style: text.bodyLarge),
              ),
          ],
          if (lesson.terms.isNotEmpty) ...[
            const SectionTitle('Key terms', icon: Icons.bookmark_border),
            Card(
              child: Column(
                children: [
                  for (final (i, t) in lesson.terms.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(t.en, style: text.bodyLarge)),
                          const SizedBox(width: 12),
                          ArabicText(t.ar, size: 22, matn: true, bold: true),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          if (lesson.examples.isNotEmpty) ...[
            const SectionTitle('Examples', icon: Icons.format_quote),
            for (final ex in lesson.examples) ...[
              _ExampleCard(example: ex),
              const SizedBox(height: 10),
            ],
          ],
          const SizedBox(height: 20),
          if (lesson.quiz.isNotEmpty)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 18),
              ),
              icon: const Icon(Icons.quiz_outlined),
              label: Text('Take the quiz (${lesson.quiz.length} questions)'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuizScreen(level: level, index: index),
                ),
              ),
            ),
          const SizedBox(height: 12),
          _LessonNav(level: level, index: index),
        ],
      ),
    );
  }
}

class _MatnCard extends StatelessWidget {
  const _MatnCard({required this.lines});

  final List<MatnLine> lines;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final light = Theme.of(context).brightness == Brightness.light;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
      decoration: BoxDecoration(
        color: light ? const Color(0xFFFFFBF0) : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9C9A3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionArea(
                    child: ArabicText(
                      line.ar,
                      matn: true,
                      size: line.isHeading ? 28 : 27,
                      bold: line.isHeading,
                      align: line.isHeading
                          ? TextAlign.center
                          : TextAlign.justify,
                      color: line.isHeading ? scheme.primary : null,
                    ),
                  ),
                  if (state.showTranslation && line.en.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        line.en,
                        textAlign: line.isHeading
                            ? TextAlign.center
                            : TextAlign.left,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                          fontSize: 14 * state.textScale,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  const _ExampleCard({required this.example});

  final Example example;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArabicText(example.ar, matn: true, size: 26),
            Text(
              example.en,
              style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (example.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              MixedText(
                example.note,
                style: text.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LessonNav extends StatelessWidget {
  const _LessonNav({required this.level, required this.index});

  final Level level;
  final int index;

  @override
  Widget build(BuildContext context) {
    void go(int i) => Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LessonScreen(level: level, index: i),
      ),
    );
    return Row(
      children: [
        if (index > 0)
          TextButton.icon(
            icon: const Icon(Icons.arrow_back),
            label: const Text('Previous lesson'),
            onPressed: () => go(index - 1),
          ),
        const Spacer(),
        if (index < level.lessons.length - 1)
          TextButton.icon(
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Next lesson'),
            onPressed: () => go(index + 1),
          ),
      ],
    );
  }
}
