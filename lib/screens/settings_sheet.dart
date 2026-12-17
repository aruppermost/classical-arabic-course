import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/arabic.dart';

void showSettingsSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 620),
    builder: (_) => const _SettingsSheet(),
  );
}

const _paperPresets = <(String, Color)>[
  ('Old paper', AppState.oldPaper),
  ('White', Color(0xFFFFFFFF)),
  ('Cream', Color(0xFFFBF5E6)),
  ('Sepia', Color(0xFFEAD9B8)),
  ('Mint', Color(0xFFE3F1EA)),
  ('Grey', Color(0xFF3A3D44)),
  ('Night', Color(0xFF15171C)),
];

const _inkPresets = <(String, Color)>[
  ('Black', Color(0xFF111111)),
  ('Brown', Color(0xFF3B2416)),
  ('Navy', Color(0xFF14254A)),
  ('Green', Color(0xFF0D4A3A)),
  ('Cream', Color(0xFFF3EDE4)),
  ('White', Color(0xFFFFFFFF)),
];

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final paper = state.paperColor;
    final hsl = HSLColor.fromColor(paper);
    final chosenInk = state.customInk;
    final inkIgnored = chosenInk != null && chosenInk != state.inkColor;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Reading settings', style: text.titleLarge),
            const SizedBox(height: 14),
            // Live preview
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: paper,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.line),
              ),
              child: ArabicText(
                'الْحَمْدُ لِلَّهِ لَا أَبْغِي بِهِ بَدَلَا',
                matn: true,
                size: 26,
                align: TextAlign.center,
                color: state.inkColor,
              ),
            ),
            const SizedBox(height: 18),
            Text('Page colour', style: text.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (name, c) in _paperPresets)
                  _Swatch(
                    name: name,
                    color: c,
                    selected: c.toARGB32() == paper.toARGB32(),
                    onTap: () => state.paperColor = c,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Custom page colour', style: text.labelLarge),
            _HueLightness(
              hsl: hsl,
              onChanged: (c) => state.paperColor = c.toColor(),
            ),
            const SizedBox(height: 12),
            Text('Text colour', style: text.titleSmall),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _Swatch(
                  name: 'Auto',
                  color: state.paperIsDark
                      ? const Color(0xFFF3EDE4)
                      : const Color(0xFF231A14),
                  icon: Icons.auto_awesome,
                  selected: chosenInk == null,
                  onTap: () => state.customInk = null,
                ),
                for (final (name, c) in _inkPresets)
                  _Swatch(
                    name: name,
                    color: c,
                    selected: chosenInk?.toARGB32() == c.toARGB32(),
                    onTap: () => state.customInk = c,
                  ),
              ],
            ),
            if (inkIgnored)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'That text colour is too faint on this page, so a darker '
                  'or lighter one is used to keep the text easy to read.',
                  style: text.bodySmall?.copyWith(color: AppColors.coral),
                ),
              ),
            const SizedBox(height: 18),
            Row(
              children: [
                Text('Text size', style: text.titleSmall),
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
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final dark = color.computeLuminance() < 0.4;
    return Tooltip(
      message: name,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.coral : AppColors.line,
                  width: selected ? 3 : 1,
                ),
              ),
              child: Icon(
                selected ? Icons.check : icon,
                size: 20,
                color: dark ? Colors.white : AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(name, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// A simple colour picker: a hue rainbow and a light-to-dark slider.
class _HueLightness extends StatelessWidget {
  const _HueLightness({required this.hsl, required this.onChanged});

  final HSLColor hsl;
  final ValueChanged<HSLColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final sat = hsl.saturation < .15 ? .45 : hsl.saturation;
    Widget track(List<Color> colors, double value, ValueChanged<double> f) =>
        SizedBox(
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 14,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(colors: colors),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: Colors.white,
                  overlayColor: Colors.black12,
                ),
                child: Slider(value: value, onChanged: f),
              ),
            ],
          ),
        );
    return Column(
      children: [
        track(
          [
            for (var h = 0; h <= 360; h += 60)
              HSLColor.fromAHSL(1, h.toDouble(), sat, .8).toColor(),
          ],
          hsl.hue / 360,
          (v) => onChanged(hsl.withHue(v * 360).withSaturation(sat)),
        ),
        track(
          [
            HSLColor.fromAHSL(1, hsl.hue, sat, .08).toColor(),
            HSLColor.fromAHSL(1, hsl.hue, sat, .5).toColor(),
            HSLColor.fromAHSL(1, hsl.hue, sat, .97).toColor(),
          ],
          hsl.lightness,
          (v) => onChanged(
            hsl.withLightness(v.clamp(.05, .98)).withSaturation(sat),
          ),
        ),
      ],
    );
  }
}
