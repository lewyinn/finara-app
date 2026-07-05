import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static const _databaseName = "finara_db.db";
  static const _databaseVersion = 2;

  // Tables
  static const tableAccounts = 'Accounts';
  static const tableCategories = 'Categories';
  static const tableTransactions = 'Transactions';
  static const tableBudgets = 'Budgets';
  static const tableMonthlyInsights = 'Monthly_Insights';

  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onConfigure: _onConfigure,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onConfigure(Database db) async {
    // Enable foreign keys
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute("ALTER TABLE Accounts ADD COLUMN icon TEXT NOT NULL DEFAULT 'wallet'");
      } catch (_) {}
    }
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableAccounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance REAL NOT NULL DEFAULT 0.0,
        icon TEXT NOT NULL DEFAULT 'wallet'
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCategories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL, -- 'income' or 'expense'
        icon TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableTransactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        date TEXT NOT NULL, -- ISO8601 string
        cat_id INTEGER NOT NULL,
        acc_id INTEGER NOT NULL,
        note TEXT,
        FOREIGN KEY (cat_id) REFERENCES $tableCategories (id) ON DELETE RESTRICT,
        FOREIGN KEY (acc_id) REFERENCES $tableAccounts (id) ON DELETE RESTRICT
      )
    ''');

    // Trigger to update account balance
    await db.execute('''
      CREATE TRIGGER update_balance_after_insert
      AFTER INSERT ON $tableTransactions
      BEGIN
        UPDATE $tableAccounts
        SET balance = balance + (
          CASE 
            WHEN (SELECT type FROM $tableCategories WHERE id = NEW.cat_id) = 'income' THEN NEW.amount
            ELSE -NEW.amount
          END
        )
        WHERE id = NEW.acc_id;
      END;
    ''');

    await db.execute('''
      CREATE TRIGGER update_balance_after_delete
      AFTER DELETE ON $tableTransactions
      BEGIN
        UPDATE $tableAccounts
        SET balance = balance - (
          CASE 
            WHEN (SELECT type FROM $tableCategories WHERE id = OLD.cat_id) = 'income' THEN OLD.amount
            ELSE -OLD.amount
          END
        )
        WHERE id = OLD.acc_id;
      END;
    ''');

    await db.execute('''
      CREATE TRIGGER update_balance_after_update
      AFTER UPDATE ON $tableTransactions
      BEGIN
        -- Revert old amount
        UPDATE $tableAccounts
        SET balance = balance - (
          CASE 
            WHEN (SELECT type FROM $tableCategories WHERE id = OLD.cat_id) = 'income' THEN OLD.amount
            ELSE -OLD.amount
          END
        )
        WHERE id = OLD.acc_id;

        -- Apply new amount
        UPDATE $tableAccounts
        SET balance = balance + (
          CASE 
            WHEN (SELECT type FROM $tableCategories WHERE id = NEW.cat_id) = 'income' THEN NEW.amount
            ELSE -NEW.amount
          END
        )
        WHERE id = NEW.acc_id;
      END;
    ''');

    await db.execute('''
      CREATE TABLE $tableBudgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cat_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        FOREIGN KEY (cat_id) REFERENCES $tableCategories (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableMonthlyInsights (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        ai_response TEXT NOT NULL
      )
    ''');

    // Insert default data
    await _insertDefaultData(db);
  }

  Future<void> _insertDefaultData(Database db) async {
    // Accounts
    await db.insert(tableAccounts, {'name': 'Cash', 'balance': 0.0, 'icon': 'cash'});
    await db.insert(tableAccounts, {'name': 'Bank', 'balance': 0.0, 'icon': 'card'});

    // Categories (Income)
    await db.insert(tableCategories, {'name': 'Gaji', 'type': 'income', 'icon': 'attach_money'});
    
    // Categories (Expense)
    await db.insert(tableCategories, {'name': 'Makanan', 'type': 'expense', 'icon': 'restaurant'});
    await db.insert(tableCategories, {'name': 'Transportasi', 'type': 'expense', 'icon': 'directions_car'});
    await db.insert(tableCategories, {'name': 'Hiburan', 'type': 'expense', 'icon': 'movie'});
  }

  // A method to replace the entire database with a backup file
  Future<void> replaceDatabase(String backupPath) async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    
    File backupFile = File(backupPath);
    await backupFile.copy(path);
  }

  // Method to completely clear/reset database
  Future<void> clearDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
    // Reopen/recreate database
    _database = await _initDatabase();
  }
}
