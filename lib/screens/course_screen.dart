import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import '../widgets/course_cover.dart';
import 'certificate_screen.dart';
import 'lesson_screen.dart';

/// The course landing page: overview, what you'll learn, and curriculum.
class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final source = state.content.sources
        .where(
          (s) =>
              course.titleAr.contains(stripHarakat(s.titleAr)) ||
              s.titleAr.contains(stripHarakat(course.titleAr)),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(course.titleEn)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 48),
        children: [
          _Header(course: course),
          if (state.isCourseComplete(course))
            Bounded(child: _CompleteBanner(course: course)),
          if (course.whatYouLearn.isNotEmpty) ...[
            const Bounded(
              child: SectionTitle("What you'll learn", icon: Icons.task_alt),
            ),
            Bounded(child: _LearnBox(items: course.whatYouLearn)),
          ],
          const Bounded(
            child: SectionTitle(
              'Course content',
              icon: Icons.view_list_rounded,
            ),
          ),
          Bounded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                '${course.sections.length} sections · '
                '${course.lessons.length} lessons · ${course.totalMinutes} min',
                style: text.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
          ),
          Bounded(child: Curriculum(course: course)),
          const Bounded(
            child: SectionTitle('About this course', icon: Icons.menu_book),
          ),
          Bounded(child: Text(course.descriptionEn, style: text.bodyLarge)),
          for (final s in source)
            Bounded(
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('About the text', style: text.titleMedium),
                        const SizedBox(height: 6),
                        Text(s.author),
                        Text(s.status),
                        Text(s.whatWeUse),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final started = state.hasStarted(course);
    final complete = state.isCourseComplete(course);

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Pill(course.track, color: Colors.white12, textColor: Colors.white),
        const SizedBox(height: 12),
        Text(
          course.titleEn,
          style: text.headlineMedium?.copyWith(color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(
          course.subtitle,
          style: text.titleMedium?.copyWith(
            color: Colors.white70,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'By ${course.author}',
          style: const TextStyle(
            color: AppColors.gold,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 18,
          runSpacing: 6,
          children: [
            for (final (icon, label) in [
              (Icons.play_lesson_outlined, '${course.lessons.length} lessons'),
              (Icons.schedule, '${course.totalMinutes} min'),
              (Icons.quiz_outlined, '${course.quizQuestions} questions'),
              (Icons.workspace_premium_outlined, 'Certificate'),
            ])
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: Colors.white70),
                  const SizedBox(width: 5),
                  Text(label, style: const TextStyle(color: Colors.white70)),
                ],
              ),
          ],
        ),
      ],
    );

    final action = Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CourseCover(course: course, height: 150),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (started) ...[
                  Text('Your progress', style: text.labelLarge),
                  const SizedBox(height: 6),
                  ProgressLine(value: state.courseProgress(course)),
                  const SizedBox(height: 14),
                ],
                FilledButton(
                  onPressed: () =>
                      openLesson(context, course, state.resumeIndex(course)),
                  child: Text(
                    complete
                        ? 'Review course'
                        : started
                        ? 'Continue course'
                        : 'Start course',
                  ),
                ),
                if (complete) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.workspace_premium),
                    label: const Text('View certificate'),
                    onPressed: () => openCertificate(context, course),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return Container(
      color: AppColors.ink,
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Bounded(
        child: LayoutBuilder(
          builder: (context, box) => box.maxWidth < 820
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [info, const SizedBox(height: 20), action],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: info),
                    const SizedBox(width: 32),
                    SizedBox(width: 340, child: action),
                  ],
                ),
        ),
      ),
    );
  }
}

class _LearnBox extends StatelessWidget {
  const _LearnBox({required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: LayoutBuilder(
          builder: (context, box) {
            final cols = box.maxWidth > 640 ? 2 : 1;
            final w = (box.maxWidth - 20 * (cols - 1)) / cols;
            return Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                for (final item in items)
                  SizedBox(
                    width: w,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_rounded,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: MixedText(item)),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CompleteBanner extends StatelessWidget {
  const _CompleteBanner({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF4DC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.gold),
        ),
        child: Row(
          children: [
            const Icon(Icons.emoji_events, color: Color(0xFFC98A0B), size: 36),
            const SizedBox(width: 14),
            const Expanded(
              child: Text(
                'You have completed this course. Well done!',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
            TextButton(
              onPressed: () => openCertificate(context, course),
              child: const Text('Certificate'),
            ),
          ],
        ),
      ),
    );
  }
}

/// The course curriculum: sections with numbered lessons and checkmarks.
/// Used on the course page and in the lesson player's sidebar.
class Curriculum extends StatelessWidget {
  const Curriculum({
    super.key,
    required this.course,
    this.current,
    this.compact = false,
    this.onOpen,
  });

  final Course course;
  final int? current;
  final bool compact;
  final void Function(int index)? onOpen;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    var n = 0;
    final tiles = <Widget>[];
    for (final (si, section) in course.sections.indexed) {
      final start = n;
      final done = state.completedCount(section.lessons.map((l) => l.id));
      final containsCurrent =
          current != null &&
          current! >= start &&
          current! < start + section.lessons.length;
      tiles.add(
        Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: !compact || containsCurrent,
            backgroundColor: compact ? null : const Color(0xFFF9F8F6),
            collapsedBackgroundColor: compact ? null : const Color(0xFFF9F8F6),
            tilePadding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
            title: Text(
              'Section ${si + 1}: ${section.titleEn}',
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            subtitle: Text(
              '$done / ${section.lessons.length} complete',
              style: text.bodySmall?.copyWith(color: AppColors.muted),
            ),
            children: [
              for (final (li, lesson) in section.lessons.indexed)
                _LessonRow(
                  course: course,
                  lesson: lesson,
                  index: start + li,
                  selected: current == start + li,
                  compact: compact,
                  onOpen: onOpen,
                ),
            ],
          ),
        ),
      );
      if (!compact && si < course.sections.length - 1) {
        tiles.add(Divider(height: 1, color: scheme.outlineVariant));
      }
      n += section.lessons.length;
    }
    if (compact) return Column(children: tiles);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(children: tiles),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.course,
    required this.lesson,
    required this.index,
    required this.selected,
    required this.compact,
    this.onOpen,
  });

  final Course course;
  final Lesson lesson;
  final int index;
  final bool selected;
  final bool compact;
  final void Function(int index)? onOpen;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final done = state.isCompleted(lesson.id);
    final best = state.bestScore(lesson.id);
    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: .55)
          : Colors.transparent,
      child: InkWell(
        onTap: () => onOpen != null
            ? onOpen!(index)
            : openLesson(context, course, index),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 18,
            vertical: 10,
          ),
          child: Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.play_circle_outline,
                color: done ? scheme.primary : AppColors.muted,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${index + 1}. ${lesson.titleEn}',
                      style: TextStyle(
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 13, color: AppColors.muted),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '${lesson.minutes} min'
                            '${best == null ? '' : '  ·  Quiz $best/${lesson.quiz.length}'}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!compact && MediaQuery.sizeOf(context).width > 560)
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ArabicText(lesson.titleAr, matn: true, size: 19),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
