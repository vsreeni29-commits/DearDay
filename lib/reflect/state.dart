import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/state.dart';
import '../core/day_time.dart';
import 'rules/reflection.dart';
import 'store.dart';

final reflectionStore = Provider((ref) => ReflectionStore(ref.watch(platformProvider).db));
final dayReflections = StreamProvider.autoDispose.family<List<Reflection>, Day>((ref, day) => ref.watch(reflectionStore).watch(day));
final anyReflections = StreamProvider<bool>((ref) => ref.watch(reflectionStore).watchAny());
