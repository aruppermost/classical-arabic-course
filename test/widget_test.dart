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

  Future<void> pumpApp(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ArabicCourseApp(state: state));
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, Finder f) async {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  for (final (name, size) in [
    ('desktop', const Size(1400, 1000)),
    ('phone', const Size(390, 844)),
  ]) {
    testWidgets('$name: catalogue -> course -> lesson, resume card', (
      tester,
    ) async {
      await pumpApp(tester, size);
      expect(find.text('Your current focus'), findsOneWidget);
      expect(find.text('Lāmiyyat al-Afʿāl'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tapText(tester, find.text('View curriculum'));
      await tester.scrollUntilVisible(
        find.text('Course content'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Course content'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tapText(tester, find.textContaining('1. Praise and blessings'));
      expect(find.text('Lesson 1 of 4'), findsOneWidget);
      expect(find.textContaining('الْحَمْدُ لِلَّهِ'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();
      expect(find.text('Lesson 2 of 4'), findsOneWidget);

      // Back to the catalogue: the resume card points at lesson 2.
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
      await tester.pumpAndSettle();
      expect(find.text('CONTINUE LEARNING'), findsOneWidget);
      expect(find.textContaining('Lesson 2:'), findsOneWidget);
    });
  }

  testWidgets('hiding a panel and reordering is saved', (tester) async {
    await pumpApp(tester, const Size(1400, 1000));
    state.setPanelVisible('terms', false);
    state.panelOrder = ['explanation', 'matn', 'terms', 'examples'];
    expect(state.hiddenPanels, {'terms'});
    expect(state.panelOrder.first, 'explanation');
    final again = await AppState.create(state.content);
    expect(again.panelOrder.first, 'explanation');
    expect(again.hiddenPanels, {'terms'});
  });

  testWidgets('reading colours keep text readable', (tester) async {
    state.paperColor = const Color(0xFF15171C); // night
    state.customInk = const Color(0xFF111111); // black on night: unreadable
    expect(
      AppState.contrastRatio(state.inkColor, state.paperColor),
      greaterThan(4.5),
    );
    state.paperColor = AppState.oldPaper;
    expect(state.inkColor, const Color(0xFF111111));
  });

  testWidgets('passing every quiz completes the course', (tester) async {
    await pumpApp(tester, const Size(1280, 2400));
    final course = state.content.course('lamiyya');
    for (final (li, lesson) in course.lessons.indexed) {
      await tester.pumpWidget(
        AppScope(
          state: state,
          child: MaterialApp(
            home: QuizScreen(
              key: ValueKey(li),
              course: course,
              index: li,
              shuffle: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final (i, q) in lesson.quiz.indexed) {
        await tester.tap(
          find.text(q.options[q.answer], findRichText: true).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
        await tester.tap(
          find.textContaining(
            i < lesson.quiz.length - 1 ? 'Next question' : 'See result',
          ),
        );
        await tester.pumpAndSettle();
      }
      expect(state.isCompleted(lesson.id), isTrue);
    }
    expect(state.isCourseComplete(course), isTrue);
    expect(find.text('Get your certificate'), findsOneWidget);
    await tester.tap(find.text('Get your certificate'));
    await tester.pumpAndSettle();
    expect(find.text('CERTIFICATE OF COMPLETION'), findsOneWidget);
  });
}
