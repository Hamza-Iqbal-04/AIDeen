import 'dart:io';

void main() async {
  final process = await Process.run('flutter', ['test', 'test/story_knowledge_generator_test.dart']);
  print(process.stdout);
  print(process.stderr);
}
