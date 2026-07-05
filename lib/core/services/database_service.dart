import 'package:sqflite/sqflite.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/income_model.dart';
import '../models/investment_model.dart';
import '../models/reminder_model.dart';
import '../models/user_settings_model.dart';

class DatabaseService {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = '$dbPath/paiso.db';
    final db = await openDatabase(path, version: 6, onCreate: _createTables, onUpgrade: _onUpgrade);
    try {
      await db.execute('ALTER TABLE chat_messages ADD COLUMN session_id INTEGER DEFAULT 1');
    } catch (_) {}
    return db;
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 5) {
      for (final col in ['pin']) {
        try {
          await db.execute('ALTER TABLE user_settings ADD COLUMN $col TEXT');
        } catch (_) {}
      }
    }
    if (oldVersion < 6) {
      try {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS chat_sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL DEFAULT 'New Chat',
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      } catch (_) {}
      try {
        await db.execute('ALTER TABLE chat_messages ADD COLUMN session_id INTEGER DEFAULT 1');
      } catch (_) {}
    }
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL,
        notes TEXT,
        merchant TEXT,
        type TEXT NOT NULL,
        paymentMethod TEXT,
        tags TEXT,
        referenceNumber TEXT,
        isArchived INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        budget_limit REAL NOT NULL,
        spent REAL NOT NULL DEFAULT 0,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE incomes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        source TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        isRecurring INTEGER NOT NULL DEFAULT 0,
        salaryDay INTEGER,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE investments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        type TEXT NOT NULL,
        notes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        amount REAL NOT NULL,
        dueDate TEXT NOT NULL,
        category TEXT NOT NULL,
        notes TEXT,
        isPaid INTEGER NOT NULL DEFAULT 0,
        repeat TEXT NOT NULL DEFAULT 'none',
        notificationsEnabled INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE user_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL DEFAULT '',
        currency TEXT NOT NULL DEFAULT 'INR',
        monthlyIncome REAL NOT NULL DEFAULT 0,
        salaryDay INTEGER NOT NULL DEFAULT 1,
        monthlyBudget REAL NOT NULL DEFAULT 0,
        smsSyncEnabled INTEGER NOT NULL DEFAULT 0,
        biometricEnabled INTEGER NOT NULL DEFAULT 0,
        groqApiKey TEXT,
        groqModel TEXT,
        themeMode TEXT NOT NULL DEFAULT 'system',
        notificationsEnabled INTEGER NOT NULL DEFAULT 1,
        onboardingComplete INTEGER NOT NULL DEFAULT 0,
        pin TEXT,
        customCategories TEXT,
        customTransactionTypes TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER DEFAULT 1,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS chat_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL DEFAULT 'New Chat',
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');
    await db.execute('INSERT INTO chat_sessions (id, title, createdAt, updatedAt) VALUES (1, \'New Chat\', \'${DateTime.now().toIso8601String()}\', \'${DateTime.now().toIso8601String()}\')');
    await db.execute(
        'CREATE INDEX idx_tx_date ON transactions(date)');
    await db.execute(
        'CREATE INDEX idx_tx_type ON transactions(type)');
  }

  // Transactions
  Future<List<TransactionModel>> getTransactions({bool includeArchived = false}) async {
    final db = await database;
    final where = includeArchived ? '' : 'WHERE isArchived = 0';
    final rows = await db.rawQuery('SELECT * FROM transactions $where ORDER BY date DESC');
    return rows.map((r) => TransactionModel.fromMap(r)).toList();
  }

  Future<List<TransactionModel>> getTransactionsByDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final rows = await db.query('transactions',
        where: 'date >= ? AND date <= ? AND isArchived = 0',
        whereArgs: [start.toIso8601String(), end.toIso8601String()],
        orderBy: 'date DESC');
    return rows.map((r) => TransactionModel.fromMap(r)).toList();
  }

  Future<List<TransactionModel>> getTransactionsByMonth(int month, int year) async {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    return getTransactionsByDateRange(start, end);
  }

  Future<double> getTotalByType(String type, int month, int year) async {
    final txs = await getTransactionsByMonth(month, year);
    return txs.where((t) => t.type == type).fold<double>(0, (s, t) => s + t.amount);
  }

  Future<double> getTotalSpent(int month, int year) async {
    final txs = await getTransactionsByMonth(month, year);
    return txs.where((t) => t.type == 'debit' || t.type == 'emi').fold<double>(0, (s, t) => s + t.amount);
  }

  Future<double> getTotalIncome(int month, int year) async {
    final txs = await getTransactionsByMonth(month, year);
    return txs.where((t) => t.type == 'credit' || t.type == 'salary').fold<double>(0, (s, t) => s + t.amount);
  }

  Future<void> saveTransaction(TransactionModel tx) async {
    final db = await database;
    final map = tx.toMap();
    if (tx.id != null) {
      await db.update('transactions', map, where: 'id = ?', whereArgs: [tx.id]);
    } else {
      map.remove('id');
      tx.id = await db.insert('transactions', map);
    }
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> archiveTransaction(int id) async {
    final db = await database;
    await db.update('transactions', {'isArchived': 1}, where: 'id = ?', whereArgs: [id]);
  }

  // Budgets
  Future<List<BudgetModel>> getBudgets(int month, int year) async {
    final db = await database;
    final rows = await db.query('budgets', where: 'month = ? AND year = ?', whereArgs: [month, year]);
    return rows.map((r) => BudgetModel.fromMap(r)).toList();
  }

  Future<void> saveBudget(BudgetModel b) async {
    final db = await database;
    final map = b.toMap();
    if (b.id != null) {
      await db.update('budgets', map, where: 'id = ?', whereArgs: [b.id]);
    } else {
      map.remove('id');
      b.id = await db.insert('budgets', map);
    }
  }

  Future<void> deleteBudget(int id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateBudgetSpent(int month, int year) async {
    final txs = await getTransactionsByMonth(month, year);
    final spentByCategory = <String, double>{};
    for (final tx in txs) {
      if (tx.type == 'debit' || tx.type == 'emi') {
        spentByCategory[tx.category] = (spentByCategory[tx.category] ?? 0) + tx.amount;
      }
    }
    final budgets = await getBudgets(month, year);
    for (final b in budgets) {
      b.spent = b.category == 'overall'
          ? spentByCategory.values.fold<double>(0, (a, b) => a + b)
          : (spentByCategory[b.category] ?? 0);
      await saveBudget(b);
    }
  }

  // Income
  Future<List<IncomeModel>> getIncome() async {
    final db = await database;
    final rows = await db.query('incomes', orderBy: 'date DESC');
    return rows.map((r) => IncomeModel.fromMap(r)).toList();
  }

  Future<List<IncomeModel>> getIncomeByMonth(int month, int year) async {
    final db = await database;
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 0, 23, 59, 59);
    final rows = await db.query('incomes',
        where: 'date >= ? AND date <= ?', whereArgs: [start.toIso8601String(), end.toIso8601String()]);
    return rows.map((r) => IncomeModel.fromMap(r)).toList();
  }

  Future<double> getTotalIncomeAmount(int month, int year) async {
    final items = await getIncomeByMonth(month, year);
    return items.fold<double>(0, (s, i) => s + i.amount);
  }

  Future<void> saveIncome(IncomeModel i) async {
    final db = await database;
    final map = i.toMap();
    if (i.id != null) {
      await db.update('incomes', map, where: 'id = ?', whereArgs: [i.id]);
    } else {
      map.remove('id');
      i.id = await db.insert('incomes', map);
    }
  }

  Future<void> deleteIncome(int id) async {
    final db = await database;
    await db.delete('incomes', where: 'id = ?', whereArgs: [id]);
  }

  // Investments
  Future<List<InvestmentModel>> getInvestments() async {
    final db = await database;
    final rows = await db.query('investments', orderBy: 'date DESC');
    return rows.map((r) => InvestmentModel.fromMap(r)).toList();
  }

  Future<double> getTotalInvested() async {
    final items = await getInvestments();
    return items.fold<double>(0, (s, i) => s + i.amount);
  }

  Future<void> saveInvestment(InvestmentModel i) async {
    final db = await database;
    final map = i.toMap();
    if (i.id != null) {
      await db.update('investments', map, where: 'id = ?', whereArgs: [i.id]);
    } else {
      map.remove('id');
      i.id = await db.insert('investments', map);
    }
  }

  Future<void> deleteInvestment(int id) async {
    final db = await database;
    await db.delete('investments', where: 'id = ?', whereArgs: [id]);
  }

  // Reminders
  Future<List<ReminderModel>> getReminders() async {
    final db = await database;
    final rows = await db.query('reminders', orderBy: 'dueDate ASC');
    return rows.map((r) => ReminderModel.fromMap(r)).toList();
  }

  Future<List<ReminderModel>> getUpcomingReminders({int days = 7}) async {
    final db = await database;
    final now = DateTime.now();
    final end = now.add(Duration(days: days));
    final rows = await db.query('reminders',
        where: 'dueDate >= ? AND dueDate <= ? AND isPaid = 0',
        whereArgs: [now.toIso8601String(), end.toIso8601String()],
        orderBy: 'dueDate ASC');
    return rows.map((r) => ReminderModel.fromMap(r)).toList();
  }

  Future<void> saveReminder(ReminderModel r) async {
    final db = await database;
    final map = r.toMap();
    if (r.id != null) {
      await db.update('reminders', map, where: 'id = ?', whereArgs: [r.id]);
    } else {
      map.remove('id');
      r.id = await db.insert('reminders', map);
    }
  }

  Future<void> deleteReminder(int id) async {
    final db = await database;
    await db.delete('reminders', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markReminderPaid(int id) async {
    final db = await database;
    await db.update('reminders', {'isPaid': 1}, where: 'id = ?', whereArgs: [id]);
  }

  // User settings
  Future<UserSettingsModel?> getSettings() async {
    final db = await database;
    final rows = await db.query('user_settings', orderBy: 'id DESC', limit: 1);
    if (rows.isEmpty) return null;
    return UserSettingsModel.fromMap(rows.first);
  }

  Future<void> saveSettings(UserSettingsModel s) async {
    final db = await database;
    final map = s.toMap();
    if (s.id != null) {
      await db.update('user_settings', map, where: 'id = ?', whereArgs: [s.id]);
    } else {
      map.remove('id');
      s.id = await db.insert('user_settings', map);
    }
  }

  Future<List<Map<String, String>>> getChatMessages({int? sessionId}) async {
    final db = await database;
    final rows = sessionId != null
        ? await db.query('chat_messages', where: 'session_id = ?', whereArgs: [sessionId], orderBy: 'createdAt ASC')
        : await db.query('chat_messages', orderBy: 'createdAt ASC');
    return rows.map((r) => {
      'role': r['role'] as String,
      'content': r['content'] as String,
    }).toList();
  }

  Future<void> saveChatMessage(String role, String content, {int? sessionId}) async {
    final db = await database;
    await db.insert('chat_messages', {
      'role': role,
      'content': content,
      'session_id': sessionId ?? 1,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> clearChatMessages({int? sessionId}) async {
    final db = await database;
    if (sessionId != null) {
      await db.delete('chat_messages', where: 'session_id = ?', whereArgs: [sessionId]);
    } else {
      await db.delete('chat_messages');
    }
  }

  Future<List<Map<String, dynamic>>> getChatSessions() async {
    final db = await database;
    return db.query('chat_sessions', orderBy: 'updatedAt DESC');
  }

  Future<int> createChatSession({String title = 'New Chat'}) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    return db.insert('chat_sessions', {
      'title': title,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<void> updateChatSessionTitle(int id, String title) async {
    final db = await database;
    await db.update('chat_sessions', {'title': title, 'updatedAt': DateTime.now().toIso8601String()}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteChatSession(int id) async {
    final db = await database;
    await db.delete('chat_messages', where: 'session_id = ?', whereArgs: [id]);
    await db.delete('chat_sessions', where: 'id = ?', whereArgs: [id]);
  }
}
