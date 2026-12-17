import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/arabic.dart';

void openCertificate(BuildContext context, Course course) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => CertificateScreen(course: course)));

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// A certificate of completion for a finished course.
class CertificateScreen extends StatefulWidget {
  const CertificateScreen({super.key, required this.course});

  final Course course;

  @override
  State<CertificateScreen> createState() => _CertificateScreenState();
}

class _CertificateScreenState extends State<CertificateScreen> {
  TextEditingController? _name;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _name ??= TextEditingController(text: AppScope.of(context).learnerName);
  }

  @override
  void dispose() {
    _name?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final course = widget.course;
    final now = DateTime.now();
    final date = '${now.day} ${_months[now.month - 1]} ${now.year}';
    final name = state.learnerName.isEmpty ? 'Your name' : state.learnerName;

    return Scaffold(
      appBar: AppBar(title: const Text('Certificate of completion')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: 'Name on the certificate',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) => state.learnerName = v,
                  ),
                  const SizedBox(height: 20),
                  if (!state.isCourseComplete(course))
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'Finish every lesson quiz in this course to earn the certificate. '
                        'This is a preview.',
                        style: TextStyle(color: AppColors.coral),
                      ),
                    ),
                  AspectRatio(
                    aspectRatio: 1.414,
                    child: _Certificate(course: course, name: name, date: date),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Certificate extends StatelessWidget {
  const _Certificate({
    required this.course,
    required this.name,
    required this.date,
  });

  final Course course;
  final String name;
  final String date;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final k = box.maxWidth / 760; // scale everything with the width
        return Container(
          padding: EdgeInsets.all(14 * k),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(8 * k),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppState.oldPaper,
              border: Border.all(color: AppColors.gold, width: 3 * k),
            ),
            padding: EdgeInsets.symmetric(horizontal: 40 * k, vertical: 22 * k),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'شَهَادَةُ إِتْمَامٍ',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: kMatnFont,
                    fontSize: 30 * k,
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
                Text(
                  'CERTIFICATE OF COMPLETION',
                  style: TextStyle(
                    fontSize: 15 * k,
                    letterSpacing: 4 * k,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF9A6B12),
                  ),
                ),
                Text(
                  'This is to certify that',
                  style: TextStyle(fontSize: 15 * k, color: AppColors.muted),
                ),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 38 * k,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                Container(height: 2 * k, width: 320 * k, color: AppColors.gold),
                Text(
                  'has completed the course',
                  style: TextStyle(fontSize: 15 * k, color: AppColors.muted),
                ),
                Text(
                  course.titleAr,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: kMatnFont,
                    fontSize: 34 * k,
                    color: AppColors.emerald,
                    fontWeight: FontWeight.w700,
                    height: 1.6,
                  ),
                ),
                Text(
                  '${course.titleEn}  ·  ${course.lessons.length} lessons',
                  style: TextStyle(
                    fontSize: 16 * k,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(date, style: TextStyle(fontSize: 13 * k)),
                    Icon(
                      Icons.workspace_premium,
                      size: 44 * k,
                      color: const Color(0xFFC98A0B),
                    ),
                    Text(
                      'Classical Arabic',
                      style: TextStyle(fontSize: 13 * k),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
