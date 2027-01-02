import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/emoji.dart';
import '../../app/press.dart';
import '../../core/day_time.dart';
import '../../goals/state.dart' show setAsideProvider;
import '../../theme/sky.dart';
import '../rules/ledger.dart';
import '../rules/money.dart';
import '../rules/repeats.dart';
import '../state.dart';
import '../store.dart';
import 'accounts_form.dart';
import 'categories_panel.dart' show colourOf;
import 'money_form.dart';

/// The columns of the chart, told apart also by eyes that do not see red and green. Checked on every ground.
({Color into, Color debit, Color card}) useColours(Sky s) => s.dark
    ? (into: const Color(0xFF3CCB7F), debit: const Color(0xFF2C96E8), card: const Color(0xFFEC4568))
    : (into: const Color(0xFF0A7A42), debit: const Color(0xFF0A78D1), card: const Color(0xFFD7263D));

/// Money that came in, always with a plus before it, so the colour is not needed to tell.
Color inColour(Sky s) => s.dark ? const Color(0xFF8CE3B0) : const Color(0xFF0B6238);

Future<void> _setUp(BuildContext context) => openPanel<void>(context, const AccountsForm());

/// Asks for the first balances until they are there.
class SetUpMoney extends StatelessWidget {
  const SetUpMoney({super.key});

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text('Start with what is there', style: anek(28, weight: 700, width: 112, color: s.ink, height: 1.1)),
          ),
          const SizedBox(height: 8),
          Text(
            'Write once what your bank and your credit card show. After that, every entry changes the balance by itself.',
            style: anek(18, color: s.ink, height: 1.35),
          ),
          const SizedBox(height: 14),
          PillButton(
            key: const ValueKey('set-up-money'),
            label: 'Set up',
            icon: Icons.account_balance_rounded,
            onTap: () => _setUp(context),
            fill: s.action,
            ink: s.actionInk,
          ),
        ],
      ),
    );
  }
}

/// What the bank has, as large as it matters.
class BankBalance extends ConsumerWidget {
  const BankBalance({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), available = ref.watch(balancesProvider).available;
    final month = ref.watch(shownMonth), use = ref.watch(usesProvider)[month] ?? const Use();
    final aside = ref.watch(setAsideProvider);
    Widget line(String key, String label, int amount) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Wrap(
        spacing: 12,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text('$label, ${month.monthName}', style: anek(18, color: s.ink, height: 1.25)),
          Text(
            rupees(amount),
            key: ValueKey(key),
            style: anek(18, weight: 700, color: s.ink, height: 1.25),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Available in the bank', style: anek(18, weight: 600, color: s.soft)),
                    if (available == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: OutlinedButton(onPressed: () => _setUp(context), child: const Text('Add your bank balance')),
                      )
                    else
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          rupees(available),
                          key: const ValueKey('available'),
                          style: anek(
                            54,
                            weight: 800,
                            width: 108,
                            height: 1.1,
                            color: available < 0 ? Theme.of(context).colorScheme.error : s.ink,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('change-balances'),
                onPressed: () => _setUp(context),
                icon: Icon(Icons.edit_rounded, color: s.soft),
                tooltip: 'Change bank and card',
              ),
            ],
          ),
          if (available != null && aside > 0)
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 8),
              child: Text(
                aside > available
                    ? 'Your goals should have ${rupees(aside)} of it. That is ${rupees(aside - available)} more than there is.'
                    : '${rupees(aside)} of it is set aside for goals. Without that it is ${rupees(available - aside)}.',
                key: const ValueKey('set-aside'),
                style: anek(17, weight: 600, color: s.ink, height: 1.3),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [line('month-in', 'Money in', use.moneyIn), line('month-debit', 'Used by debit', use.debit)],
            ),
          ),
        ],
      ),
    );
  }
}

/// The credit card, drawn as one, with how much of it is used.
class CreditCard extends ConsumerWidget {
  const CreditCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), book = ref.watch(bookProvider).value ?? const Book(), today = ref.watch(dateProvider);
    final now = ref.watch(balancesProvider), limit = book.accounts.limit, owed = now.owed;
    if (owed == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(onPressed: () => _setUp(context), child: const Text('Add your credit card')),
        ),
      );
    }
    final due = billDue(book.accounts, book.entries, today), left = now.credit;
    final used = limit == null || limit == 0 ? null : (owed / limit).clamp(0.0, 1.0);
    TextStyle white(double size, {double weight = 550}) => anek(size, weight: weight, color: Colors.white, height: 1.2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Material(
        color: s.deep,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(
          painter: _CardSun(s),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  // Stays clear of the sun in the corner.
                  padding: const EdgeInsets.only(right: _CardSun.room),
                  child: Text('Credit card', style: white(18, weight: 650)),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: _CardSun.room),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: left == null
                        ? Text('${rupees(owed)} owed', style: white(34, weight: 750))
                        : Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(rupees(left.abs()), key: const ValueKey('credit-left'), style: white(38, weight: 750)),
                              const SizedBox(width: 8),
                              Text(left < 0 ? 'over the limit' : 'left', style: white(20)),
                            ],
                          ),
                  ),
                ),
                if (used != null) ...[
                  const SizedBox(height: 14),
                  Semantics(
                    label: '${(used * 100).round()} percent used',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: SizedBox(
                        height: 14,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(color: Colors.white.withValues(alpha: .22)),
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: used,
                              child: DecoratedBox(
                                decoration: BoxDecoration(color: s.gold, borderRadius: BorderRadius.circular(7)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('${rupees(owed)} owed of ${rupees(limit!)}', style: white(17)),
                ],
                if (owed > 0) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      Text(
                        due == null
                            ? 'No due day set'
                            : due < today
                            ? 'Bill was due on ${dateLabel(due, today)}'
                            : 'Bill due on ${dateLabel(due, today)}',
                        style: white(17, weight: 650),
                      ),
                      FilledButton(
                        key: const ValueKey('pay-bill'),
                        onPressed: () => openPanel<void>(context, MoneyForm.bill(owed)),
                        style: FilledButton.styleFrom(backgroundColor: s.gold, foregroundColor: s.goldInk),
                        child: const Text('I paid the bill'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The day's sun in the corner of the card.
class _CardSun extends CustomPainter {
  _CardSun(this.s);
  final Sky s;
  static const room = 84.0;

  @override
  void paint(Canvas canvas, Size size) {
    final at = Offset(size.width - 20, 18);
    for (final (r, colour) in [(66.0, s.rings[0]), (52.0, s.rings[1]), (38.0, s.rings[2]), (26.0, s.sun)]) {
      canvas.drawCircle(at, r, Paint()..color = colour);
    }
  }

  @override
  bool shouldRepaint(_CardSun old) => old.s != s;
}

/// What came in and what went out, month by month, so it is seen at once which is more. What went out is made of debit, with the
/// credit card on top of it. Pressing a month shows it.
class UseChart extends ConsumerWidget {
  const UseChart({super.key});

  static const months = 6, _full = 124.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme, uses = ref.watch(usesProvider), month = ref.watch(shownMonth);
    final this_ = ref.watch(dateProvider).firstOfMonth, last = month > this_.monthsLater(-months) && month <= this_ ? this_ : month;
    final all = [for (var i = months - 1; i >= 0; i--) last.monthsLater(-i)], use = uses[month] ?? const Use();
    final most = all.fold(
          0,
          (most, m) => [
            most,
            if (uses[m] case final u?) ...[u.moneyIn, u.moneyOut],
          ].reduce(math.max),
        ),
        c = useColours(s);
    if (most <= 0) return const SizedBox.shrink();
    int? shareOf(Use? u) => u == null || u.moneyOut <= 0 ? null : (u.outByCard * 100 / u.moneyOut).round();
    final share = shareOf(use), shareBefore = shareOf(uses[month.monthsLater(-1)]);
    final more = use.moneyIn - use.moneyOut;
    Widget key(String key, List<Color> colours, String label, int amount) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Column(
            children: [for (final colour in colours) Container(width: 14, height: 14 / colours.length, color: colour)],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '$label ${rupees(amount)}',
            key: ValueKey(key),
            style: anek(18, weight: 650, color: s.ink),
          ),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text('Money in and out', style: anek(24, weight: 700, width: 108, color: s.ink, height: 1.1)),
          ),
          if (use.moneyIn > 0 || use.moneyOut > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                '${month.monthName}: ${more == 0
                    ? 'as much came in as went out'
                    : more > 0
                    ? '${rupees(more)} more came in than went out'
                    : '${rupees(-more)} more went out than came in'}',
                key: const ValueKey('chart-more'),
                style: anek(18, weight: 650, color: s.ink, height: 1.25),
              ),
            ),
          const SizedBox(height: 14),
          SizedBox(
            height: _full,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final m in all) Expanded(child: _bars(context, ref, m, uses[m] ?? const Use(), most, c, m == month))],
            ),
          ),
          Container(height: 2, color: s.soft.withValues(alpha: .5)),
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.2,
            child: Row(
              children: [
                for (final m in all)
                  Expanded(
                    child: ExcludeSemantics(
                      child: Container(
                        margin: const EdgeInsets.fromLTRB(2, 6, 2, 0),
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: m == month ? s.gold : null, borderRadius: BorderRadius.circular(12)),
                        child: Text(
                          m.monthName.substring(0, 3),
                          style: anek(16, weight: m == month ? 700 : 550, color: m == month ? s.goldInk : s.soft),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 22,
            runSpacing: 6,
            children: [
              key('chart-in', [c.into], 'Money in', use.moneyIn),
              key('chart-out', [c.card, c.debit], 'Money out', use.moneyOut),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 22,
            runSpacing: 6,
            children: [
              key('chart-debit', [c.debit], 'Debit', use.outByDebit),
              key('chart-card', [c.card], 'Credit card', use.outByCard),
            ],
          ),
          if (share != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '$share% of ${month.monthName} went on the credit card'
                '${shareBefore == null ? '' : ', $shareBefore% in ${month.monthsLater(-1).monthName}'}',
                style: anek(17, color: s.soft, height: 1.25),
              ),
            ),
          if (use.bills > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Debit is without the card bill of ${rupees(use.bills)}, because its purchases are counted already.',
                key: const ValueKey('chart-bill'),
                style: text.bodySmall,
              ),
            ),
        ],
      ),
    );
  }

  Widget _bars(BuildContext context, WidgetRef ref, Day m, Use use, int most, ({Color into, Color debit, Color card}) c, bool on) {
    const gap = 2.0, least = 3.0;
    double high(int amount) => amount <= 0 ? 0 : math.max(least, _full * amount / most);
    Widget part(String key, double height, Color colour, {bool top = true}) => Container(
      key: ValueKey('$key-${m.number}'),
      height: height,
      decoration: BoxDecoration(
        color: colour,
        borderRadius: top ? const BorderRadius.vertical(top: Radius.circular(4)) : null,
      ),
    );
    Widget column(Widget child) => Flexible(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 24), child: child),
    );
    // Both parts share the height of the whole, less the gap between them. Also a very small part can be seen.
    final both = use.outByDebit > 0 && use.outByCard > 0;
    final parts = both ? math.max(2 * least, high(use.moneyOut) - gap) : 0.0;
    final card = both ? (parts * use.outByCard / use.moneyOut).clamp(least, parts - least) : high(use.outByCard);
    return Semantics(
      button: true,
      selected: on,
      label:
          '${m.monthName} ${m.year}: money in ${rupees(use.moneyIn)}, money out ${rupees(use.moneyOut)}, '
          'debit ${rupees(use.outByDebit)}, credit card ${rupees(use.outByCard)}',
      excludeSemantics: true,
      onTap: () => ref.read(monthProvider.notifier).show(m),
      child: Press(
        key: ValueKey('use-${m.number}'),
        onTap: () => ref.read(monthProvider.notifier).show(m),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              column(part('bar-in', high(use.moneyIn), c.into)),
              const SizedBox(width: 2),
              column(
                Column(
                  key: ValueKey('bar-out-${m.number}'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    part('bar-card', card, c.card),
                    if (both) const SizedBox(height: gap),
                    part('bar-debit', both ? parts - card : high(use.outByDebit), c.debit, top: !both),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Salary, EMIs and subscriptions, the next one first.
class Repeating extends ConsumerWidget {
  const Repeating({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme;
    final book = ref.watch(bookProvider).value ?? const Book(), today = ref.watch(dateProvider);
    final all = [for (final r in book.repeats) (r, book.next(r, today))]
      ..sort((a, b) => (a.$2?.day.number ?? 1 << 40).compareTo(b.$2?.day.number ?? 1 << 40));
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Enters itself', style: anek(24, weight: 700, width: 108, color: s.ink, height: 1.1)),
                  ),
                ),
                TextButton.icon(
                  key: const ValueKey('add-repeat'),
                  onPressed: () => openPanel<void>(context, const MoneyForm.add(every: 1)),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          if (all.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              child: Text(
                'Add your salary, rent, EMIs and subscriptions once. They enter themselves on their day.',
                style: anek(17, color: s.ink, height: 1.35),
              ),
            ),
          for (final (r, next) in all)
            Material(
              color: Colors.transparent,
              child: Press(
                key: ValueKey('repeat-${r.id}'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => openPanel<void>(context, MoneyForm.repeat(r)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: MoneyLine(
                    emoji: book.category(r.category).emoji,
                    colour: colourOf(r.category),
                    title: r.title,
                    below: next == null
                        ? 'Has ended'
                        : r.varies
                        ? '${dateLabel(next.day, today)}, the amount changes'
                        : dateLabel(next.day, today),
                    amountColour: r.kind == Kind.income ? inColour(s) : null,
                    amount: '${r.kind == Kind.income ? '+' : ''}${r.varies ? 'about ' : ''}${rupees(r.amount)}',
                    style: text.titleMedium!,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An emoji, what it is, and an amount at the right. With large text the amount goes below.
class MoneyLine extends StatelessWidget {
  const MoneyLine({
    super.key,
    required this.emoji,
    required this.colour,
    required this.title,
    required this.below,
    required this.amount,
    this.amountColour,
    this.closing,
    this.closingKey,
    this.style,
    this.size = 46,
  });
  final String emoji, title, below, amount;
  final Color? amountColour;

  /// The balance after it, in small letters.
  final String? closing;
  final Key? closingKey;
  final int colour;
  final TextStyle? style;
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), large = MediaQuery.textScalerOf(context).scale(16) > 21;
    final sum = Text(amount, style: anek(19, weight: 700, color: amountColour ?? s.ink, height: 1.2));
    return Row(
      children: [
        EmojiTile(emoji: emoji, colour: colour, size: size),
        const SizedBox(width: 12),
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: wholeWords(context, title, style ?? anek(19, weight: 650, color: s.ink, height: 1.2), box.maxWidth)),
                Text(below, style: wholeWords(context, below, anek(16, color: s.soft, height: 1.25), box.maxWidth)),
                if (large) FittedBox(fit: BoxFit.scaleDown, child: sum),
                if (closing case final text?)
                  Text(
                    text,
                    key: closingKey,
                    style: wholeWords(context, text, anek(15, weight: 600, color: s.soft, height: 1.3), box.maxWidth),
                  ),
              ],
            ),
          ),
        ),
        if (!large) ...[const SizedBox(width: 12), sum],
      ],
    );
  }
}
