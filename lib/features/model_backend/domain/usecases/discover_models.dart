import '../entities/model_info.dart';
import '../repositories/model_repository.dart';

class DiscoverModels {
  final ModelRepository _repository;

  DiscoverModels(this._repository);

  Future<List<ModelInfo>> call() async {
    return _repository.discoverModels();
  }
}
