import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/mock_scenario.dart';
import '../providers/course_dependencies.dart';
import '../providers/course_provider.dart';

class MockScenarioMenu extends ConsumerWidget {
  const MockScenarioMenu({super.key});

  static const _labels = {
    MockScenario.success: 'Normal',
    MockScenario.empty: 'Data kosong',
    MockScenario.error: 'Error server',
    MockScenario.offline: 'Tanpa koneksi',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(mockScenarioProvider);

    return PopupMenuButton<MockScenario>(
      icon: const Icon(Icons.bug_report_outlined),
      tooltip: 'Skenario mock (debug)',
      onSelected: (scenario) {
        ref.read(mockScenarioProvider.notifier).set(scenario);
        ref.invalidate(courseListProvider);
        ref.invalidate(courseDetailProvider);
      },
      itemBuilder: (context) => [
        for (final entry in _labels.entries)
          CheckedPopupMenuItem<MockScenario>(
            value: entry.key,
            checked: entry.key == current,
            child: Text(entry.value),
          ),
      ],
    );
  }
}