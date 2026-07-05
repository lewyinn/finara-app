import '../../../core/database/database_helper.dart';
import '../../../models/transaction.dart';
import '../../../models/category.dart';
import '../../../models/account.dart';

class TrackingRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<List<TransactionModel>> getTransactions() async {
    final db = await dbHelper.database;
    final res = await db.query(DatabaseHelper.tableTransactions, orderBy: 'date DESC');
    return res.map((m) => TransactionModel.fromMap(m)).toList();
  }

  Future<int> addTransaction(TransactionModel transaction) async {
    final db = await dbHelper.database;
    return await db.insert(DatabaseHelper.tableTransactions, transaction.toMap());
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await dbHelper.database;
    return await db.update(
      DatabaseHelper.tableTransactions,
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<AppCategory>> getCategories() async {
    final db = await dbHelper.database;
    final res = await db.query(DatabaseHelper.tableCategories);
    return res.map((m) => AppCategory.fromMap(m)).toList();
  }

  Future<int> addCategory(AppCategory category) async {
    final db = await dbHelper.database;
    return await db.insert(DatabaseHelper.tableCategories, category.toMap());
  }

  Future<int> updateCategory(AppCategory category) async {
    final db = await dbHelper.database;
    return await db.update(
      DatabaseHelper.tableCategories,
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableCategories,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Account>> getAccounts() async {
    final db = await dbHelper.database;
    final res = await db.query(DatabaseHelper.tableAccounts);
    return res.map((m) => Account.fromMap(m)).toList();
  }

  Future<int> addAccount(Account account) async {
    final db = await dbHelper.database;
    return await db.insert(DatabaseHelper.tableAccounts, account.toMap());
  }

  Future<int> updateAccount(Account account) async {
    final db = await dbHelper.database;
    return await db.update(
      DatabaseHelper.tableAccounts,
      account.toMap(),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<int> deleteAccount(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      DatabaseHelper.tableAccounts,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
