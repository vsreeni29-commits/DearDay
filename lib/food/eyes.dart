import 'rules/dishes.dart';
import 'rules/picture.dart';

/// Names the dish in a picture, on the device itself. No picture may ever leave it.
abstract interface class Eyes {
  /// Whether this device can do it.
  bool get open;

  /// The five most likely dishes, the best first. With [box] only that part of the picture counts.
  Future<List<Dish>> look(Pixels picture, {Box box});

  /// Gives back the memory the model needs. The next look takes a moment longer.
  Future<void> rest();
}

/// For the browser preview.
class NoEyes implements Eyes {
  const NoEyes();
  @override
  bool get open => false;
  @override
  Future<List<Dish>> look(Pixels picture, {Box box = Box.whole}) async => const [];
  @override
  Future<void> rest() async {}
}
