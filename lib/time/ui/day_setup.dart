import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../rules/plan.dart';
import '../state.dart';

/// How this day is planned. Every change shows in the plan at once.
class DaySetup extends ConsumerWidget {
  const DaySetup({super.key, required this.plan});
  final DayPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), p = plan.setup;
    void save({int? pause, bool? around, bool? fill}) => ref
        .read(timeStore)
        .setUp(plan.day, PlanDay(start: p.start, pause: pause ?? p.pause, around: around ?? p.around, fill: fill ?? p.fill));
    Widget choice(String key, String title, String below, bool value, ValueChanged<bool> onChanged) => SwitchListTile(
      key: ValueKey(key),
      value: value,
      onChanged: onChanged,
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      minVerticalPadding: 2,
      visualDensity: const VisualDensity(vertical: -2),
      title: Text(title, style: anek(18, weight: 650, color: s.ink)),
      subtitle: Text(below, style: anek(16, color: s.soft)),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 18,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.textScalerOf(context).scale(178)),
                child: FieldButton(
                  key: const ValueKey('plan-start'),
                  label: 'Starts',
                  value: clock(plan.start),
                  icon: Icons.schedule_rounded,
                  onTap: () async {
                    final store = ref.read(timeStore), t = await pickTime(context, plan.start, help: 'Start with the first task at');
                    if (t != null) await store.arrange(plan.startingAt(plan.minute(t)).after);
                  },
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text('Minutes of break between tasks', style: anek(16, color: s.soft)),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in const [0, 5, 10, 15])
                        PillChoice(
                          key: ValueKey('pause-$m'),
                          label: m == 0 ? 'None' : '$m',
                          semanticLabel: m == 0 ? 'No break between tasks' : '$m minutes between tasks',
                          selected: p.pause == m,
                          onTap: () => save(pause: m),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          choice(
            'plan-around',
            'Work around my activities',
            p.around ? 'Tasks go into the free time between them.' : 'Tasks run straight through, one after the other.',
            p.around,
            (v) => save(around: v),
          ),
          if (p.around)
            choice(
              'plan-fill',
              'Fill short gaps',
              p.fill ? 'A smaller task goes first when a bigger one does not fit.' : 'Tasks stay strictly in my order.',
              p.fill,
              (v) => save(fill: v),
            ),
        ],
      ),
    );
  }
}

/// The settings in one line, where there is no room for all of them.
class SetupButton extends StatelessWidget {
  const SetupButton({super.key, required this.plan});
  final DayPlan plan;

  @override
  Widget build(BuildContext context) {
    final p = plan.setup;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: FieldButton(
        key: const ValueKey('plan-setup'),
        label: 'Starts ${clock(plan.start)}',
        value: [
          p.pause == 0 ? 'No breaks' : '${p.pause} min breaks',
          p.around ? 'around my activities' : 'straight through',
          if (p.around && p.fill) 'filling gaps',
        ].join(', '),
        icon: Icons.tune_rounded,
        onTap: () => openPanel<void>(context, _SetupPanel(day: plan.day)),
      ),
    );
  }
}

class _SetupPanel extends ConsumerWidget {
  const _SetupPanel({required this.day});
  final Day day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(dayPlan(day));
    return Panel(
      title: 'Planning ${day.weekdayName}',
      action: 'Done',
      onAction: () => Navigator.pop(context),
      children: [if (plan != null) DaySetup(plan: plan)],
    );
  }
}
