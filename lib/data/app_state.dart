import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content_repository.dart';
import 'models.dart';

/// Reading settings, layout and the learner's progress, saved on the device.
///
/// Everything is stored as simple key/value pairs (lesson ids, scores,
/// colours), so it can later be synced to an online account by copying
/// these keys, without changing the screens.
class AppState extends ChangeNotifier {
  AppState._(this._prefs, this.content)
    : _textScale = _prefs.getDouble(_kTextScale) ?? 1.0,
      _showHarakat = _prefs.getBool(_kHarakat) ?? true,
      _showTranslation = _prefs.getBool(_kTranslation) ?? true,
      _completed = (_prefs.getStringList(_kCompleted) ?? const []).toSet();

  static Future<AppState> create(CourseContent content) async =>
      AppState._(await SharedPreferences.getInstance(), content);

  static const _kTextScale = 'textScale';
  static const _kHarakat = 'showHarakat';
  static const _kTranslation = 'showTranslation';
  static const _kCompleted = 'completedLessons';
  static String _kBest(String lessonId) => 'best_$lessonId';
  static String _kLast(String courseId) => 'last_$courseId';
  static const _kName = 'learnerName';
  static const _kLastCourse = 'lastCourse';
  static const _kPaper = 'paperColor';
  static const _kInk = 'inkColor';
  static const _kPanels = 'panelOrder';
  static const _kHidden = 'hiddenPanels';
  static const _kSidebarW = 'sidebarWidth';
  static const _kSidebarOn = 'sidebarVisible';
  static const _kSidebarRight = 'sidebarOnRight';

  /// Lesson panels the learner can reorder or hide.
  static const allPanels = ['matn', 'explanation', 'terms', 'examples'];
  static const panelNames = {
    'matn': 'The text (matn)',
    'explanation': 'Explanation',
    'terms': 'Key terms',
    'examples': 'Examples',
  };

  /// Warm, slightly pink old paper, like traditional Arabic books.
  static const oldPaper = Color(0xFFF5E6DA);

  /// Share of correct answers needed to count a lesson as complete.
  static const passMark = 0.75;

  final SharedPreferences _prefs;
  final CourseContent content;

  double _textScale;
  bool _showHarakat;
  bool _showTranslation;
  final Set<String> _completed;

  // ---- Reading colours ----

  Color get paperColor => Color(_prefs.getInt(_kPaper) ?? oldPaper.toARGB32());
  set paperColor(Color c) {
    _prefs.setInt(_kPaper, c.toARGB32());
    notifyListeners();
  }

  /// The chosen text colour, or null to pick one automatically.
  Color? get customInk {
    final v = _prefs.getInt(_kInk);
    return v == null ? null : Color(v);
  }

  set customInk(Color? c) {
    c == null ? _prefs.remove(_kInk) : _prefs.setInt(_kInk, c.toARGB32());
    notifyListeners();
  }

  /// Text colour for the reading page: the chosen one if it is readable on
  /// the paper, otherwise near-black or near-white for contrast.
  Color get inkColor {
    final auto = paperColor.computeLuminance() > 0.4
        ? const Color(0xFF231A14)
        : const Color(0xFFF3EDE4);
    final c = customInk;
    if (c == null) return auto;
    return contrastRatio(c, paperColor) >= 4.5 ? c : auto;
  }

  bool get paperIsDark => paperColor.computeLuminance() < 0.4;

  static double contrastRatio(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  // ---- Lesson layout ----

  List<String> get panelOrder {
    final saved = _prefs.getStringList(_kPanels) ?? const [];
    return [
      ...saved.where(allPanels.contains),
      ...allPanels.where((p) => !saved.contains(p)),
    ];
  }

  set panelOrder(List<String> order) {
    _prefs.setStringList(_kPanels, order);
    notifyListeners();
  }

  Set<String> get hiddenPanels =>
      (_prefs.getStringList(_kHidden) ?? const []).toSet();

  void setPanelVisible(String panel, bool visible) {
    final h = hiddenPanels;
    visible ? h.remove(panel) : h.add(panel);
    _prefs.setStringList(_kHidden, h.toList());
    notifyListeners();
  }

  double get sidebarWidth => _prefs.getDouble(_kSidebarW) ?? 320;
  set sidebarWidth(double v) {
    _prefs.setDouble(_kSidebarW, v.clamp(240, 520));
    notifyListeners();
  }

  bool get sidebarVisible => _prefs.getBool(_kSidebarOn) ?? true;
  set sidebarVisible(bool v) {
    _prefs.setBool(_kSidebarOn, v);
    notifyListeners();
  }

  bool get sidebarOnRight => _prefs.getBool(_kSidebarRight) ?? false;
  set sidebarOnRight(bool v) {
    _prefs.setBool(_kSidebarRight, v);
    notifyListeners();
  }

  void resetLayout() {
    for (final k in [
      _kPanels,
      _kHidden,
      _kSidebarW,
      _kSidebarOn,
      _kSidebarRight,
    ]) {
      _prefs.remove(k);
    }
    notifyListeners();
  }

  double get textScale => _textScale;
  bool get showHarakat => _showHarakat;
  bool get showTranslation => _showTranslation;

  set textScale(double v) {
    _textScale = v.clamp(0.8, 1.8);
    _prefs.setDouble(_kTextScale, _textScale);
    notifyListeners();
  }

  set showHarakat(bool v) {
    _showHarakat = v;
    _prefs.setBool(_kHarakat, v);
    notifyListeners();
  }

  set showTranslation(bool v) {
    _showTranslation = v;
    _prefs.setBool(_kTranslation, v);
    notifyListeners();
  }

  bool isCompleted(String lessonId) => _completed.contains(lessonId);

  int completedCount(Iterable<String> lessonIds) =>
      lessonIds.where(_completed.contains).length;

  int? bestScore(String lessonId) => _prefs.getInt(_kBest(lessonId));

  /// Records a quiz result. Returns true if the lesson is now complete.
  bool recordQuiz(String lessonId, int correct, int total) {
    final best = bestScore(lessonId);
    if (best == null || correct > best) {
      _prefs.setInt(_kBest(lessonId), correct);
    }
    final passed = total > 0 && correct / total >= passMark;
    if (passed && _completed.add(lessonId)) {
      _prefs.setStringList(_kCompleted, _completed.toList());
    }
    notifyListeners();
    return passed;
  }

  /// Share of a course's lessons that are complete, from 0 to 1.
  double courseProgress(Course course) => course.lessons.isEmpty
      ? 0
      : completedCount(course.lessons.map((l) => l.id)) / course.lessons.length;

  bool isCourseComplete(Course course) =>
      course.isAvailable && courseProgress(course) == 1;

  bool hasStarted(Course course) =>
      _prefs.getString(_kLast(course.id)) != null ||
      completedCount(course.lessons.map((l) => l.id)) > 0;

  /// Index of the lesson to resume: the last one opened, or the first
  /// lesson not yet complete.
  int resumeIndex(Course course) {
    final last = _prefs.getString(_kLast(course.id));
    final i = course.lessons.indexWhere((l) => l.id == last);
    if (i >= 0) return i;
    final next = course.lessons.indexWhere((l) => !isCompleted(l.id));
    return next < 0 ? 0 : next;
  }

  void openedLesson(Course course, Lesson lesson) {
    _prefs.setString(_kLast(course.id), lesson.id);
    _prefs.setString(_kLastCourse, course.id);
    // Called while a screen is being built, so tell listeners afterwards.
    Future.microtask(notifyListeners);
  }

  /// Where the learner had scrolled to in a lesson.
  double scrollOffset(String lessonId) =>
      _prefs.getDouble('scroll_$lessonId') ?? 0;
  void saveScrollOffset(String lessonId, double offset) =>
      _prefs.setDouble('scroll_$lessonId', offset);

  /// The course most recently worked on, for "Continue where you left off".
  Course? get continueCourse {
    final lastId = _prefs.getString(_kLastCourse);
    final candidates = [
      ...content.courses.where((c) => c.id == lastId),
      ...content.courses.where((c) => c.id != lastId),
    ].where((c) => c.isAvailable && hasStarted(c));
    return candidates.isEmpty ? null : candidates.first;
  }

  String get learnerName => _prefs.getString(_kName) ?? '';
  set learnerName(String v) {
    _prefs.setString(_kName, v.trim());
    notifyListeners();
  }

  Future<void> resetProgress() async {
    for (final key in _prefs.getKeys().where(
      (k) =>
          k.startsWith('best_') ||
          k.startsWith('last') ||
          k.startsWith('scroll_'),
    )) {
      await _prefs.remove(key);
    }
    _completed.clear();
    await _prefs.remove(_kCompleted);
    notifyListeners();
  }
}

/// Makes [AppState] available to every screen.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
