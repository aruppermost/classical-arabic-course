import 'package:arabic_course/data/content_repository.dart';
import 'package:arabic_course/widgets/arabic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all content files load and are consistent', () async {
    final content = await CourseContent.load();
    expect(content.levels.map((l) => l.number), [0, 1, 2, 3, 4, 5]);
    final level1 = content.levels.firstWhere((l) => l.number == 1);
    expect(level1.lessons, isNotEmpty);

    final ids = <String>{};
    for (final level in content.levels) {
      for (final lesson in level.lessons) {
        expect(ids.add(lesson.id), isTrue, reason: 'duplicate ${lesson.id}');
        expect(lesson.matn, isNotEmpty, reason: lesson.id);
        for (final q in lesson.quiz) {
          expect(q.options.length, greaterThanOrEqualTo(2), reason: q.prompt);
          expect(
            q.answer,
            inInclusiveRange(0, q.options.length - 1),
            reason: q.prompt,
          );
        }
      }
    }
    expect(content.sources, isNotEmpty);
  });

  test('stripHarakat removes vowel marks only', () {
    expect(stripHarakat('الْكَلَامُ'), 'الكلام');
    expect(stripHarakat('زَيْدٌ'), 'زيد');
    expect(stripHarakat('رُبَّ'), 'رب');
    expect(stripHarakat('Hello'), 'Hello');
  });
}
