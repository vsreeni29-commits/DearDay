import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'goals_checks.dart' show openGoals;
import 'harness.dart';
import 'money_checks.dart' show openMoney;

/// What someone who uses a screen reader meets. That everything says that it can be pressed is looked for on every page,
/// by `silent` in checks.dart.
void main() {
  Future<App> start(WidgetTester tester) => startApp(tester, samples: true, now: tuesday(14, 40));

  /// The field and everything around it, as a screen reader knows them.
  List<(int, String)> path(WidgetTester tester, Finder field) => [
    for (SemanticsNode? n = tester.getSemantics(field); n != null; n = n.parent)
      (n.id, n.getSemanticsData().flagsCollection.isTextField ? n.getSemanticsData().label : ''),
  ];

  /// In a browser a field that gets another name while someone writes loses letters.
  Future<void> keepsName(App app, String key, String name) async {
    final field = find.byKey(ValueKey(key));
    await app.type(key, '');
    final before = path(app.tester, field);
    expect(before.first.$2, name, reason: key);
    await app.type(key, 'b');
    expect(path(app.tester, field), before, reason: key);
  }

  testWidgets('the fields of an activity keep their names while they are filled', (tester) async {
    final app = await start(tester);
    await app.tap('add');
    await keepsName(app, 'name', 'What will you do?');
    await keepsName(app, 'note', 'Note');
    await app.tap('emoji');
    await app.wait();
    await keepsName(app, 'emoji-search', 'Search emoji');
  });

  testWidgets('the fields of Money and Goals do too', (tester) async {
    final app = await start(tester);
    await openMoney(app);
    await keepsName(app, 'money-search', 'Search all months');
    await app.type('money-search', '');
    await app.tap('speak');
    await keepsName(app, 'sentence', 'What you spent, in a sentence');
    await tester.binding.handlePopRoute();
    await app.settle();
    await app.tap('add-money');
    await keepsName(app, 'what-for', 'What for?');
    await tester.binding.handlePopRoute();
    await app.settle();
    await openGoals(app);
    await app.tap('add-goal');
    await keepsName(app, 'name', 'What do you save for?');
  });

  testWidgets('an emoji chosen with a screen reader stays when the name is written on', (tester) async {
    final app = await start(tester);
    await app.tap('add');
    await app.type('name', 'Swim');
    await app.wait();
    final offered = find.semantics.byPredicate((n) => n.getSemanticsData().label.startsWith('Use '));
    final label = offered.evaluate().last.getSemanticsData().label;
    expect(offered.evaluate().first.getSemanticsData().label, isNot(label));
    tester.semantics.tap(find.semantics.byLabel(label));
    await app.settle();
    await app.type('name', 'Swimming badminton');
    await app.wait();
    final tile = find.descendant(of: find.byKey(const ValueKey('emoji')), matching: find.byType(Text));
    expect(tester.widget<Text>(tile).data, label.substring(4));
  });
}
