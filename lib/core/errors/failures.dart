abstract class Failure {
  final String message;
  final dynamic error;
  final StackTrace? stackTrace;

  const Failure(this.message, {this.error, this.stackTrace});

  @override
  String toString() => '$runtimeType: $message';
}

class ModelFailure extends Failure {
  const ModelFailure(super.message, {super.error, super.stackTrace});
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message, {super.error, super.stackTrace});
}

class ParseFailure extends Failure {
  const ParseFailure(super.message, {super.error, super.stackTrace});
}

class TemplateFailure extends Failure {
  const TemplateFailure(super.message, {super.error, super.stackTrace});
}
