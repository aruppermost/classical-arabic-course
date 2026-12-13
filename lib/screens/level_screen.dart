import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';

class LevelScreen extends StatelessWidget {
  const LevelScreen({super.key, required this.level});

  final Level level;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Level ${level.number}: ${level.titleEn}')),
      body: PageBody(
        children: [
          ArabicText(
            level.titleAr,
            matn: true,
            size: 34,
            bold: true,
            align: TextAlign.center,
          ),
          Text(
            level.descriptionEn,
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
          const SizedBox(height: 20),
          for (final (i, lesson) in level.lessons.indexed) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: state.isCompleted(lesson.id)
                    ? Icon(Icons.check_circle, color: scheme.primary, size: 32)
                    : CircleAvatar(
                        radius: 16,
                        backgroundColor: scheme.secondaryContainer,
                        child: Text('${i + 1}'),
                      ),
                title: ArabicText(lesson.titleAr, size: 21, matn: true),
                subtitle: Text(_subtitle(state, lesson)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LessonScreen(level: level, index: i),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  String _subtitle(AppState state, Lesson lesson) {
    final best = state.bestScore(lesson.id);
    final score = best == null
        ? ''
        : '  ·  Best quiz score $best/${lesson.quiz.length}';
    return '${lesson.titleEn}$score';
  }
}
