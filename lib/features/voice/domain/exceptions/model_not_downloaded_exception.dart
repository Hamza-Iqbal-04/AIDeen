class ModelNotDownloadedException implements Exception {
  final String modelId;
  final String message;

  ModelNotDownloadedException(this.modelId, [this.message = 'Model not downloaded']);

  @override
  String toString() => 'ModelNotDownloadedException: $message (modelId: $modelId)';
}
