import 'package:drift/drift.dart';

@DataClassName('Surah')
class SurahTable extends Table {
  IntColumn get id => integer()();
  TextColumn get nameArabic => text()();
  TextColumn get nameEnglish => text()();
  TextColumn get nameTranslated => text()();
  TextColumn get revelationType => text()();
  IntColumn get totalVerses => integer()();

  @override
  Set<Column> get primaryKey => {id};
}