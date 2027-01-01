import 'package:dear_day/core/day_time.dart';
import 'package:dear_day/food/pictures.dart';
import 'package:dear_day/food/rules/food.dart';
import 'package:dear_day/food/rules/nutrients.dart';
import 'package:dear_day/food/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'food_checks.dart';
import 'harness.dart';

const biscuits = Food(key: 'obiscuits', name: 'Made-up biscuits', per100: Values({Nutrient.energy: 480}), barcode: '8901234567894');

Future<int> photosOf(App app) async => (await app.tester.runAsync(() => app.db.select(app.db.foodPhotos).get()))!.length;

void main() {
  Future<App> atCamera(WidgetTester tester, {Size size = squareTablet}) async {
    final app = await foodPage(tester, size: size, now: tuesday(8, 30), prepare: (db) => FoodStore(db).saveFood(biscuits));
    await app.tap('camera');
    expect(app.pictures.opened, 1);
    expect(find.byKey(const ValueKey('live-camera')), findsOneWidget);
    return app;
  }

  testWidgets('a photo is named, and its dishes are added one after the other with one small copy', (tester) async {
    final app = await atCamera(tester);
    await app.tap('shoot');
    await app.wait(700);
    expect(app.pictures.live, isNull, reason: 'the camera is off while the photo is looked at');
    expect(find.textContaining('These are guesses'), findsOneWidget);
    await app.tap('guess-Idli');
    // A guess never brings an amount or calories by itself. The food and how much are chosen.
    expect(await eatenOn(app), isEmpty);
    await app.tapText('Idli');
    await app.tap('measure-item');
    await app.type('count', '3');
    await app.tapText('Add');
    await app.wait(500);

    // A box around the bowl at the top right.
    final picture = find.byKey(const ValueKey('picture')), at = tester.getRect(picture);
    await tester.timedDragFrom(
      Offset(at.left + at.width * .56, at.top + at.height * .2),
      Offset(at.width * .22, at.height * .28),
      const Duration(milliseconds: 300),
    );
    await app.settle();
    expect(app.eyes.boxes.last.left, closeTo(.56, .05));
    await app.tap('guess-Sambar');
    await app.type('find-food', 'sambar');
    await app.tap(find.byWidgetPredicate((w) => w.key is ValueKey && '${(w.key! as ValueKey).value}'.startsWith('food-')).first);
    await app.tapText('Add');
    await app.wait(300);
    await app.tap('photo-done');

    final eaten = await eatenOn(app);
    expect(eaten, hasLength(2));
    expect(eaten.first.amount.count, 3);
    expect(eaten.first.photo, isNotNull);
    expect(eaten.last.photo, eaten.first.photo);
    expect(await photosOf(app), 1);
    expect(app.eyes.rested, isTrue);
  });

  testWidgets('a barcode is read without a photo and leads to its product once', (tester) async {
    final app = await atCamera(tester);
    app.pictures.live!.holdCode('8901234567894');
    await app.settle();
    expect(find.text('Made-up biscuits'), findsOneWidget);
    app.pictures.live!.holdCode('8901234567894');
    await app.settle();
    await app.tapText('Add');
    app.pictures.live!.holdCode('8901234567894');
    await app.settle();
    expect(find.byKey(const ValueKey('count')), findsNothing, reason: 'the same packet still lies there');
    await app.tap('photo-done');
    final e = (await eatenOn(app)).single;
    expect((e.name, e.photo), ('Made-up biscuits', null));
  });

  testWidgets('an unknown barcode asks for its label', (tester) async {
    final app = await atCamera(tester);
    app.pictures.live!.holdCode('8900000000005');
    await app.settle();
    expect(find.text('A new barcode'), findsOneWidget);
    await app.tapText('Type in the label');
    await app.type('label-name', 'Ladoo mix');
    await app.type('label-energy', '400');
    await app.tapText('Save');
    await app.tapText('Add');
    expect((await eatenOn(app)).single.name, 'Ladoo mix');
    expect((await tester.runAsync(() => FoodStore(app.db).shelf()))!.byBarcode('8900000000005')?.name, 'Ladoo mix');
  });

  testWidgets('without the camera a picture can still be chosen', (tester) async {
    final app = await foodPage(tester);
    app.pictures.trouble = CameraTrouble.notAllowed;
    app.pictures.chosen = img.encodeJpg(img.Image(width: 300, height: 200)..clear(img.ColorRgb8(200, 140, 60)));
    await app.tap('camera');
    expect(find.textContaining('may not use the camera'), findsOneWidget);
    await app.tap('choose-picture');
    await app.wait(500);
    expect(find.byKey(const ValueKey('guess-Idli')), findsOneWidget);
  });

  testWidgets('a camera that was allowed in the settings of the device is there on coming back, and nobody is asked twice', (tester) async {
    final app = await foodPage(tester);
    app.pictures.trouble = CameraTrouble.notAllowed;
    await app.tap('camera');
    expect(app.pictures.asked, 1);
    Future<void> go(List<AppLifecycleState> states) async {
      for (final s in states) {
        tester.binding.handleAppLifecycleStateChanged(s);
        await tester.pump();
      }
      await app.settle();
    }

    // Android's own question lies over the page and only takes its attention.
    await go([AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(app.pictures.asked, 1);
    app.pictures.trouble = null;
    await go([AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    expect(app.pictures.asked, 1);
    await go([AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(app.pictures.asked, 2);
    expect(find.byKey(const ValueKey('live-camera')), findsOneWidget);
    expect(find.textContaining('may not use the camera'), findsNothing);
    // A camera that works is left alone.
    await go([AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    expect(app.pictures.asked, 2);
  });

  testWidgets('a picture that cannot be opened, or that nothing is found in, leads on', (tester) async {
    final app = await atCamera(tester);
    app.pictures.chosen = img.encodeJpg(img.Image(width: 30, height: 20)).sublist(0, 40);
    await app.tap('choose-picture');
    await app.wait();
    expect(find.textContaining('could not be opened'), findsOneWidget);
    expect(find.byKey(const ValueKey('live-camera')), findsOneWidget);
    app.eyes.broken = true;
    await app.tap('shoot');
    await app.wait(700);
    expect(find.textContaining('could not name it'), findsOneWidget);
    await app.tap('other-food');
    expect(find.byKey(const ValueKey('find-food')), findsOneWidget);
  });

  testWidgets('turning the tablet keeps the photo, the box and the guesses', (tester) async {
    final app = await atCamera(tester);
    await app.tap('shoot');
    await app.wait(700);
    final at = tester.getRect(find.byKey(const ValueKey('picture')));
    await tester.timedDragFrom(
      at.topLeft + Offset(at.width * .56, at.height * .2),
      Offset(at.width * .2, at.height * .25),
      const Duration(milliseconds: 300),
    );
    await app.settle();
    final looked = app.eyes.boxes.length;
    tester.view.physicalSize = const Size(990, 1400);
    await app.settle();
    expect(find.byKey(const ValueKey('guess-Sambar')), findsOneWidget);
    expect(find.byKey(const ValueKey('whole-picture')), findsOneWidget);
    expect(app.eyes.boxes, hasLength(looked));
  });

  testWidgets('leaving turns the camera off', (tester) async {
    final app = await atCamera(tester);
    await app.tap(find.byTooltip('Close'));
    expect(app.pictures.live, isNull);
    expect(find.byKey(const ValueKey('add-food')), findsOneWidget);
  });

  testWidgets('the photo can be deleted, and what was eaten stays', (tester) async {
    final app = await foodPage(
      tester,
      prepare: (db) => FoodStore(db).add([bite('Lunch', id: 'lunch', minute: 780)], photo: img.encodeJpg(img.Image(width: 30, height: 20))),
    );
    await app.tap('lunch');
    await app.wait(100);
    await app.tap('remove-photo');
    await app.tapText('Delete the photo');
    expect(await photosOf(app), 0);
    expect((await eatenOn(app)).single.name, 'Lunch');
    expect(tuesdayDay, Day.of(tuesday(0, 0)));
  });
}
