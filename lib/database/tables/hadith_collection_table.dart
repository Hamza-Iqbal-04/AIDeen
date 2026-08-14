import 'package:drift/drift.dart';

@DataClassName('HadithCollection')
class HadithCollectionTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get totalHadith => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}