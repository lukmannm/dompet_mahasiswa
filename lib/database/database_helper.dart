import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class Trx {
  final int? id;
  final String title, category;
  final int amount;
  final bool isIncome;
  final DateTime date;

  const Trx({
    this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'isIncome': isIncome ? 1 : 0,
        'date': date.toIso8601String(),
      };

  factory Trx.fromMap(Map<String, Object?> m) => Trx(
        id: m['id'] as int,
        title: m['title'] as String,
        category: m['category'] as String,
        amount: m['amount'] as int,
        isIncome: m['isIncome'] == 1,
        date: DateTime.parse(m['date'] as String),
      );
}

class DatabaseHelper {
  DatabaseHelper._();
  static final instance = DatabaseHelper._();
  Future<Database>? _db;

  Future<Database> get db => _db ??= _open();

  Future<Database> _open() async => openDatabase(
        join(await getDatabasesPath(), 'dompet.db'),
        version: 1,
        onCreate: (db, _) async {
          await db.execute(
              'CREATE TABLE trx(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, category TEXT, amount INTEGER, isIncome INTEGER, date TEXT)');
          await db.execute(
              'CREATE TABLE settings(k TEXT PRIMARY KEY, v INTEGER)');
        },
      );

  Future<List<Trx>> getAll() async {
    final rows = await (await db).query('trx', orderBy: 'date DESC, id DESC');
    return rows.map(Trx.fromMap).toList();
  }

  // id null = tambah baru, id sudah ada = edit
  Future<void> save(Trx t) async => (await db)
      .insert('trx', t.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> delete(int id) async =>
      (await db).delete('trx', where: 'id = ?', whereArgs: [id]);

  Future<Map<String, int>> getSettings() async {
    final rows = await (await db).query('settings');
    return {for (final r in rows) r['k'] as String: r['v'] as int};
  }

  Future<void> setSetting(String k, int v) async => (await db).insert(
      'settings', {'k': k, 'v': v},
      conflictAlgorithm: ConflictAlgorithm.replace);
}
