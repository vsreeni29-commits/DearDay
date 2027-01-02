import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/controls.dart';
import '../../app/press.dart';
import '../../app/state.dart';
import '../../theme/sky.dart';
import '../rules/recipes.dart';
import '../state.dart';
import 'fields.dart';

/// Where the people who made the recipe file offer it.
const recipeAddress = 'https://raw.githubusercontent.com/lindsayjaacks/Indian-Nutrient-Databank-INDB-/main/INDB.xlsx';

Future<void> openRecipes(BuildContext context) => openPanel<void>(context, const _RecipesPanel());

class _RecipesPanel extends ConsumerStatefulWidget {
  const _RecipesPanel();
  @override
  ConsumerState<_RecipesPanel> createState() => _RecipesPanelState();
}

class _RecipesPanelState extends ConsumerState<_RecipesPanel> {
  bool _busy = false;
  String? _problem;

  Future<void> _choose() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _problem = null;
    });
    String? problem;
    try {
      final file = await ref.read(platformProvider).pictures.chooseFile();
      if (file != null) await ref.read(foodStore).importRecipes(await compute(readRecipes, file, debugLabel: 'recipes'));
    } on NotRecipes {
      problem = 'This is not the recipe file. It is called INDB.xlsx.';
    } catch (e) {
      debugPrint('No recipes: $e');
      problem = 'The file could not be read. Nothing was changed. Try again.';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = SkyScope.of(context), text = Theme.of(context).textTheme, count = ref.watch(shelfProvider).value?.recipes ?? 0;
    Widget step(int n, String words) => Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Text('$n', style: anek(24, weight: 750, color: s.ink, height: 1.1)),
          ),
          Expanded(child: Text(words, style: text.bodyLarge)),
        ],
      ),
    );
    return Panel(
      title: 'Indian recipes',
      problem: _problem,
      actionKey: const ValueKey('choose-recipes'),
      action: _busy
          ? 'Reading the file'
          : count > 0
          ? 'Choose a newer file'
          : 'Choose the file',
      onAction: _busy ? null : _choose,
      children: [
        if (count > 0)
          Text(
            '$count recipes are on this device. You find them when you add a food.',
            key: const ValueKey('recipe-count'),
            style: anek(20, weight: 650, color: s.ink, height: 1.3),
          )
        else
          Text(
            'The Indian Nutrient Databank holds about a thousand home recipes, from idli to kheer. It is free to download, '
            'but its makers have not said that other apps may contain it. So you bring it in yourself, once.',
            style: text.bodyLarge,
          ),
        step(1, 'Open this address in the browser of your device. It downloads the file INDB.xlsx, about 1 MB.'),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Named(
                'Address',
                child: SelectableText(recipeAddress, style: anek(17, weight: 550, color: s.ink, height: 1.3)),
              ),
              QuietButton(
                name: 'copy-address',
                label: 'Copy the address',
                icon: Icons.copy_rounded,
                onTap: () async {
                  await Clipboard.setData(const ClipboardData(text: recipeAddress));
                  if (context.mounted) say(context, 'Copied. Paste it into your browser.');
                },
              ),
            ],
          ),
        ),
        step(2, 'Come back here, press "Choose the file" and pick it from your downloads.'),
        const SizedBox(height: 16),
        Text(
          'Its values are worked out from the ingredients of each recipe. They count all the oil used for frying. '
          'The databank was made by Lindsay Jaacks and others.',
          style: text.bodySmall,
        ),
        if (count > 0)
          QuietButton(
            name: 'remove-recipes',
            label: 'Remove the recipes',
            icon: Icons.delete_rounded,
            danger: true,
            onTap: () async {
              final yes = await askChoice(
                context,
                title: 'Remove the $count recipes?',
                body: 'What you ate stays. You can bring the file in again later.',
                answers: {true: 'Remove them'},
              );
              if (yes != true || !mounted) return;
              final done = await stored(ref.read(foodStore).removeRecipes);
              if (mounted) setState(() => _problem = done ? null : notStored);
            },
          ),
      ],
    );
  }
}
