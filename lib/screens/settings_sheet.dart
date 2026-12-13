import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../widgets/arabic.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => const _SettingsSheet(),
  );
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reading settings',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          const ArabicText(
            'الْكَلَامُ هُوَ اللَّفْظُ الْمُرَكَّبُ',
            matn: true,
            size: 26,
            align: TextAlign.center,
          ),
          Row(
            children: [
              const Text('Text size'),
              Expanded(
                child: Slider(
                  value: state.textScale,
                  min: 0.8,
                  max: 1.8,
                  divisions: 10,
                  label: '${(state.textScale * 100).round()}%',
                  onChanged: (v) => state.textScale = v,
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show harakat (vowel marks)'),
            subtitle: const Text(
              'Turn off to practise reading unvowelled text',
            ),
            value: state.showHarakat,
            onChanged: (v) => state.showHarakat = v,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show English translation of the text'),
            value: state.showTranslation,
            onChanged: (v) => state.showTranslation = v,
          ),
        ],
      ),
    );
  }
}
