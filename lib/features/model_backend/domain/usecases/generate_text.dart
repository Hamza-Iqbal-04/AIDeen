import '../entities/sampling_params.dart';
import '../repositories/model_repository.dart';

class GenerateText {
  final ModelRepository _repository;

  GenerateText(this._repository);

  Stream<String> call(String prompt, SamplingParams params) {
    return _repository.generate(prompt, params);
  }

  Future<void> stop() async {
    return _repository.stopGeneration();
  }
}
