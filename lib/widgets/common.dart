import 'package:material_ui/material_ui.dart';

/// Centres content and caps its width so it reads well on a wide PC window.
class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.maxWidth = 860,
    this.padding = const EdgeInsets.symmetric(vertical: 20),
  });

  final List<Widget> children;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: padding,
      children: [
        for (final child in children) Bounded(maxWidth: maxWidth, child: child),
      ],
    );
  }
}

/// Full-width child, capped at [maxWidth] and centred, with side gutters.
class Bounded extends StatelessWidget {
  const Bounded({super.key, required this.child, this.maxWidth = 1180});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.en, {super.key, this.icon, this.trailing});

  final String en;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 22, color: scheme.primary),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(en, style: Theme.of(context).textTheme.titleLarge),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// A thin progress bar with a percentage label.
class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.value, this.light = false});

  final double value;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final pct = (value * 100).round();
    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: light ? Colors.white24 : null,
            color: light ? const Color(0xFF5BE0B3) : null,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$pct%',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: light ? Colors.white : null,
          ),
        ),
      ],
    );
  }
}
