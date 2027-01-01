import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Why there is no picture from the camera.
enum CameraTrouble implements Exception { notAllowed, other }

/// Where pictures come from: the camera, or a file the owner chooses.
abstract interface class Pictures {
  /// Whether there is a camera this app can use.
  bool get camera;

  /// Starts the camera and asks for it the first time. Throws a [CameraTrouble].
  Future<LiveCamera> open();

  /// Lets the owner choose a picture. Null when nothing was chosen.
  Future<Uint8List?> choose();

  /// Lets the owner choose any other file.
  Future<Uint8List?> chooseFile();
}

/// A camera that is on.
abstract interface class LiveCamera {
  /// What it sees just now.
  Widget get view;

  /// The barcodes it comes across.
  Stream<String> get codes;

  /// Takes a picture. It is not kept anywhere but in the returned bytes.
  Future<Uint8List> shoot();
  Future<void> close();
}
