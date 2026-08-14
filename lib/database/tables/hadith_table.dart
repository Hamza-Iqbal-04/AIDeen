import 'package:drift/drift.dart';
import 'hadith_collection_table.dart';
import 'hadith_book_table.dart';

@DataClassName('Hadith')
class HadithTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get collectionId => text().customConstraint('REFERENCES hadith_collection_table(id)')();
  IntColumn get bookId => integer().customConstraint('REFERENCES hadith_book_table(id)')();
  TextColumn get hadithNumber => text()();
  TextColumn get textArabic => text()();
  TextColumn get textEnglish => text().nullable()();
  TextColumn get narrator => text().nullable()();
  TextColumn get grade => text().nullable()();
}