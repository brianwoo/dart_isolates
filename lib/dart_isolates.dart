import 'dart:isolate';

import 'package:dart_isolates/long_compute.dart';

void main(List<String> arguments) async {
  // Async operation (still sharing the same thread as the main program)
  int result = await longCompute(10);
  print('Result from async: $result');

  // Single-use isolate for short-lived computation (separate thread)
  result = await Isolate.run(() => longCompute(10));
  print('Result from isolate: $result');
}
