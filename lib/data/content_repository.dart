import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Loads all course content from the bundled JSON files.
class CourseContent {
  CourseContent({
    required this.levels,
    required this.sources,
    required this.fonts,
  });

  final List<Level> levels;
  final List<SourceRecord> sources;
  final List<FontCredit> fonts;

  static const _base = 'assets/content';

  static Future<CourseContent> load([AssetBundle? bundle]) async {
    final b = bundle ?? rootBundle;
    Future<Map<String, dynamic>> readJson(String name) async =>
        jsonDecode(await b.loadString('$_base/$name')) as Map<String, dynamic>;

    final index = await readJson('levels.json');
    final levels = <Level>[];
    for (final raw in (index['levels'] as List).cast<Map<String, dynamic>>()) {
      final file = raw['file'] as String?;
      var lessons = <Lesson>[];
      if (file != null) {
        final data = await readJson(file);
        lessons = (data['lessons'] as List)
            .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      levels.add(Level.fromJson(raw, lessons));
    }

    final src = await readJson('sources.json');
    return CourseContent(
      levels: levels,
      sources: (src['sources'] as List)
          .map((e) => SourceRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      fonts: (src['fonts'] as List)
          .map((e) => FontCredit.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
