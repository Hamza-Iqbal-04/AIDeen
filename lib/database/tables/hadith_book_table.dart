import 'package:drift/drift.dart';
import 'hadith_collection_table.dart';

@DataClassName('HadithBook')
class HadithBookTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get collectionId => text().customConstraint('REFERENCES hadith_collection_table(id)')();
  IntColumn get bookNumber => integer()();
  TextColumn get nameArabic => text()();
  TextColumn get nameEnglish => text().nullable()();
}