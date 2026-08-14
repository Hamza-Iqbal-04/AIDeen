import 'dart:async';
import 'dart:developer' as developer;

class GeneratorQueueManager {
  Future<void>? _lastTask;

  /// Enqueues an asynchronous function, executing it after all previously queued tasks complete.
  Future<T> queueTask<T>(Future<T> Function() task) {
    developer.log('Job added to queue.', name: 'GeneratorQueueManager');
    final nextTask = Completer<T>();
    final previousTask = _lastTask;
    _lastTask = nextTask.future;

    Future<void> run() async {
      try {
        if (previousTask != null) {
          await previousTask;
        }
      } catch (e, stack) {
        developer.log('Previous task threw an error, suppressing to avoid queue block.', error: e, stackTrace: stack, name: 'GeneratorQueueManager');
      }

      developer.log('Job dequeued.', name: 'GeneratorQueueManager');
      try {
        final result = await task();
        nextTask.complete(result);
      } catch (e, stack) {
        developer.log('Task executed with error.', error: e, stackTrace: stack, name: 'GeneratorQueueManager');
        nextTask.completeError(e, stack);
      } finally {
        if (_lastTask == nextTask.future) {
          developer.log('Queue idle.', name: 'GeneratorQueueManager');
        }
      }
    }

    run();
    return nextTask.future;
  }
}
