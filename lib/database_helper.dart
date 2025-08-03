import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'zendaily.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        due_date TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        frequency TEXT,
        streak INTEGER NOT NULL DEFAULT 0,
        last_done_date TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE routines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        start_time TEXT,
        end_time TEXT,
        days TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE journal (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        mood TEXT NOT NULL,
        note TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE moods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mood TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE user_stats (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        points INTEGER NOT NULL DEFAULT 0,
        level INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE badges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        is_unlocked INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE suggestions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category TEXT,
        content TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE breathing_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        time TEXT,
        duration INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE pomodoro_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        focus_time INTEGER
      )
    ''');

    await _prepopulateSuggestions(db);
  }

  Future<void> _prepopulateSuggestions(Database db) async {
    List<String> motivationalQuotes = [
      "The secret of getting ahead is getting started.",
      "Your limitation—it's only your imagination.",
      "Push yourself, because no one else is going to do it for you.",
      "Great things never come from comfort zones.",
      "Dream it. Wish it. Do it.",
      "Success doesn’t just find you. You have to go out and get it.",
      "The harder you work for something, the greater you’ll feel when you achieve it.",
      "Dream bigger. Do bigger.",
      "Don’t stop when you’re tired. Stop when you’re done.",
      "Wake up with determination. Go to bed with satisfaction.",
      "Do something today that your future self will thank you for.",
      "It’s going to be hard, but hard does not mean impossible.",
      "Don’t wait for opportunity. Create it.",
      "Sometimes we’re tested not to show our weaknesses, but to discover our strengths.",
      "The key to success is to focus on goals, not obstacles.",
      "Believe you can and you're halfway there.",
      "The only way to do great work is to love what you do.",
      "If you can dream it, you can achieve it.",
      "Strive for progress, not perfection.",
      "You are capable of more than you know.",
      "The future belongs to those who believe in the beauty of their dreams.",
      "The journey of a thousand miles begins with a single step.",
      "What you get by achieving your goals is not as important as what you become by achieving your goals.",
      "Act as if what you do makes a difference. It does.",
      "Success is not final, failure is not fatal: it is the courage to continue that counts.",
      "Hardships often prepare ordinary people for an extraordinary destiny.",
      "Believe in yourself and all that you are. Know that there is something inside you that is greater than any obstacle.",
      "Your positive action combined with positive thinking results in success.",
      "It is never too late to be what you might have been.",
      "Don't be pushed around by the fears in your mind. Be led by the dreams in your heart.",
      "The only limit to our realization of tomorrow will be our doubts of today.",
      "We may encounter many defeats but we must not be defeated.",
      "One day or day one. You decide.",
      "It always seems impossible until it's done.",
      "Start where you are. Use what you have. Do what you can.",
      "The secret to success is to know something nobody else knows.",
      "I find that the harder I work, the more luck I seem to have.",
      "Success is the sum of small efforts, repeated day-in and day-out.",
      "If you want to lift yourself up, lift up someone else.",
      "The best way to predict the future is to create it.",
      "You must do the things you think you cannot do.",
      "The difference between ordinary and extraordinary is that little extra.",
      "Your time is limited, don't waste it living someone else's life.",
      "The most difficult thing is the decision to act, the rest is merely tenacity.",
      "The best revenge is massive success.",
      "I am not a product of my circumstances. I am a product of my decisions.",
      "The mind is everything. What you think you become.",
      "Eighty percent of success is showing up.",
      "Winning isn’t everything, but wanting to win is.",
      "Either you run the day, or the day runs you.",
    ];

    for (String quote in motivationalQuotes) {
      await db.insert('suggestions', {
        'category': 'motivation',
        'content': quote,
      });
    }
  }

  // Task Methods
  Future<int> insertTask(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('tasks', row);
  }

  Future<List<Map<String, dynamic>>> queryAllTasks() async {
    Database db = await database;
    return await db.query('tasks');
  }

  Future<int> updateTask(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('tasks', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteTask(int id) async {
    Database db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  // Habit Methods
  Future<int> insertHabit(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('habits', row);
  }

  Future<List<Map<String, dynamic>>> queryAllHabits() async {
    Database db = await database;
    return await db.query('habits');
  }

  Future<int> updateHabit(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('habits', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteHabit(int id) async {
    Database db = await database;
    return await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  // Routine Methods
  Future<int> insertRoutine(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('routines', row);
  }

  Future<List<Map<String, dynamic>>> queryAllRoutines() async {
    Database db = await database;
    return await db.query('routines');
  }

  Future<int> updateRoutine(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('routines', row, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteRoutine(int id) async {
    Database db = await database;
    return await db.delete('routines', where: 'id = ?', whereArgs: [id]);
  }

  // Journal Methods
  Future<int> insertJournalEntry(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('journal', row);
  }

  Future<List<Map<String, dynamic>>> queryAllJournalEntries() async {
    Database db = await database;
    return await db.query('journal');
  }

  Future<Map<String, dynamic>?> queryJournalEntryByDate(String date) async {
    Database db = await database;
    List<Map<String, dynamic>> entries = await db.query(
      'journal',
      where: 'date = ?',
      whereArgs: [date],
    );
    if (entries.isNotEmpty) {
      return entries.first;
    }
    return null;
  }

  Future<int> updateJournalEntry(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('journal', row, where: 'id = ?', whereArgs: [id]);
  }

  // Suggestion Methods
  Future<Map<String, dynamic>> getRandomSuggestion() async {
    Database db = await database;
    var result = await db.query('suggestions', orderBy: 'RANDOM()', limit: 1);
    return result.first;
  }

  // Mood Methods
  Future<int> insertMood(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('moods', row);
  }

  Future<List<Map<String, dynamic>>> queryAllMoods() async {
    Database db = await database;
    return await db.query('moods');
  }

  // User Stats Methods
  Future<int> insertUserStats(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('user_stats', row);
  }

  Future<Map<String, dynamic>?> queryUserStats() async {
    Database db = await database;
    var result = await db.query('user_stats');
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> updateUserStats(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('user_stats', row, where: 'id = ?', whereArgs: [id]);
  }

  // Badge Methods
  Future<int> insertBadge(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('badges', row);
  }

  Future<List<Map<String, dynamic>>> queryAllBadges() async {
    Database db = await database;
    return await db.query('badges');
  }

  Future<int> updateBadge(Map<String, dynamic> row) async {
    Database db = await database;
    int id = row['id'];
    return await db.update('badges', row, where: 'id = ?', whereArgs: [id]);
  }

  // Breathing Log Methods
  Future<int> insertBreathingLog(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('breathing_logs', row);
  }

  // Pomodoro Session Methods
  Future<int> insertPomodoroSession(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('pomodoro_sessions', row);
  }
}
