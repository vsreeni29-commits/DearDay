import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/backup_rules.dart';
import '../core/day_time.dart';
import '../core/settings.dart';
import '../food/state.dart' show shelfProvider;
import '../food/ui/recipes_panel.dart';
import 'controls.dart';
import 'state.dart';

const appVersion = '1.0.0';

String _fileName(DateTime now) {
  final d = Day.of(now);
  return 'Dear Day ${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.dayOfMonth}'.padLeft(2, '0')}.${Backups.extension}';
}

/// Lets the owner choose where to keep the backup file.
Future<void> saveBackup(BuildContext context, WidgetRef ref) => _guard(context, () async {
  final backups = ref.read(platformProvider).backups!;
  final to = await FilePicker.saveFile(fileName: _fileName(ref.read(clockProvider)), bytes: await backups.export());
  if (to == null) return;
  await backups.saved();
  if (context.mounted) say(context, 'Backup saved. Keep a copy somewhere other than this device.');
});

Future<void> _shareBackup(BuildContext context, WidgetRef ref) => _guard(context, () async {
  final backups = ref.read(platformProvider).backups!;
  final name = _fileName(ref.read(clockProvider));
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(await backups.export(), name: name, mimeType: 'application/octet-stream')],
      fileNameOverrides: [name],
    ),
  );
  if (result.status == ShareResultStatus.success) await backups.saved();
});

Future<void> _bringBack(BuildContext context, WidgetRef ref) => _guard(context, () async {
  final backups = ref.read(platformProvider).backups!;
  final file = await FilePicker.pickFile();
  if (file == null) return;
  final Uint8List bytes = await file.readAsBytes();
  final checked = await backups.check(bytes);
  if (!context.mounted) return;
  String count(int n, String one, String many) => '$n ${n == 1 ? one : many}';
  final yes = await askChoice(
    context,
    title: 'Replace everything on this device?',
    body:
        'The backup is from ${Day.of(checked.created).label} ${checked.created.year}, ${clock(checked.created.hour * 60 + checked.created.minute)}. '
        'It has ${count(checked.activities, 'single activity', 'single activities')}, ${count(checked.routines, 'routine', 'routines')}, '
        '${count(checked.tasks, 'task', 'tasks')}, ${count(checked.reflections, 'reflection', 'reflections')}, '
        '${count(checked.money, 'money entry', 'money entries')}, ${count(checked.goals, 'goal or loan', 'goals and loans')} '
        'and ${count(checked.food, 'food entry', 'food entries')}.\n\n'
        'What is on this device now is removed. The app keeps one safety copy of it, so you can undo this in Settings.',
    answers: {true: 'Replace everything'},
  );
  if (yes != true) return;
  await backups.replaceWith(checked);
  if (context.mounted) say(context, 'Your backup is back.');
});

Future<void> _undo(BuildContext context, WidgetRef ref) => _guard(context, () async {
  final yes = await askChoice(
    context,
    title: 'Undo the last import?',
    body: 'This brings back what was on this device before it. What is here now becomes the safety copy.',
    answers: {true: 'Undo the import'},
  );
  if (yes != true) return;
  await ref.read(platformProvider).backups!.undo();
  if (context.mounted) say(context, 'Your earlier entries are back.');
});

Future<void> _guard(BuildContext context, Future<void> Function() work) async {
  try {
    await work();
  } on BackupProblem catch (e) {
    if (context.mounted) say(context, e.message);
  } catch (_) {
    if (context.mounted) say(context, 'That did not work. Nothing was changed. Try another folder or file.');
  }
}

Future<void> openSettings(BuildContext context) => openPanel<void>(context, const SettingsPage());

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final parts = ref.watch(partsProvider), platform = ref.watch(platformProvider);
    final last = DateTime.tryParse(ref.watch(settingsProvider).value?[SettingsStore.lastBackup] ?? '');
    const gap = SizedBox(height: 10);
    return Panel(
      title: 'Settings',
      children: [
        const FieldLabel('Your day'),
        Text('Choose when each part of the day starts. Your activities keep their own times.', style: text.bodySmall),
        gap,
        for (final p in DayPart.values) ...[
          FieldButton(
            key: ValueKey('starts-${p.name}'),
            label: '${p.label} starts',
            value: clock(parts.startOf(p)),
            icon: Icons.schedule_rounded,
            onTap: () async {
              final t = await pickTime(context, parts.startOf(p), help: '${p.label} starts at');
              if (t == null) return;
              final next = parts.withStart(p, t);
              if (next.problem case final problem?) {
                if (context.mounted) say(context, problem);
              } else {
                await ref.read(settingsStore).saveParts(next);
              }
            },
          ),
          gap,
        ],
        if (parts != DayParts.standard)
          TextButton(onPressed: () => ref.read(settingsStore).saveParts(DayParts.standard), child: const Text('Use the standard times')),
        const FieldLabel('Backup'),
        if (platform.backups == null)
          Text('Backups work in the installed app. This preview only shows sample entries.', style: text.bodyMedium)
        else ...[
          Text(
            last == null
                ? 'No backup yet. Your entries are only on this device.'
                : 'Last backup: ${Day.of(last).label} ${last.year}, ${clock(last.hour * 60 + last.minute)}.',
            style: text.bodyMedium,
          ),
          gap,
          FilledButton.icon(
            key: const ValueKey('save-backup'),
            onPressed: () => saveBackup(context, ref),
            icon: const Icon(Icons.save_alt_rounded),
            label: const Text('Save a backup'),
          ),
          gap,
          OutlinedButton.icon(
            onPressed: () => _shareBackup(context, ref),
            icon: const Icon(Icons.share_rounded),
            label: const Text('Share a backup'),
          ),
          gap,
          OutlinedButton.icon(
            key: const ValueKey('import-backup'),
            onPressed: () => _bringBack(context, ref),
            icon: const Icon(Icons.settings_backup_restore_rounded),
            label: const Text('Bring back a backup'),
          ),
          if (platform.backups!.canUndo) ...[
            gap,
            TextButton.icon(
              onPressed: () => _undo(context, ref),
              icon: const Icon(Icons.undo_rounded),
              label: const Text('Undo the last import'),
            ),
          ],
          gap,
          Text(
            'A backup is one file with everything in it. It is not locked, so anyone who has the file can read it.',
            style: text.bodySmall,
          ),
        ],
        if (platform.reminders.available) ...[const FieldLabel('Reminders'), const _ReminderState()],
        const FieldLabel('Food'),
        Text(switch (ref.watch(shelfProvider).value?.recipes ?? 0) {
          0 => 'No Indian recipes yet.',
          1 => 'One Indian recipe is on this device.',
          final n => '$n Indian recipes are on this device.',
        }, style: text.bodyMedium),
        gap,
        OutlinedButton.icon(
          key: const ValueKey('settings-recipes'),
          onPressed: () => openRecipes(context),
          icon: const Icon(Icons.menu_book_rounded),
          label: const Text('Indian recipes'),
        ),
        const FieldLabel('About'),
        Text('Dear Day $appVersion. Everything you enter stays on this device. The app does not use the internet.', style: text.bodyMedium),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 10)),
            onPressed: () => showLicensePage(context: context, applicationName: 'Dear Day', applicationVersion: appVersion),
            child: const Text('Licences'),
          ),
        ),
      ],
    );
  }
}

class _ReminderState extends ConsumerStatefulWidget {
  const _ReminderState();
  @override
  ConsumerState<_ReminderState> createState() => _ReminderStateState();
}

class _ReminderStateState extends ConsumerState<_ReminderState> {
  bool? allowed;

  @override
  void initState() {
    super.initState();
    _look();
  }

  Future<void> _look() async {
    final now = await ref.read(platformProvider).reminders.allowed();
    if (mounted) setState(() => allowed = now);
  }

  @override
  Widget build(BuildContext context) => switch (allowed) {
    null => const SizedBox.shrink(),
    true => const Text('Reminders can show on this device. Turn one on in any activity.'),
    false => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('This device does not let Dear Day show reminders yet.'),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () async {
            final ok = await ref.read(platformProvider).reminders.ask();
            await _look();
            if (!ok && context.mounted) say(context, 'Allow notifications for Dear Day in the device settings.');
          },
          child: const Text('Allow reminders'),
        ),
      ],
    ),
  };
}
