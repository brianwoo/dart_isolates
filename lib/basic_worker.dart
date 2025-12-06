import 'dart:async';
import 'dart:isolate';

import 'package:dart_isolates/long_compute.dart';

void main() async {
  final worker = BasicWorker();
  await worker.spawn();
  await worker.sendToWorker(10);
}

// Long-lived isolate (separate thread)
// Note:
// One ReceivePort can have multiple SendPorts
// One SendPort can only have one ReceivePort

// Setup 2-way communication between isolates:
// Create a ReceivePort in the main isolate. The SendPort is created automatically as a property on the ReceivePort.
// Spawn the worker isolate with Isolate.spawn()
// Pass a reference to ReceivePort.sendPort as the first message to the worker isolate.
// Create another new ReceivePort in the worker isolate.
// Pass a reference to the worker isolate's ReceivePort.sendPort as the first message back to the main isolate

class BasicWorker {
  late SendPort _workerSendPort;
  final Completer<void> _isolateReady = Completer.sync();

  Future<void> spawn() async {
    final receivePort = ReceivePort();
    receivePort.listen(_handleResponsesFromWorkerIsolate);
    await Isolate.spawn(_startWorkerIsolate, receivePort.sendPort);
  }

  void _handleResponsesFromWorkerIsolate(dynamic message) {
    if (message is SendPort) {
      print('SendPort received from worker isolate');
      _workerSendPort = message;
      _isolateReady.complete();
    } else if (message is int) {
      print('Received result from worker isolate: $message');
    }
  }

  static void _startWorkerIsolate(SendPort port) {
    final receivePort = ReceivePort();
    port.send(receivePort.sendPort);

    receivePort.listen((dynamic message) async {
      if (message is int) {
        int result = await longCompute(message);
        port.send(result);
      }
    });
  }

  Future<void> sendToWorker(int message) async {
    await _isolateReady.future;
    _workerSendPort.send(message);
  }
}
