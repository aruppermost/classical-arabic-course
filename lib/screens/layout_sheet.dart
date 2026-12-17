import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';

void showLayoutSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => const _LayoutSheet(),
  );
}

class _LayoutSheet extends StatelessWidget {
  const _LayoutSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final order = state.panelOrder;
    final hidden = state.hiddenPanels;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Arrange the lesson', style: text.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Drag the handles to change the order. Switch a panel off to hide it.',
              style: text.bodyMedium,
            ),
            const SizedBox(height: 10),
            ReorderableListView(
              shrinkWrap: true,
              buildDefaultDragHandles: false,
              onReorderItem: (from, to) {
                final o = [...order];
                o.insert(to, o.removeAt(from));
                state.panelOrder = o;
              },
              children: [
                for (final (i, p) in order.indexed)
                  Card(
                    key: ValueKey(p),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: ReorderableDragStartListener(
                        index: i,
                        child: const MouseRegion(
                          cursor: SystemMouseCursors.grab,
                          child: Icon(Icons.drag_indicator),
                        ),
                      ),
                      title: Text(AppState.panelNames[p]!),
                      trailing: Switch(
                        value: !hidden.contains(p),
                        onChanged: (v) => state.setPanelVisible(p, v),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Course content sidebar (wide screens)',
              style: text.titleSmall,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show the sidebar'),
              value: state.sidebarVisible,
              onChanged: (v) => state.sidebarVisible = v,
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  label: Text('Left'),
                  icon: Icon(Icons.align_horizontal_left),
                ),
                ButtonSegment(
                  value: true,
                  label: Text('Right'),
                  icon: Icon(Icons.align_horizontal_right),
                ),
              ],
              selected: {state.sidebarOnRight},
              onSelectionChanged: (s) => state.sidebarOnRight = s.first,
            ),
            const SizedBox(height: 6),
            Text(
              'Tip: drag the line between the sidebar and the lesson to resize it.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset layout'),
                onPressed: state.resetLayout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
