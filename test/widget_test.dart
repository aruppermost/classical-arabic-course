import 'package:arabic_course/data/app_state.dart';
import 'package:arabic_course/data/content_repository.dart';
import 'package:arabic_course/main.dart';
import 'package:arabic_course/screens/quiz_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final content = await CourseContent.load();
    state = await AppState.create(content);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ArabicCourseApp(state: state));
    await tester.pumpAndSettle();
  }

  testWidgets('home -> level -> lesson navigation', (tester) async {
    await pumpApp(tester);
    expect(find.text('Al-Ajurrumiyya'), findsOneWidget);
    expect(find.text('Coming soon'), findsNWidgets(5));

    await tester.tap(find.text('Al-Ajurrumiyya'));
    await tester.pumpAndSettle();
    expect(find.text('Level 1: Al-Ajurrumiyya'), findsOneWidget);

    await tester.tap(find.textContaining('What is speech'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson 1'), findsOneWidget);
    expect(find.text('The text (matn)'), findsOneWidget);
    expect(find.textContaining('الْكَلَامُ هُوَ اللَّفْظُ'), findsOneWidget);

    // Turning harakat off strips the vowel marks from the matn.
    await tester.tap(find.byTooltip('Hide harakat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الكلام هو اللفظ'), findsOneWidget);
    expect(state.showHarakat, isFalse);
  });

  testWidgets('answering all quiz questions correctly completes lesson', (
    tester,
  ) async {
    await pumpApp(tester);
    final level = state.content.levels[1];
    final lesson = level.lessons.first;
    await tester.pumpWidget(
      AppScope(
        state: state,
        child: MaterialApp(
          home: QuizScreen(level: level, index: 0, shuffle: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final (i, q) in lesson.quiz.indexed) {
      expect(
        find.text('Question ${i + 1} of ${lesson.quiz.length}'),
        findsOneWidget,
      );
      await tester.tap(find.text(q.options[q.answer]).first);
      await tester.pumpAndSettle();
      expect(find.text('Correct!'), findsOneWidget);
      await tester.tap(
        find.textContaining(
          i < lesson.quiz.length - 1 ? 'Next question' : 'See result',
        ),
      );
      await tester.pumpAndSettle();
    }

    expect(
      find.text('${lesson.quiz.length} / ${lesson.quiz.length}'),
      findsOneWidget,
    );
    expect(state.isCompleted(lesson.id), isTrue);
    expect(state.bestScore(lesson.id), lesson.quiz.length);
  });

  testWidgets('phone-sized screen lays out without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ArabicCourseApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Al-Ajurrumiyya'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al-Ajurrumiyya'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.textContaining('What is speech'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
