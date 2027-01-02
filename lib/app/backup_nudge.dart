import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/backup_rules.dart';
import '../core/settings.dart';
import '../food/state.dart';
import '../money/state.dart';
import '../reflect/state.dart';
import '../theme/sky.dart';
import '../time/state.dart';
import 'settings_page.dart';
import 'state.dart';

/// Reminds about a backup when the last one is a week old.
class BackupNudge extends ConsumerWidget {
  const BackupNudge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final values = ref.watch(settingsProvider).value, data = ref.watch(shownSchedule)?.data;
    if (values == null || data == null || ref.watch(platformProvider).backups == null) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
    final last = DateTime.tryParse(values[SettingsStore.lastBackup] ?? '');
    final due = backupDue(
      now: ref.watch(clockProvider),
      lastBackup: last,
      firstOpened: DateTime.tryParse(values[SettingsStore.firstOpened] ?? ''),
      hasEntries:
          data.oneOffs.isNotEmpty ||
          data.routines.isNotEmpty ||
          (ref.watch(anyTasks).value ?? false) ||
          (ref.watch(anyReflections).value ?? false) ||
          (ref.watch(anyMoney).value ?? false) ||
          (ref.watch(anyFood).value ?? false),
    );
    if (!due || values[SettingsStore.backupLater] == '${today.number}') return const SizedBox.shrink();
    final sky = SkyScope.of(context);
    return Container(
      color: sky.gold,
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              last == null
                  ? 'You have not saved a backup yet. If this device is lost, your entries are lost too.'
                  : 'Your last backup is more than $backupReminderDays days old.',
              style: anek(17, weight: 600, color: sky.goldInk, height: 1.25),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              TextButton(
                onPressed: () => saveBackup(context, ref),
                child: Text('Back up', style: anek(18, weight: 750, color: sky.goldInk)),
              ),
              TextButton(
                onPressed: () => ref.read(settingsStore).write({SettingsStore.backupLater: '${today.number}'}),
                child: Text('Later', style: anek(18, weight: 600, color: sky.goldInk)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
