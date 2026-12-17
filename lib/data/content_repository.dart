import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Loads all course content from the bundled JSON files.
class CourseContent {
  CourseContent({
    required this.courses,
    required this.sources,
    required this.fonts,
  });

  Course course(String id) => courses.firstWhere((c) => c.id == id);

  final List<Course> courses;
  final List<SourceRecord> sources;
  final List<FontCredit> fonts;

  static const _base = 'assets/content';

  static Future<CourseContent> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<Map<String, dynamic>> readJson(String name) async =>
        jsonDecode(await b.loadString('$_base/$name')) as Map<String, dynamic>;

    final index = await readJson('courses.json');
    final courses = <Course>[];
    for (final raw in (index['courses'] as List).cast<Map<String, dynamic>>()) {
      final file = raw['file'] as String?;
      var sections = <CourseSection>[];
      if (file != null) {
        final data = await readJson(file);
        sections = (data['sections'] as List)
            .map((e) => CourseSection.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      courses.add(Course.fromJson(raw, sections));
    }

    final src = await readJson('sources.json');
    return CourseContent(
      courses: courses,
      sources: (src['sources'] as List)
          .map((e) => SourceRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      fonts: (src['fonts'] as List)
          .map((e) => FontCredit.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
