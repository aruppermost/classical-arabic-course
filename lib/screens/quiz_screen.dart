import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/arabic.dart';
import '../widgets/common.dart';
import 'certificate_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.course,
    required this.index,
    this.shuffle = true,
  });

  final Course course;
  final int index;

  /// Shuffle answer order on each attempt. Tests turn this off.
  final bool shuffle;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<List<int>> _order; // display order of options per question
  int _current = 0;
  int _correct = 0;
  int? _picked; // original option index chosen for the current question
  bool _finished = false;
  bool _passed = false;

  Lesson get _lesson => widget.course.lessons[widget.index];

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final rnd = Random();
    _order = [
      for (final q in _lesson.quiz)
        [for (var i = 0; i < q.options.length; i++) i]
          ..shuffle(widget.shuffle ? rnd : _NoShuffle()),
    ];
    _current = 0;
    _correct = 0;
    _picked = null;
    _finished = false;
  }

  void _pick(int option) {
    if (_picked != null) return;
    setState(() {
      _picked = option;
      if (option == _lesson.quiz[_current].answer) _correct++;
    });
  }

  void _next() {
    setState(() {
      if (_current < _lesson.quiz.length - 1) {
        _current++;
        _picked = null;
      } else {
        _finished = true;
        _passed = AppScope.of(context)
            .recordQuiz(_lesson.id, _correct, _lesson.quiz.length);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Quiz: ${_lesson.titleEn}')),
      body: _finished ? _buildResult(context) : _buildQuestion(context),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final q = _lesson.quiz[_current];
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final answered = _picked != null;
    final total = _lesson.quiz.length;

    return PageBody(
      maxWidth: 720,
      children: [
        LinearProgressIndicator(
          value: (_current + (answered ? 1 : 0)) / total,
          minHeight: 6,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 8),
        Text('Question ${_current + 1} of $total', style: text.labelLarge),
        const SizedBox(height: 16),
        MixedText(
          q.prompt,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        if (q.arabic != null) ...[
          const SizedBox(height: 12),
          ArabicText(
            q.arabic!,
            matn: true,
            size: 34,
            align: TextAlign.center,
            color: scheme.primary,
          ),
        ],
        const SizedBox(height: 16),
        for (final i in _order[_current]) ...[
          _OptionTile(
            label: q.options[i],
            state: !answered
                ? _OptionState.idle
                : i == q.answer
                ? _OptionState.correct
                : i == _picked
                ? _OptionState.wrong
                : _OptionState.dimmed,
            onTap: () => _pick(i),
          ),
          const SizedBox(height: 10),
        ],
        if (answered) ...[
          const SizedBox(height: 6),
          _Feedback(correct: _picked == q.answer, explanation: q.explanation),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                _current < total - 1 ? 'Next question' : 'See result',
              ),
              onPressed: _next,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResult(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final total = _lesson.quiz.length;
    final hasNext = widget.index < widget.course.lessons.length - 1;
    final courseDone = AppScope.of(context).isCourseComplete(widget.course);
    return PageBody(
      maxWidth: 560,
      children: [
        const SizedBox(height: 30),
        Icon(
          _passed ? Icons.emoji_events : Icons.replay,
          size: 72,
          color: _passed ? scheme.primary : scheme.secondary,
        ),
        const SizedBox(height: 12),
        Text(
          '$_correct / $total',
          textAlign: TextAlign.center,
          style: text.displaySmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          _passed
              ? 'Well done! This lesson is marked complete.'
              : 'You need ${(AppState.passMark * total).ceil()} correct to '
                    'complete the lesson. Review it and try again.',
          textAlign: TextAlign.center,
          style: text.bodyLarge,
        ),
        if (_passed) ...[
          const SizedBox(height: 8),
          const ArabicText(
            'بَارَكَ اللَّهُ فِيكَ',
            matn: true,
            size: 26,
            align: TextAlign.center,
          ),
        ],
        const SizedBox(height: 28),
        if (_passed && courseDone)
          FilledButton.icon(
            icon: const Icon(Icons.workspace_premium),
            onPressed: () => openCertificate(context, widget.course),
            label: const Text('Get your certificate'),
          )
        else if (_passed && hasNext)
          FilledButton(
            onPressed: () => Navigator.of(context).pop('next'),
            child: const Text('Next lesson'),
          ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => setState(_start),
          child: const Text('Try again'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to the lesson'),
        ),
      ],
    );
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.state,
    required this.onTap,
  });

  final String label;
  final _OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (Color? bg, Color border, IconData? icon) = switch (state) {
      _OptionState.idle => (null, scheme.outlineVariant, null),
      _OptionState.correct => (
        Colors.green.withValues(alpha: .12),
        Colors.green.shade600,
        Icons.check_circle,
      ),
      _OptionState.wrong => (
        scheme.errorContainer.withValues(alpha: .5),
        scheme.error,
        Icons.cancel,
      ),
      _OptionState.dimmed => (null, scheme.outlineVariant, null),
    };
    return Material(
      color: bg ?? Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: border,
          width: state == _OptionState.idle ? 1 : 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: state == _OptionState.idle ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Opacity(
                  opacity: state == _OptionState.dimmed ? .55 : 1,
                  child: MixedText(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              if (icon != null) Icon(icon, color: border),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.explanation});

  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            correct ? 'Correct!' : 'Not quite.',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 4),
            MixedText(explanation, style: text.bodyLarge),
          ],
        ],
      ),
    );
  }
}

/// A Random whose shuffle leaves the list in its original order.
class _NoShuffle implements Random {
  // List.shuffle swaps element i-1 with nextInt(i); returning i - 1 keeps
  // every element where it is.
  @override
  int nextInt(int max) => max - 1;
  @override
  double nextDouble() => 0;
  @override
  bool nextBool() => false;
}
