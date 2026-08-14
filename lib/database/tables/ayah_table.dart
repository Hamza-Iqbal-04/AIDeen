import 'package:drift/drift.dart';
import 'surah_table.dart';

@DataClassName('Ayah')
class AyahTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surahId => integer().customConstraint('REFERENCES surah_table(id)')();
  IntColumn get verseNumber => integer()();
  TextColumn get textArabic => text()();
  TextColumn get textEnglish => text().nullable()();
  IntColumn get juz => integer()();
  IntColumn get page => integer().nullable()();
}