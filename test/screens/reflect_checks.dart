import 'dart:ui' show PointerDeviceKind;

import 'package:dear_day/app/home.dart';
import 'package:dear_day/app/state.dart';
import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/reflect/rules/reflection.dart';
import 'package:dear_day/reflect/store.dart';
import 'package:dear_day/reflect/ui/parchment.dart';
import 'package:dear_day/reflect/ui/tools.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'checks.dart';
import 'harness.dart';

/// Opens the Reflect tab. With [pictures] the parchment is drawn as on a device, without them it is one plain colour.
Future<void> openReflect(App app, {bool pictures = false}) async {
  if (pictures) await app.tester.runAsync(() => app.container.read(parchmentPictures.future));
  await app.tap(find.byKey(const ValueKey('rail-Reflect')).evaluate().isEmpty ? 'tab-Reflect' : 'rail-Reflect');
}

/// Opens the reflection whose words contain [words], scrolling down to it first.
Future<void> openCard(App app, String words) async {
  final card = find.textContaining(words);
  for (var i = 0; i < 12 && card.evaluate().isEmpty; i++) {
    await app.tester.drag(find.byType(Scrollable).hitTestable().last, const Offset(0, -260), warnIfMissed: false);
    await app.settle();
  }
  await app.tap(card);
}

final page = find.byKey(const ValueKey('page')), words = find.byKey(const ValueKey('words'));

/// Opens an empty page about the last hour.
Future<void> writeNew(App app) async {
  await openReflect(app);
  await app.tap('write');
  await app.tap('span-1 hour');
}

/// What is saved about Tuesday 29 December.
Future<List<Reflection>> saved(App app, [Day? day]) async =>
    (await app.tester.runAsync(() => ReflectionStore(app.db).read(day ?? Day.ymd(2026, 12, 29))))!;

int _pointers = 1000;

/// Draws from [from] by [by] on the screen, in [steps] small steps.
Future<void> drag(
  WidgetTester tester,
  Offset from,
  Offset by, {
  PointerDeviceKind kind = PointerDeviceKind.stylus,
  int steps = 10,
  double pressure = .5,
}) async {
  final pointer = ++_pointers, view = tester.view.viewId;
  Future<void> send(PointerEvent e) => tester.sendEventToBinding(e);
  await send(
    PointerDownEvent(viewId: view, pointer: pointer, kind: kind, position: from, pressure: pressure, pressureMin: 0, pressureMax: 1),
  );
  for (var i = 1; i <= steps; i++) {
    await tester.pump(const Duration(milliseconds: 8));
    await send(
      PointerMoveEvent(
        viewId: view,
        pointer: pointer,
        kind: kind,
        position: from + by * (i / steps),
        delta: by / steps.toDouble(),
        pressure: pressure,
        pressureMin: 0,
        pressureMax: 1,
      ),
    );
  }
  await send(PointerUpEvent(viewId: view, pointer: pointer, kind: kind, position: from + by, pressureMax: 1));
  await tester.pump();
}

/// Every Reflections screen and form at every size, at normal and double text size.
void reflectLayoutTests(Map<String, Size> sizes) {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final scale in [1.0, 2.0]) {
      Future<App> start(WidgetTester tester, {bool samples = true, DateTime? now}) async {
        final app = await startApp(tester, size: size, textScale: scale, samples: samples, now: now ?? tuesday(19, 30));
        await openReflect(app, pictures: false);
        return app;
      }

      /// Checks every list on the page from its top to its end.
      Future<void> through(App app, Finder scrollables) async {
        for (var n = 0; n < scrollables.evaluate().length; n++) {
          for (var i = 0; i < 12; i++) {
            await check(app.tester);
            final at = app.tester.state<ScrollableState>(scrollables.at(n)).position;
            if (at.pixels >= at.maxScrollExtent - 1) break;
            at.jumpTo((at.pixels + at.viewportDimension * .8).clamp(0, at.maxScrollExtent));
            await app.settle();
          }
        }
      }

      testWidgets('$name, text x$scale: the day with and without reflections', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        final lists = find.descendant(of: find.byType(Home), matching: find.byType(Scrollable));
        await through(app, lists);
        app.container.read(placeProvider.notifier).goTo(Day.ymd(2026, 12, 31));
        await app.settle();
        await through(app, lists);
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: a written page with its tools', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester);
        await openCard(app, 'went better');
        final scroll = find.descendant(of: page, matching: find.byType(Scrollable)).evaluate().isEmpty
            ? find.ancestor(of: words, matching: find.byType(Scrollable)).last
            : find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).at(0);
        await through(app, scroll);
        tester.state<ScrollableState>(scroll).position.jumpTo(0);
        await app.settle();
        await app.tap('tools');
        await check(tester);
        await app.tap('tool-ink');
        await check(tester);
        final tray = tester.getRect(find.byType(ToolTray));
        final lines = {
          for (final name in ['undo', 'redo', 'emoji', 'delete']) tester.getTopLeft(find.byKey(ValueKey('tool-$name'))).dy,
        };
        expect(lines, hasLength(1), reason: 'undo, redo, emoji and delete stand together');
        expect((Offset.zero & size).contains(tray.topLeft) && (Offset.zero & size).contains(tray.bottomRight), isTrue, reason: '$tray');
        handle.dispose();
      }, variant: platformOf(name));

      testWidgets('$name, text x$scale: an empty page, the time and the mood', (tester) async {
        final handle = tester.ensureSemantics();
        final app = await start(tester, samples: false, now: tuesday(21, 40));
        await app.tap('write');
        await check(tester);
        await app.tap('span-1 hour');
        await check(tester);
        await app.tap('mood');
        await check(tester);
        await app.tap('mood-Frustrated');
        await check(tester);
        handle.dispose();
      }, variant: platformOf(name));
    }
  }
}
