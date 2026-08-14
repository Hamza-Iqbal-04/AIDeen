import '../repositories/model_repository.dart';

class TokenizeText {
  final ModelRepository _repository;

  TokenizeText(this._repository);

  Future<List<int>> call(String text) async {
    return _repository.tokenize(text);
  }

  Future<String> detokenize(List<int> tokens) async {
    return _repository.detokenize(tokens);
  }

  Future<int> count(String text) async {
    return _repository.countTokens(text);
  }
}
