import 'package:drift/drift.dart';


@DataClassName('Tafsir')
class TafsirTable extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ayahId => integer().customConstraint('REFERENCES ayah_table(id)')();
  TextColumn get scholarId => text()();
  TextColumn get tafsirText => text().named('text')();
}