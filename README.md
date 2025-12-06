# Dart Isolates

## 2 types of isolates

### 1. Single-use isolate
```
result = await Isolate.run(() => longCompute(10));
```

### 2. Long-lived isolate
Note:
- One ReceivePort can have multiple SendPorts
- One SendPort can only have one ReceivePort

Setup 2-way communication between isolates:
1. Create a ReceivePort in the main isolate. The SendPort is created automatically as a property on the ReceivePort.
2. Spawn the worker isolate with Isolate.spawn()
3. Pass a reference to ReceivePort.sendPort as the first message to the worker isolate.
4. Create another new ReceivePort in the worker isolate.
5. Pass a reference to the worker isolate's ReceivePort.sendPort as the first message back to the main isolate