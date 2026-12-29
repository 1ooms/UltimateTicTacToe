import 'dart:async';
import 'dart:developer' as developer;

/// How long one startup step may take before the app opens without it.
const Duration defaultStartupStepTimeout = Duration(seconds: 10);

/// Runs one startup step, such as starting Firebase or the sound engine, so
/// that a failure cannot stop the app from opening.
///
/// Returns `true` when [step] completed. When it throws, or takes longer than
/// [timeout], the problem is logged and `false` is returned. The app then
/// opens without that service instead of crashing or staying on the splash
/// screen.
Future<bool> runStartupStep(
  String name,
  Future<void> Function() step, {
  Duration timeout = defaultStartupStepTimeout,
}) async {
  // Startup must survive any failure, including errors from native plugins
  // that are not Exceptions, so everything is caught and logged here.
  try {
    await step().timeout(timeout);
    return true;
  } catch (error, stackTrace) {
    developer.log(
      'Startup step "$name" failed; continuing without it',
      name: 'Startup',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
    return false;
  }
}
