import 'dart:math' as math;

/// The paper is measured in its own units, so words and ink keep their places however large it is shown.
const lineHeight = 32.0, textSize = 19.3;

/// How wide the paper is. On a device that turns, it is the same both ways.
double paperWidth(double screenWidth, double screenHeight, double textScale, {required bool turns}) =>
    ((turns ? math.min(screenWidth, screenHeight) : screenWidth / 1.2) / textScale).clamp(200, 1000).toDouble();

/// Where the red margin line is, where the words start, and how much room they have.
double marginAt(double paper) => (paper * .107).clamp(16, 106).toDouble();
double textLeft(double paper) => marginAt(paper) + (paper * .018).clamp(5, 18);
double textWidth(double paper) => paper - textLeft(paper) - (paper * .065).clamp(12, 64);

/// How large the paper is shown. It fills the screen as long as its text is neither tiny nor huge.
double paperScale(double paper, double screenWidth, double textScale) =>
    (screenWidth / paper).clamp(.75 * textScale, 1.6 * textScale).toDouble();

/// How many lines the paper has, so there is always empty paper below the last word and the last stroke.
/// [text] counts the lines with words, [ink] is where the ink ends, [room] is what the screen shows at once.
int paperLines({required int text, required double ink, required double room}) {
  final screen = math.max(1, room ~/ lineHeight), used = math.max(text, (ink / lineHeight).ceil());
  return math.max(screen, used + (used == 0 ? 0 : math.max(3, (screen / 2).ceil())));
}

/// What was written, without the empty lines below it.
String written(String text) => text.replaceFirst(RegExp(r'\s+$'), '');

/// Adds empty lines below the words, so a pen can write on any of them. [lines] counts the lines a text takes.
/// Only empty lines at the very end come and go. A space after the last word stays, or the cursor behind it
/// would find itself on the next line.
String fillPage(String text, int total, int Function(String text) lines) {
  final words = text.replaceFirst(RegExp(r'\n+$'), '');
  return words + '\n' * math.max(0, total - lines(words));
}
