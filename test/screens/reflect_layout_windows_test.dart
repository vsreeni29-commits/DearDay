import 'harness.dart';
import 'reflect_checks.dart';

/// In a file of its own: the app keeps its look, so after an Android test it would still look like Android.
void main() => reflectLayoutTests(windows);
