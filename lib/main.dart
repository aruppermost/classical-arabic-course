import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'data/content_repository.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final content = await CourseContent.load();
  final state = await AppState.create(content);
  runApp(ArabicCourseApp(state: state));
}

class ArabicCourseApp extends StatelessWidget {
  const ArabicCourseApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Classical Arabic',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        home: const HomeScreen(),
      ),
    );
  }
}

ThemeData buildTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF1F5E4E), // deep green
    brightness: brightness,
  );
  final light = brightness == Brightness.light;
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: light ? const Color(0xFFF8F4EA) : null,
    cardTheme: CardThemeData(
      elevation: 0,
      color: light ? Colors.white : scheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: light ? const Color(0xFFF8F4EA) : null,
      scrolledUnderElevation: 1,
    ),
  );
}
