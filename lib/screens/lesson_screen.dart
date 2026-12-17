import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import 'course_screen.dart';
import 'layout_sheet.dart';
import 'quiz_screen.dart';
import 'settings_sheet.dart';

void openLesson(
  BuildContext context,
  Course course,
  int index, {
  bool replace = false,
}) {
  final route = MaterialPageRoute<void>(
    builder: (_) => LessonScreen(course: course, index: index),
  );
  replace
      ? Navigator.of(context).pushReplacement(route)
      : Navigator.of(context).push(route);
}

/// The lesson player: lesson content with a resizable curriculum sidebar,
/// previous/next navigation and the quiz button.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.course, required this.index});

  final Course course;
  final int index;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late int _index = widget.index;
  ScrollController? _scroll;
  final _scaffold = GlobalKey<ScaffoldState>();

  Course get course => widget.course;
  Lesson get lesson => course.lessons[_index];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scroll == null) {
      final state = AppScope.of(context);
      _scroll = ScrollController(
        initialScrollOffset: state.scrollOffset(lesson.id),
      );
      state.openedLesson(course, lesson);
    }
  }

  @override
  void dispose() {
    _saveScroll();
    _scroll?.dispose();
    super.dispose();
  }

  void _saveScroll() {
    final c = _scroll;
    if (c != null && c.hasClients) {
      AppScope.of(context).saveScrollOffset(lesson.id, c.offset);
    }
  }

  void _go(int i) {
    if (i < 0 || i >= course.lessons.length) return;
    _saveScroll();
    final state = AppScope.of(context);
    setState(() => _index = i);
    state.openedLesson(course, lesson);
    _scaffold.currentState?.closeEndDrawer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll!.hasClients) _scroll!.jumpTo(state.scrollOffset(lesson.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final showSidebar = wide && state.sidebarVisible;

    final sidebar = _Sidebar(course: course, current: _index, onOpen: _go);
    final content = NotificationListener<ScrollEndNotification>(
      onNotification: (_) {
        _saveScroll();
        return false;
      },
      child: _LessonContent(
        key: ValueKey(lesson.id),
        course: course,
        index: _index,
        controller: _scroll!,
      ),
    );

    return Scaffold(
      key: _scaffold,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(course.titleEn),
            Text(
              'Lesson ${_index + 1} of ${course.lessons.length}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: _ProgressRing(value: state.courseProgress(course)),
          ),
          if (MediaQuery.sizeOf(context).width >= 600) ...[
            IconButton(
              tooltip: state.showHarakat ? 'Hide harakat' : 'Show harakat',
              icon: Icon(
                state.showHarakat
                    ? Icons.format_color_text
                    : Icons.format_color_reset_outlined,
              ),
              onPressed: () => state.showHarakat = !state.showHarakat,
            ),
            IconButton(
              tooltip: 'Reading colours and text',
              icon: const Icon(Icons.palette_outlined),
              onPressed: () => showSettingsSheet(context),
            ),
            IconButton(
              tooltip: 'Arrange the lesson',
              icon: const Icon(Icons.dashboard_customize_outlined),
              onPressed: () => showLayoutSheet(context),
            ),
          ] else
            PopupMenuButton<String>(
              tooltip: 'Reading options',
              icon: const Icon(Icons.tune),
              onSelected: (v) => switch (v) {
                'harakat' => state.showHarakat = !state.showHarakat,
                'colours' => showSettingsSheet(context),
                _ => showLayoutSheet(context),
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'harakat',
                  child: Text(
                    state.showHarakat ? 'Hide harakat' : 'Show harakat',
                  ),
                ),
                const PopupMenuItem(
                  value: 'colours',
                  child: Text('Reading colours and text'),
                ),
                const PopupMenuItem(
                  value: 'layout',
                  child: Text('Arrange the lesson'),
                ),
              ],
            ),
          IconButton(
            tooltip: wide
                ? (state.sidebarVisible
                      ? 'Hide course content'
                      : 'Show course content')
                : 'Course content',
            icon: const Icon(Icons.view_sidebar_outlined),
            onPressed: () => wide
                ? state.sidebarVisible = !state.sidebarVisible
                : _scaffold.currentState?.openEndDrawer(),
          ),
          const SizedBox(width: 6),
        ],
      ),
      endDrawer: wide
          ? null
          : Drawer(width: 340, child: SafeArea(child: sidebar)),
      body: showSidebar
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: state.sidebarOnRight
                  ? [
                      Expanded(child: content),
                      _Splitter(onRight: true),
                      SizedBox(width: state.sidebarWidth, child: sidebar),
                    ]
                  : [
                      SizedBox(width: state.sidebarWidth, child: sidebar),
                      _Splitter(onRight: false),
                      Expanded(child: content),
                    ],
            )
          : content,
      bottomNavigationBar: _PlayerBar(
        hasPrev: _index > 0,
        hasNext: _index < course.lessons.length - 1,
        hasQuiz: lesson.quiz.isNotEmpty,
        onPrev: () => _go(_index - 1),
        onNext: () => _go(_index + 1),
        onQuiz: () async {
          final result = await Navigator.of(context).push<String>(
            MaterialPageRoute(
              builder: (_) => QuizScreen(course: course, index: _index),
            ),
          );
          if (result == 'next') _go(_index + 1);
        },
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: '${(value * 100).round()}% of the course complete',
      child: SizedBox(
        width: 34,
        height: 34,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: value,
              strokeWidth: 3.5,
              color: const Color(0xFF5BE0B3),
              backgroundColor: Colors.white24,
            ),
            Text(
              '${(value * 100).round()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.course,
    required this.current,
    required this.onOpen,
  });

  final Course course;
  final int current;
  final void Function(int) onOpen;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Course content', style: text.titleMedium),
                const SizedBox(height: 8),
                ProgressLine(value: state.courseProgress(course)),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              child: Curriculum(
                course: course,
                current: current,
                compact: true,
                onOpen: onOpen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Drag to resize the sidebar.
class _Splitter extends StatelessWidget {
  const _Splitter({required this.onRight});

  final bool onRight;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) =>
            state.sidebarWidth += onRight ? -d.delta.dx : d.delta.dx,
        child: Container(
          width: 9,
          color: AppColors.line,
          alignment: Alignment.center,
          child: Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.muted.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerBar extends StatelessWidget {
  const _PlayerBar({
    required this.hasPrev,
    required this.hasNext,
    required this.hasQuiz,
    required this.onPrev,
    required this.onNext,
    required this.onQuiz,
  });

  final bool hasPrev, hasNext, hasQuiz;
  final VoidCallback onPrev, onNext, onQuiz;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 520;
    return Material(
      color: Colors.white,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              if (narrow)
                IconButton.outlined(
                  tooltip: 'Previous lesson',
                  onPressed: hasPrev ? onPrev : null,
                  icon: const Icon(Icons.chevron_left),
                )
              else
                TextButton.icon(
                  onPressed: hasPrev ? onPrev : null,
                  icon: const Icon(Icons.chevron_left),
                  label: const Text('Previous'),
                ),
              const Spacer(),
              if (hasQuiz)
                FilledButton.icon(
                  onPressed: onQuiz,
                  icon: const Icon(Icons.quiz_outlined),
                  label: Text(narrow ? 'Quiz' : 'Take the quiz'),
                ),
              const Spacer(),
              if (narrow)
                IconButton.outlined(
                  tooltip: 'Next lesson',
                  onPressed: hasNext ? onNext : null,
                  icon: const Icon(Icons.chevron_right),
                )
              else
                TextButton.icon(
                  onPressed: hasNext ? onNext : null,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right),
                  label: const Text('Next'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonContent extends StatelessWidget {
  const _LessonContent({
    super.key,
    required this.course,
    required this.index,
    required this.controller,
  });

  final Course course;
  final int index;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lesson = course.lessons[index];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    var sectionNo = 0;
    var section = course.sections.first;
    var n = 0;
    for (final (i, s) in course.sections.indexed) {
      if (index < n + s.lessons.length) {
        sectionNo = i + 1;
        section = s;
        break;
      }
      n += s.lessons.length;
    }

    final panels = <Widget>[];
    final order = state.panelOrder;
    final hidden = state.hiddenPanels;
    final visible = order.where((p) => !hidden.contains(p)).toList();
    for (final id in visible) {
      final body = switch (id) {
        'matn' => lesson.matn.isEmpty ? null : MatnPanel(lines: lesson.matn),
        'explanation' =>
          lesson.explanation.isEmpty
              ? null
              : _WhiteCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final p in lesson.explanation)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: MixedText(p, style: text.bodyLarge),
                        ),
                    ],
                  ),
                ),
        'terms' => lesson.terms.isEmpty ? null : _Terms(terms: lesson.terms),
        'examples' =>
          lesson.examples.isEmpty ? null : _Examples(examples: lesson.examples),
        _ => null,
      };
      if (body == null) continue;
      panels.add(_Panel(id: id, visible: visible, child: body));
    }

    return ListView(
      controller: controller,
      padding: const EdgeInsets.only(top: 24, bottom: 40),
      children: [
        Bounded(
          maxWidth: 900,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SECTION $sectionNo · ${section.titleEn.toUpperCase()}',
                style: text.labelMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 6),
              Text(lesson.titleEn, style: text.headlineSmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 16, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${lesson.minutes} min',
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(width: 14),
                  if (state.isCompleted(lesson.id))
                    const Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 16,
                          color: AppColors.emerald,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Completed',
                          style: TextStyle(
                            color: AppColors.emerald,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: ArabicText(
                        lesson.titleAr,
                        matn: true,
                        size: 24,
                        bold: true,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        for (final p in panels) Bounded(maxWidth: 900, child: p),
        if (hidden.isNotEmpty)
          Bounded(
            maxWidth: 900,
            child: Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Hidden:',
                    style: TextStyle(color: AppColors.muted),
                  ),
                  for (final h in order.where(hidden.contains))
                    ActionChip(
                      avatar: const Icon(Icons.visibility_outlined, size: 16),
                      label: Text(AppState.panelNames[h]!),
                      onPressed: () => state.setPanelVisible(h, true),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A lesson panel with a title and a menu to move it up, down or hide it.
class _Panel extends StatelessWidget {
  const _Panel({required this.id, required this.visible, required this.child});

  final String id;
  final List<String> visible;
  final Widget child;

  static const _icons = {
    'matn': Icons.menu_book,
    'explanation': Icons.lightbulb_outline,
    'terms': Icons.bookmark_border,
    'examples': Icons.format_quote,
  };

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    void move(int by) {
      final order = state.panelOrder;
      final i = order.indexOf(id);
      // Move past the neighbouring visible panel.
      final vi = visible.indexOf(id) + by;
      if (vi < 0 || vi >= visible.length) return;
      final j = order.indexOf(visible[vi]);
      order
        ..removeAt(i)
        ..insert(j, id);
      state.panelOrder = order;
    }

    final vi = visible.indexOf(id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          AppState.panelNames[id]!,
          icon: _icons[id],
          trailing: PopupMenuButton<String>(
            tooltip: 'Move or hide this panel',
            icon: const Icon(Icons.more_horiz, color: AppColors.muted),
            onSelected: (v) => switch (v) {
              'up' => move(-1),
              'down' => move(1),
              _ => state.setPanelVisible(id, false),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'up',
                enabled: vi > 0,
                child: const ListTile(
                  leading: Icon(Icons.arrow_upward),
                  title: Text('Move up'),
                ),
              ),
              PopupMenuItem(
                value: 'down',
                enabled: vi < visible.length - 1,
                child: const ListTile(
                  leading: Icon(Icons.arrow_downward),
                  title: Text('Move down'),
                ),
              ),
              const PopupMenuItem(
                value: 'hide',
                child: ListTile(
                  leading: Icon(Icons.visibility_off_outlined),
                  title: Text('Hide'),
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _WhiteCard extends StatelessWidget {
  const _WhiteCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(padding: const EdgeInsets.all(20), child: child),
  );
}

/// The classical text on the learner's chosen paper colour. Verses of
/// poetry are set in two halves, as in printed books.
class MatnPanel extends StatelessWidget {
  const MatnPanel({super.key, required this.lines});

  final List<MatnLine> lines;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ink = state.inkColor;
    final paper = state.paperColor;
    var verseNo = 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        color: paper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ink.withValues(alpha: .15)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in lines) ...[
            if (line.isVerse)
              _Verse(line: line, number: ++verseNo, ink: ink)
            else
              SelectionArea(
                child: ArabicText(
                  line.ar,
                  matn: true,
                  size: line.isHeading ? 28 : 27,
                  bold: line.isHeading,
                  align: line.isHeading ? TextAlign.center : TextAlign.justify,
                  color: ink,
                ),
              ),
            if (state.showTranslation && line.en.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  line.en,
                  textAlign: line.isHeading ? TextAlign.center : TextAlign.left,
                  style: TextStyle(
                    fontStyle: FontStyle.italic,
                    color: ink.withValues(alpha: .72),
                    fontSize: 14.5 * state.textScale,
                    height: 1.45,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _Verse extends StatelessWidget {
  const _Verse({required this.line, required this.number, required this.ink});

  final MatnLine line;
  final int number;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink.withValues(alpha: .35)),
      ),
      child: Text(
        '$number',
        style: TextStyle(fontSize: 12, color: ink, fontWeight: FontWeight.w700),
      ),
    );
    Widget half(String t, TextAlign a) =>
        ArabicText(t, matn: true, size: 26, align: a, color: ink);
    return SelectionArea(
      child: LayoutBuilder(
        builder: (context, box) {
          final halves = box.maxWidth > 640
              ? Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    Expanded(child: half(line.ar, TextAlign.center)),
                    const SizedBox(width: 24),
                    Expanded(child: half(line.ar2!, TextAlign.center)),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    half(line.ar, TextAlign.right),
                    half(line.ar2!, TextAlign.left),
                  ],
                );
          return Row(
            textDirection: TextDirection.rtl,
            children: [
              badge,
              const SizedBox(width: 10),
              Expanded(child: halves),
            ],
          );
        },
      ),
    );
  }
}

class _Terms extends StatelessWidget {
  const _Terms({required this.terms});

  final List<Term> terms;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Column(
        children: [
          for (final (i, t) in terms.indexed) ...[
            if (i > 0) const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(t.en, style: text.bodyLarge)),
                  const SizedBox(width: 12),
                  Flexible(
                    child: ArabicText(
                      t.ar,
                      size: 22,
                      matn: true,
                      bold: true,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples({required this.examples});

  final List<Example> examples;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth > 640 ? 2 : 1;
        final w = (box.maxWidth - 14 * (cols - 1)) / cols;
        return Wrap(
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final ex in examples)
              SizedBox(
                width: w,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ArabicText(
                          ex.ar,
                          matn: true,
                          size: 26,
                          color: AppColors.emerald,
                        ),
                        Text(
                          ex.en,
                          style: text.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (ex.note.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          MixedText(
                            ex.note,
                            style: text.bodyMedium?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
