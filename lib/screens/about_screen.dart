import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('About and sources')),
      body: PageBody(
        children: [
          Text(
            'This course teaches Classical Arabic grammar through the classical '
            'texts themselves. Only the original words of each text (the matn) '
            'are used. Harakat, explanations, examples and quizzes were written '
            'for this app.',
            style: text.bodyLarge,
          ),
          const SectionTitle('Texts', icon: Icons.menu_book),
          for (final s in state.content.sources)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ArabicText(s.titleAr, matn: true, size: 24, bold: true),
                    Text(s.titleEn, style: text.titleMedium),
                    const SizedBox(height: 6),
                    Text(s.author),
                    const SizedBox(height: 6),
                    Text(s.status),
                    Text(s.whatWeUse),
                    Text(s.whatWeDoNotUse),
                  ],
                ),
              ),
            ),
          const SectionTitle('Fonts', icon: Icons.font_download_outlined),
          for (final f in state.content.fonts) ...[
            Card(
              child: ListTile(
                title: Text('${f.name} (${f.use})'),
                subtitle: Text('${f.license}. ${f.copyright}'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SectionTitle('Your progress', icon: Icons.restart_alt),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Reset progress?'),
                    content: const Text(
                      'This clears all completed lessons and quiz scores.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                );
                if (ok ?? false) await state.resetProgress();
              },
              child: const Text('Reset progress'),
            ),
          ),
        ],
      ),
    );
  }
}
