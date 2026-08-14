class VoiceAlreadyExistsException implements Exception {
  final String voiceId;
  final String existingName;

  const VoiceAlreadyExistsException(this.voiceId, this.existingName);

  @override
  String toString() =>
      'VoiceAlreadyExistsException: A voice with ID "$voiceId" ($existingName) already exists.';
}
