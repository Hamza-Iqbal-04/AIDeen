// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

Future<String> fetchUrl(String url) async {
  final client = HttpClient();
  final request = await client.getUrl(Uri.parse(url));
  final response = await request.close();
  final body = await response.transform(utf8.decoder).join();
  client.close();
  return body;
}

void main() async {
  print('Fetching complete Quran dataset (Arabic Uthmani & English Sahih)...');
  final arBody = await fetchUrl('https://api.alquran.cloud/v1/quran/quran-uthmani');
  final enBody = await fetchUrl('https://api.alquran.cloud/v1/quran/en.sahih');

  final arJson = jsonDecode(arBody)['data']['surahs'] as List;
  final enJson = jsonDecode(enBody)['data']['surahs'] as List;

  print('Arabic Surahs: ${arJson.length}, English Surahs: ${enJson.length}');

  // Map: key "surah:ayah" -> [arabicText, englishTranslation]
  final Map<String, List<String>> compactQuran = {};
  int totalVerses = 0;

  for (int s = 0; s < arJson.length; s++) {
    final surahNum = arJson[s]['number'];
    final arAyahs = arJson[s]['ayahs'] as List;
    final enAyahs = enJson[s]['ayahs'] as List;

    for (int a = 0; a < arAyahs.length; a++) {
      final ayahNum = arAyahs[a]['numberInSurah'];
      final arText = arAyahs[a]['text'];
      final enText = enAyahs[a]['text'];
      compactQuran['$surahNum:$ayahNum'] = [arText, enText];
      totalVerses++;
    }
  }

  print('Total verses packed: $totalVerses');
  final targetDir = Directory('assets/data');
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  final targetFile = File('assets/data/quran_compact.json');
  final jsonString = jsonEncode(compactQuran);
  await targetFile.writeAsString(jsonString, flush: true);

  print('Successfully wrote assets/data/quran_compact.json (${(jsonString.length / 1024 / 1024).toStringAsFixed(2)} MB)');
}
