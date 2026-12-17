import 'package:arabic_course/data/content_repository.dart';
import 'package:arabic_course/widgets/arabic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('all content files load and are consistent', () async {
    final content = await CourseContent.load();
    // Catalogue order is the learning path for a newcomer.
    expect(content.courses.map((c) => c.id), [
      'foundations',
      'ajurrumiyya',
      'mutammimat',
      'lamiyya',
      'qatr',
      'shudhur',
      'alfiyya',
    ]);
    expect(content.courses.map((c) => c.stage).toSet(), {
      'Beginner',
      'Intermediate',
      'Advanced',
    });
    expect(content.course('lamiyya').lessons, isNotEmpty);
    expect(content.course('ajurrumiyya').lessons, hasLength(5));

    final ids = <String>{};
    for (final course in content.courses) {
      expect(course.colors, hasLength(2), reason: course.id);
      for (final lesson in course.lessons) {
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
    // Every verse of the Lamiyya has both halves and ends in the rhyme lam.
    for (final lesson in content.course('lamiyya').lessons) {
      for (final line in lesson.matn) {
        expect(line.isVerse, isTrue, reason: line.ar);
        expect(
          stripHarakat(line.ar2!).endsWith('لا'),
          isTrue,
          reason: line.ar2,
        );
      }
    }
    expect(
      content.sources.map((s) => s.titleEn),
      containsAll(['Lāmiyyat al-Afʿāl', 'Al-Muqaddima al-Ajurrumiyya']),
    );
  });

  test('stripHarakat removes vowel marks only', () {
    expect(stripHarakat('الْكَلَامُ'), 'الكلام');
    expect(stripHarakat('زَيْدٌ'), 'زيد');
    expect(stripHarakat('رُبَّ'), 'رب');
    expect(stripHarakat('Hello'), 'Hello');
  });
}
