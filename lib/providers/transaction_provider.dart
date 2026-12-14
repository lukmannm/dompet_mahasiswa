import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';

const expenseCategories = ['Makanan', 'Transportasi', 'Kuliah', 'Lainnya'];
const incomeCategories = ['Uang Saku', 'Beasiswa', 'Gaji', 'Lainnya'];

class TransactionProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;
  List<Trx> items = [];
  Map<String, int> settings = {};

  bool get isDark => (settings['dark'] ?? 1) == 1;
  int budgetOf(String category) => settings['budget_$category'] ?? 0;

  int total(Iterable<Trx> list, {required bool income}) => list
      .where((t) => t.isIncome == income)
      .fold(0, (sum, t) => sum + t.amount);

  int get balance =>
      total(items, income: true) - total(items, income: false);

  List<Trx> byMonth(DateTime m) => items
      .where((t) => t.date.year == m.year && t.date.month == m.month)
      .toList();

  int spent(String category, DateTime m) => total(
      byMonth(m).where((t) => t.category == category),
      income: false);

  Future<void> load() async {
    items = await _db.getAll();
    settings = await _db.getSettings();
    notifyListeners();
  }

  Future<void> save(Trx t) async {
    await _db.save(t);
    await load();
  }

  Future<void> delete(int id) async {
    await _db.delete(id);
    await load();
  }

  Future<void> setSetting(String k, int v) async {
    await _db.setSetting(k, v);
    await load();
  }
}
