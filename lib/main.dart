import 'package:material_ui/material_ui.dart';

import 'data/app_state.dart';
import 'data/content_repository.dart';
import 'screens/catalog_screen.dart';
import 'theme/app_theme.dart';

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
        home: const CatalogScreen(),
      ),
    );
  }
}
