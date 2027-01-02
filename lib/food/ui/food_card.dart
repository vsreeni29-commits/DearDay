import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../core/day_time.dart';
import '../../theme/sky.dart';
import '../rules/day.dart';
import '../rules/nutrients.dart';
import 'amount_form.dart';
import 'fields.dart';

/// Something that was eaten, on the page of its day.
class FoodCard extends ConsumerWidget {
  const FoodCard({super.key, required this.entry, required this.width});
  final Entry entry;

  /// Of the whole card. It cannot measure itself, because columns beside each other are made equally high.
  final double width;

  static const _around = EdgeInsets.fromLTRB(10, 9, 14, 9);
  static const _sign = 48.0, _gap = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = SkyScope.of(context), e = entry, v = e.values;
    final energy = v[Nutrient.energy], protein = v[Nutrient.protein];
    // In a narrow column the name gets the whole width, and the numbers stand below it.
    final narrow = width < 354 * MediaQuery.textScalerOf(context).scale(1);
    final style = anek(19, weight: 650, color: s.ink, height: 1.15);
    final name = Text(
      e.name,
      maxLines: narrow ? 3 : 2,
      overflow: TextOverflow.ellipsis,
      style: narrow ? wholeWords(context, e.name, style, width - _around.horizontal - _sign - _gap) : style,
    );
    final soft = anek(16, color: s.soft, height: 1.25);
    final calories = energy == null ? '– kcal' : Nutrient.energy.show(energy);
    final grams = protein == null ? null : '${Nutrient.protein.show(protein)} protein';
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          color: s.ground,
          borderRadius: BorderRadius.circular(22),
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => openEntry(context, e),
            child: Padding(
              padding: _around,
              child: Row(
                children: [
                  FoodSign(name: e.name, photo: e.photo, size: _sign),
                  const SizedBox(width: _gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        name,
                        if (narrow) ...[
                          Text(together('${e.howMuch}, ${clock(e.minute)}'), style: soft),
                          Wrap(
                            spacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(calories, style: anek(17, weight: 700, color: s.ink, height: 1.25)),
                              if (grams != null) Text(grams, style: soft),
                            ],
                          ),
                        ] else ...[
                          Text(together(e.howMuch), style: soft),
                          Text(clock(e.minute), style: soft),
                        ],
                      ],
                    ),
                  ),
                  if (!narrow) ...[
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(calories, style: anek(19, weight: 700, color: s.ink)),
                        if (grams != null) Text(grams, style: anek(16, color: s.soft)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
