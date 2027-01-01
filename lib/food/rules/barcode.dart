/// The numbers below the lines on a packet: EAN-13, EAN-8 and the American UPC-A.
abstract final class Barcode {
  /// The digits of a code, or null when the last one says that something was read or typed wrong.
  static String? read(String text) {
    final code = text.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^(\d{8}|\d{12}|\d{13})$').hasMatch(code)) return null;
    var sum = 0;
    for (var i = 1; i < code.length; i++) {
      sum += int.parse(code[code.length - 1 - i]) * (i.isOdd ? 3 : 1);
    }
    if ((10 - sum % 10) % 10 != int.parse(code[code.length - 1])) return null;
    return code.length == 12 ? '0$code' : code;
  }
}
