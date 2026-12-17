import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import '../widgets/course_cover.dart';
import 'about_screen.dart';
import 'course_screen.dart';
import 'lesson_screen.dart';
import 'settings_sheet.dart';

void openCourse(BuildContext context, Course course) =>
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => CourseScreen(course: course)));

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final courses = state.content.courses;
    final featured = courses.where((c) => c.featured).toList();
    final others = courses.where((c) => !c.featured).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.coral,
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Text(
                'ع',
                style: TextStyle(
                  fontFamily: kMatnFont,
                  color: Colors.white,
                  fontSize: 22,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Flexible(
              child: Text('Classical Arabic', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Reading settings',
            icon: const Icon(Icons.palette_outlined),
            onPressed: () => showSettingsSheet(context),
          ),
          IconButton(
            tooltip: 'About and sources',
            icon: const Icon(Icons.info_outline),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const AboutScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 40),
        children: [
          const _Hero(),
          if (featured.isNotEmpty) ...[
            const Bounded(
              child: SectionTitle(
                'Your current focus',
                icon: Icons.star_rounded,
              ),
            ),
            for (final c in featured)
              Bounded(child: FeaturedCourseCard(course: c)),
          ],
          const Bounded(
            child: SectionTitle('All courses', icon: Icons.school_outlined),
          ),
          Bounded(
            child: LayoutBuilder(
              builder: (context, box) {
                final cols = box.maxWidth > 1000
                    ? 3
                    : box.maxWidth > 620
                    ? 2
                    : 1;
                const gap = 18.0;
                final w = (box.maxWidth - gap * (cols - 1)) / cols;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final c in others)
                      SizedBox(
                        width: w,
                        child: CourseCard(course: c),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final cont = state.continueCourse;
    final text = Theme.of(context).textTheme;
    return Container(
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(0, 28, 0, 32),
      child: Bounded(
        child: LayoutBuilder(
          builder: (context, box) {
            final intro = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Learn Arabic from the classical texts',
                  style: text.headlineMedium?.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 10),
                Text(
                  'Verse by verse and line by line, with full harakat, clear '
                  'explanations and a quiz after every lesson.',
                  style: text.titleMedium?.copyWith(
                    color: Colors.white70,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 14),
                const ArabicText(
                  'مَنْ يُحْكِمْ تَصَرُّفَهُ يَحُزْ مِنَ اللُّغَةِ الْأَبْوَابَ',
                  matn: true,
                  size: 22,
                  align: TextAlign.left,
                  color: AppColors.gold,
                ),
              ],
            );
            if (cont == null) return intro;
            final card = _ContinueCard(course: cont);
            if (box.maxWidth < 820) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [intro, const SizedBox(height: 20), card],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(flex: 5, child: intro),
                const SizedBox(width: 32),
                Expanded(flex: 4, child: card),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final i = state.resumeIndex(course);
    final lesson = course.lessons[i];
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.inkSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTINUE LEARNING',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            course.titleEn,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Lesson ${i + 1}: ${lesson.titleEn}',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          ProgressLine(value: state.courseProgress(course), light: true),
          const SizedBox(height: 14),
          FilledButton.icon(
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Resume lesson'),
            onPressed: () => openLesson(context, course, i),
          ),
        ],
      ),
    );
  }
}

class FeaturedCourseCard extends StatelessWidget {
  const FeaturedCourseCard({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final started = state.hasStarted(course);
    final details = Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              Pill(course.track),
              const Pill(
                'Current focus',
                icon: Icons.bolt_rounded,
                color: Color(0xFFFFE9D6),
                textColor: Color(0xFFB2431B),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(course.titleEn, style: text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            course.author,
            style: text.bodyMedium?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          Text(course.subtitle, style: text.bodyLarge),
          const SizedBox(height: 14),
          _Stats(course: course),
          const SizedBox(height: 16),
          if (started) ...[
            ProgressLine(value: state.courseProgress(course)),
            const SizedBox(height: 16),
          ],
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: () =>
                    openLesson(context, course, state.resumeIndex(course)),
                child: Text(started ? 'Continue course' : 'Start course'),
              ),
              OutlinedButton(
                onPressed: () => openCourse(context, course),
                child: const Text('View curriculum'),
              ),
            ],
          ),
        ],
      ),
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openCourse(context, course),
        child: LayoutBuilder(
          builder: (context, box) {
            if (box.maxWidth < 760) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CourseCover(course: course, height: 170),
                  details,
                ],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: box.maxWidth * .42,
                    child: CourseCover(
                      course: course,
                      titleSize: 46,
                      radius: 0,
                      height: null,
                    ),
                  ),
                  Expanded(child: details),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600);
    Widget item(IconData icon, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 4),
        Text(label, style: style),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        item(Icons.play_lesson_outlined, '${course.lessons.length} lessons'),
        item(Icons.schedule, '${course.totalMinutes} min'),
        item(Icons.quiz_outlined, '${course.quizQuestions} quiz questions'),
      ],
    );
  }
}

class CourseCard extends StatelessWidget {
  const CourseCard({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final available = course.isAvailable;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: available ? () => openCourse(context, course) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                CourseCover(course: course, height: 140),
                if (!available)
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: Pill(
                      'Coming soon',
                      color: Colors.white,
                      textColor: AppColors.ink,
                    ),
                  ),
                if (state.isCourseComplete(course))
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: Pill(
                      'Completed',
                      icon: Icons.workspace_premium,
                      color: AppColors.gold,
                      textColor: AppColors.ink,
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course.levelLabel.toUpperCase(),
                    style: text.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(course.titleEn, style: text.titleMedium),
                  if (course.author.isNotEmpty)
                    Text(
                      course.author,
                      style: text.bodySmall?.copyWith(color: AppColors.muted),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    course.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  if (available)
                    state.hasStarted(course)
                        ? ProgressLine(value: state.courseProgress(course))
                        : _Stats(course: course)
                  else
                    Text(
                      'In preparation',
                      style: text.bodyMedium?.copyWith(color: AppColors.muted),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
