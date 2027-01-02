/// What came from listening.
sealed class Heard {
  const Heard();
}

/// The words so far. When [done], nothing more follows.
class Words extends Heard {
  const Words(this.text, {this.done = false});
  final String text;
  final bool done;
}

/// How loud it is just now, from 0 to 1.
class Loudness extends Heard {
  const Loudness(this.level);
  final double level;
}

/// Listening ended without words.
class Trouble extends Heard {
  const Trouble(this.why);
  final SpeechTrouble why;
}

enum SpeechTrouble { nothingHeard, notAllowed, noPackage, other }

/// Turns speech into text on the device itself. Nothing that is said may ever leave it.
abstract interface class SpeechDevice {
  /// Whether this device can do it at all.
  bool get available;

  /// Asks for the microphone the first time, then listens to one sentence. Cancelling the stream stops it.
  Stream<Heard> listen();

  /// Asks the device to get what it needs to understand speech without internet. False when it cannot.
  Future<bool> fetchPackage();
}

/// For devices that cannot understand speech by themselves.
class NoSpeech implements SpeechDevice {
  const NoSpeech();
  @override
  bool get available => false;
  @override
  Stream<Heard> listen() => Stream.value(const Trouble(SpeechTrouble.other));
  @override
  Future<bool> fetchPackage() async => false;
}
