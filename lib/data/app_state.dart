import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content_repository.dart';

/// Reading settings and the learner's progress, saved on the device.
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

  /// Share of correct answers needed to count a lesson as complete.
  static const passMark = 0.75;

  final SharedPreferences _prefs;
  final CourseContent content;

  double _textScale;
  bool _showHarakat;
  bool _showTranslation;
  final Set<String> _completed;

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

  Future<void> resetProgress() async {
    for (final key in _prefs.getKeys().where((k) => k.startsWith('best_'))) {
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
