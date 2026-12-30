import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/frame.dart';
import '../../app/settings_page.dart';
import '../../app/state.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/day_plan.dart';
import '../state.dart';
import 'day_setup.dart';
import 'offers.dart';
import 'plan_pane.dart';
import 'task_editor.dart';
import 'tasks_pane.dart';

Widget _views(WidgetRef ref, Sky sky, {Color? background}) => ViewSwitch(
  sky: sky,
  background: background,
  views: {for (final v in TimeView.values) v: v.label},
  view: ref.watch(timeViewProvider),
  onChanged: ref.read(timeViewProvider.notifier).show,
);

/// The tasks or the plan, whichever is chosen.
Widget _onePane(TimeView view, DayPlan plan, {required bool withAdd}) => switch (view) {
  TimeView.tasks => TasksPane(
    plan: plan,
    withAdd: withAdd,
    above: [
      const LeftoverOffer(),
      RestOffer(plan: plan),
      DoesNotFit(plan: plan),
    ],
  ),
  TimeView.plan => PlanPane(
    plan: plan,
    above: [
      PaneTitle(title: 'Plan', below: planLine(plan)),
      RestOffer(plan: plan),
      DoesNotFit(plan: plan),
      SetupButton(plan: plan),
    ],
  ),
};

class TimePhone extends ConsumerWidget {
  const TimePhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay), plan = ref.watch(dayPlan(day));
    return CustomScrollView(
      key: ValueKey(day),
      slivers: [
        SliverToBoxAdapter(
          child: PhoneHeader(
            titles: dayTitles(ref),
            short: true,
            views: _views(ref, sky),
            buttons: [RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context))],
            strip: WeekStrip(sky: sky),
          ),
        ),
        const SliverToBoxAdapter(child: BackupNudge()),
        if (plan != null) _onePane(ref.watch(timeViewProvider), plan, withAdd: true),
      ],
    );
  }
}

class TimeWide extends ConsumerWidget {
  const TimeWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), day = ref.watch(shownDay), plan = ref.watch(dayPlan(day));
    final header = WideHeader(
      titles: dayTitles(ref),
      buttons: [
        PillButton(
          key: const ValueKey('add-task'),
          label: 'Add task',
          icon: Icons.add_rounded,
          onTap: () => addTask(context, ref, day),
          fill: sky.gold,
          ink: sky.goldInk,
        ),
      ],
    );
    Widget page(String name, Widget pane) => CustomScrollView(key: ValueKey('$name-${day.number}'), primary: false, slivers: [pane]);
    return LayoutBuilder(
      builder: (context, box) {
        // Each half needs room for a handle, an emoji, a tick and a word as long as "reflections".
        final both = box.maxWidth >= 300 + MediaQuery.textScalerOf(context).scale(360);
        final tall = box.maxHeight >= MediaQuery.textScalerOf(context).scale(640);
        final planTop = plan == null
            ? const <Widget>[]
            : [PaneTitle(title: 'Plan', below: planLine(plan)), RestOffer(plan: plan), DoesNotFit(plan: plan)];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight > 760)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 90, spread: 2.4, scale: .8, words: wordsEnd(context)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 66), child: header),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header),
            Expanded(
              child: plan == null
                  ? const SizedBox()
                  : both
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // What the owner enters, and what comes of it.
                        Expanded(
                          child: page(
                            'tasks',
                            TasksPane(
                              plan: plan,
                              above: [
                                const SizedBox(height: 14),
                                DaySetup(plan: plan),
                                const LeftoverOffer(),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (tall) ...planTop,
                              Expanded(
                                child: page('plan', PlanPane(plan: plan, atNow: tall, above: tall ? const [] : planTop)),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : page('one', _onePane(ref.watch(timeViewProvider), plan, withAdd: false)),
            ),
            const BackupNudge(),
            ColoredBox(
              color: sky.deep,
              child: BottomBar(
                views: both ? null : _views(ref, sky, background: Colors.white.withValues(alpha: .16)),
                strip: WeekStrip(sky: sky),
              ),
            ),
          ],
        );
      },
    );
  }
}
