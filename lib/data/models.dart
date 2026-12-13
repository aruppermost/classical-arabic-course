/// Data classes for course content. Content lives in JSON files under
/// assets/content/, so lessons can be added without changing code.
library;

class Level {
  Level({
    required this.id,
    required this.number,
    required this.titleAr,
    required this.titleEn,
    required this.descriptionEn,
    required this.lessons,
  });

  final String id;
  final int number;
  final String titleAr;
  final String titleEn;
  final String descriptionEn;
  final List<Lesson> lessons;

  bool get isAvailable => lessons.isNotEmpty;

  factory Level.fromJson(Map<String, dynamic> json, List<Lesson> lessons) =>
      Level(
        id: json['id'] as String,
        number: json['number'] as int,
        titleAr: json['titleAr'] as String,
        titleEn: json['titleEn'] as String,
        descriptionEn: json['descriptionEn'] as String? ?? '',
        lessons: lessons,
      );
}

class MatnLine {
  MatnLine({required this.ar, required this.en, this.isHeading = false});
  final String ar;
  final String en;
  final bool isHeading;

  factory MatnLine.fromJson(Map<String, dynamic> json) => MatnLine(
    ar: json['ar'] as String,
    en: json['en'] as String? ?? '',
    isHeading: json['heading'] as bool? ?? false,
  );
}

class Term {
  Term({required this.ar, required this.en});
  final String ar;
  final String en;

  factory Term.fromJson(Map<String, dynamic> json) =>
      Term(ar: json['ar'] as String, en: json['en'] as String);
}

class Example {
  Example({required this.ar, required this.en, this.note = ''});
  final String ar;
  final String en;
  final String note;

  factory Example.fromJson(Map<String, dynamic> json) => Example(
    ar: json['ar'] as String,
    en: json['en'] as String? ?? '',
    note: json['note'] as String? ?? '',
  );
}

class QuizQuestion {
  QuizQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
    this.arabic,
    this.explanation = '',
  });

  final String prompt;

  /// Optional Arabic phrase shown large under the prompt.
  final String? arabic;
  final List<String> options;

  /// Index into [options] of the correct choice.
  final int answer;
  final String explanation;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    prompt: json['prompt'] as String,
    arabic: json['arabic'] as String?,
    options: (json['options'] as List).cast<String>(),
    answer: json['answer'] as int,
    explanation: json['explanation'] as String? ?? '',
  );
}

class Lesson {
  Lesson({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.matn,
    required this.explanation,
    required this.terms,
    required this.examples,
    required this.quiz,
  });

  final String id;
  final String titleAr;
  final String titleEn;
  final List<MatnLine> matn;
  final List<String> explanation;
  final List<Term> terms;
  final List<Example> examples;
  final List<QuizQuestion> quiz;

  factory Lesson.fromJson(Map<String, dynamic> json) => Lesson(
    id: json['id'] as String,
    titleAr: json['titleAr'] as String,
    titleEn: json['titleEn'] as String,
    matn: _list(json['matn'], MatnLine.fromJson),
    explanation: (json['explanation'] as List? ?? const []).cast<String>(),
    terms: _list(json['terms'], Term.fromJson),
    examples: _list(json['examples'], Example.fromJson),
    quiz: _list(json['quiz'], QuizQuestion.fromJson),
  );
}

List<T> _list<T>(Object? raw, T Function(Map<String, dynamic>) fromJson) =>
    (raw as List? ?? const [])
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList();

class SourceRecord {
  SourceRecord({
    required this.titleAr,
    required this.titleEn,
    required this.author,
    required this.status,
    required this.whatWeUse,
    required this.whatWeDoNotUse,
  });

  final String titleAr;
  final String titleEn;
  final String author;
  final String status;
  final String whatWeUse;
  final String whatWeDoNotUse;

  factory SourceRecord.fromJson(Map<String, dynamic> json) => SourceRecord(
    titleAr: json['titleAr'] as String,
    titleEn: json['titleEn'] as String,
    author: json['author'] as String,
    status: json['status'] as String,
    whatWeUse: json['whatWeUse'] as String,
    whatWeDoNotUse: json['whatWeDoNotUse'] as String,
  );
}

class FontCredit {
  FontCredit({
    required this.name,
    required this.use,
    required this.license,
    required this.copyright,
  });

  final String name;
  final String use;
  final String license;
  final String copyright;

  factory FontCredit.fromJson(Map<String, dynamic> json) => FontCredit(
    name: json['name'] as String,
    use: json['use'] as String,
    license: json['license'] as String,
    copyright: json['copyright'] as String,
  );
}
