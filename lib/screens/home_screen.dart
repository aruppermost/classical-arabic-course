import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import 'about_screen.dart';
import 'level_screen.dart';
import 'settings_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final levels = state.content.levels;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Classical Arabic'),
        actions: [
          IconButton(
            tooltip: 'Reading settings',
            icon: const Icon(Icons.text_fields),
            onPressed: () => showSettingsSheet(context),
          ),
          IconButton(
            tooltip: 'About and sources',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
        ],
      ),
      body: PageBody(
        maxWidth: 1000,
        children: [
          const _Header(),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth > 700 ? 2 : 1;
              const gap = 14.0;
              final width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final level in levels)
                    SizedBox(
                      width: width,
                      child: LevelCard(level: level),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final intro = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Classical Arabic Grammar',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: scheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Study the classical texts step by step, from the '
                'Ajurrumiyya to the Alfiyya.',
                style: TextStyle(
                  color: scheme.onPrimary.withValues(alpha: .85),
                ),
              ),
            ],
          );
          final title = ArabicText(
            'النَّحْوُ الْعَرَبِيُّ',
            matn: true,
            size: 30,
            color: scheme.onPrimary,
          );
          if (c.maxWidth < 560) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [title, intro],
            );
          }
          return Row(
            children: [
              Expanded(child: intro),
              const SizedBox(width: 16),
              title,
            ],
          );
        },
      ),
    );
  }
}

class LevelCard extends StatelessWidget {
  const LevelCard({super.key, required this.level});

  final Level level;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final available = level.isAvailable;
    final done = state.completedCount(level.lessons.map((l) => l.id));
    final total = level.lessons.length;

    return Opacity(
      opacity: available ? 1 : .6,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: available
              ? () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => LevelScreen(level: level)),
                )
              : null,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        '${level.number}',
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Text(
                        level.titleEn,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: ArabicText(
                          level.titleAr,
                          matn: true,
                          size: 22,
                          bold: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(level.descriptionEn, style: text.bodyMedium),
                const SizedBox(height: 14),
                if (available) ...[
                  LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    borderRadius: BorderRadius.circular(4),
                    minHeight: 6,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$done of $total lessons complete',
                    style: text.bodySmall,
                  ),
                ] else
                  Text(
                    'Coming soon',
                    style: text.labelLarge?.copyWith(color: scheme.outline),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
