import 'package:dear_day/app/state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The only thing in the app that repeats by itself is its clock, once a minute. It costs battery only while it is seen.
void main() {
  testWidgets('the clock ticks once a minute on screen, and rests in the background', (tester) async {
    var asked = 0;
    final start = DateTime(2026, 12, 29, 9, 40, 30);
    final begun = tester.binding.clock.now();
    DateTime now() {
      asked++;
      return start.add(tester.binding.clock.now().difference(begun));
    }

    Future<void> go(List<AppLifecycleState> states) async {
      for (final s in states) {
        tester.binding.handleAppLifecycleStateChanged(s);
        await tester.pump();
      }
    }

    final seen = <String>[];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [nowSource.overrideWithValue(now)],
        child: Consumer(
          builder: (context, ref, _) {
            final t = ref.watch(clockProvider);
            seen.add('${t.hour}:${t.minute}');
            return const SizedBox();
          },
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 31));
    await tester.pump(const Duration(seconds: 60));
    expect(seen, ['9:40', '9:41', '9:42']);

    await go([AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]);
    asked = 0;
    for (var i = 0; i < 180; i++) {
      await tester.pump(const Duration(minutes: 1));
    }
    expect(asked, 0, reason: 'three hours in the background');

    await go([AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await tester.pump();
    expect(seen.last, '12:42', reason: 'right at once when it comes back');
    await tester.pumpWidget(const SizedBox());
  });
}
