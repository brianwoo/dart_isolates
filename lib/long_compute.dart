Future<int> longCompute(int seconds) async {
  print('Starting async operation (will take $seconds seconds)...');

  // This line pauses the function but does NOT block the main program thread.
  await Future.delayed(Duration(seconds: seconds));

  print('Async operation finished!');
  return seconds;
}
