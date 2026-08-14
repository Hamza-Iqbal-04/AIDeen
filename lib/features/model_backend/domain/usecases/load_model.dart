import '../entities/model_settings.dart';
import '../entities/sampling_params.dart';
import '../repositories/model_repository.dart';

class LoadModel {
  final ModelRepository _repository;

  LoadModel(this._repository);

  Future<ModelProfile> call(String modelPath, {ModelSettings? settings, SamplingParams? samplingParams}) async {
    return _repository.loadModel(modelPath, settings: settings, samplingParams: samplingParams);
  }
}
