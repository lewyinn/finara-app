import '../../../core/database/database_helper.dart';
import '../../../models/budget.dart';

class BudgetRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<List<Budget>> getBudgetsForMonth(int month, int year) async {
    final db = await dbHelper.database;
    final res = await db.query(
      DatabaseHelper.tableBudgets,
      where: 'month = ? AND year = ?',
      whereArgs: [month, year],
    );
    return res.map((m) => Budget.fromMap(m)).toList();
  }

  Future<int> upsertBudget(Budget budget) async {
    final db = await dbHelper.database;
    // Check if exists
    final existing = await db.query(
      DatabaseHelper.tableBudgets,
      where: 'cat_id = ? AND month = ? AND year = ?',
      whereArgs: [budget.categoryId, budget.month, budget.year],
    );

    if (existing.isNotEmpty) {
      // update
      return await db.update(
        DatabaseHelper.tableBudgets,
        budget.toMap(),
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      // insert
      return await db.insert(DatabaseHelper.tableBudgets, budget.toMap());
    }
  }

  Future<int> deleteBudget(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableBudgets,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
