import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/backup_nudge.dart';
import '../../app/controls.dart';
import '../../app/frame.dart';
import '../../app/settings_page.dart';
import '../../theme/scene.dart';
import '../../theme/sky.dart';
import '../rules/words.dart';
import '../state.dart';
import 'answers.dart';
import 'goals_list.dart';
import 'loan_form.dart';
import 'outlook.dart';
import 'road.dart';
import 'saving_form.dart';

/// When everything is reached, in a few words.
String _below(WidgetRef ref) {
  final plan = ref.watch(goalPlanProvider), now = ref.watch(forecastProvider);
  if (plan == null || now == null) return '';
  if (plan.all.isEmpty) return 'What do you want to reach?';
  final open = [
    for (final s in plan.all)
      if (s.reached == null) s.goal.id,
  ];
  if (open.isEmpty) return 'Everything is reached';
  final without = open.where((id) => now.of(id).reached == null).length;
  return without == 0
      ? 'Everything is reached by ${monthLabel(now.last!)}'
      : without == open.length
      ? 'No dates yet'
      : '${open.length - without} of ${open.length} have a date';
}

class _Buttons extends StatelessWidget {
  const _Buttons({required this.sky, required this.onSky});
  final Sky sky;
  final bool onSky;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 10,
    runSpacing: 10,
    alignment: WrapAlignment.end,
    children: [
      PillButton(
        key: const ValueKey('add-goal'),
        label: 'Saving goal',
        icon: Icons.savings_rounded,
        onTap: () => openPanel<void>(context, const SavingForm()),
        fill: onSky ? sky.gold : sky.action,
        ink: onSky ? sky.goldInk : sky.actionInk,
      ),
      PillButton(
        key: const ValueKey('add-loan'),
        label: 'Loan',
        icon: Icons.account_balance_rounded,
        onTap: () => openPanel<void>(context, const LoanForm()),
        fill: onSky ? sky.deep : sky.ground,
        ink: onSky ? Colors.white : sky.ink,
      ),
    ],
  );
}

/// What the page is for, as long as nothing is on it.
class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            key: const ValueKey('no-goals'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text('What do you save for?', style: anek(30, weight: 700, width: 112, color: s.ink, height: 1.1)),
              ),
              const SizedBox(height: 12),
              Text(
                'Add what you want to reach and by which month. The app looks at your salary, EMIs and recurring payments in Money '
                'and at what you really spend, and tells you how much to save every month.',
                style: anek(19, color: s.ink, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                'Add a loan too. You see when it ends with the EMIs alone, and what closes it sooner. '
                'What gets free then goes to the next goal on your list.',
                style: anek(19, color: s.ink, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _outlook = SliverToBoxAdapter(
  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [EveryMonth(), MoneyPicture(), HandedOn()]),
);

class GoalsPhone extends ConsumerWidget {
  const GoalsPhone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), plan = ref.watch(goalPlanProvider);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PhoneHeader(
            titles: (title: 'Goals', below: ''),
            oneDay: false,
            views: const SizedBox(height: 48),
            buttons: [RoundButton(icon: Icons.settings_rounded, label: 'Settings', sky: sky, onTap: () => openSettings(context))],
            strip: GoalRoad(sky: sky),
          ),
        ),
        const SliverToBoxAdapter(child: BackupNudge()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: _Buttons(sky: sky, onSky: false),
          ),
        ),
        if (plan != null && plan.all.isEmpty) const SliverToBoxAdapter(child: _Empty()),
        if (plan != null && plan.all.isNotEmpty) ...const [SliverToBoxAdapter(child: Questions()), GoalsList(), _outlook],
      ],
    );
  }
}

class GoalsWide extends ConsumerWidget {
  const GoalsWide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = SkyScope.of(context), plan = ref.watch(goalPlanProvider);
    final header = WideHeader(
      titles: (title: 'Goals', below: _below(ref)),
      oneDay: false,
      buttons: [_Buttons(sky: sky, onSky: true)],
    );
    Widget page(String name, List<Widget> slivers) => CustomScrollView(key: ValueKey(name), primary: false, slivers: slivers);
    const questions = SliverToBoxAdapter(child: Questions());
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        // Held sideways the picture stays beside the list. Held upright all of it is one page.
        final sideways = box.maxWidth > box.maxHeight * 1.05 && box.maxWidth >= 300 + 460 * scale;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (box.maxHeight > 760)
              Stack(
                children: [
                  Positioned.fill(
                    child: SkyScene(sky: sky, ground: 4, gap: 90, spread: 2.4, scale: .8, words: wordsEnd(context, longest: 385)),
                  ),
                  Padding(padding: const EdgeInsets.only(bottom: 66), child: header),
                ],
              )
            else
              ColoredBox(color: sky.sky, child: header),
            Expanded(
              child: plan == null
                  ? const SizedBox()
                  : plan.all.isEmpty
                  ? page('goals-none', const [SliverToBoxAdapter(child: _Empty())])
                  : sideways
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: page('goals-outlook', const [_outlook])),
                        Expanded(child: page('goals-list', const [questions, GoalsList()])),
                      ],
                    )
                  : page('goals-all', const [questions, GoalsList(), _outlook]),
            ),
            const BackupNudge(),
            ColoredBox(
              color: sky.deep,
              child: SafeArea(
                top: false,
                left: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
                  child: GoalRoad(sky: sky),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
