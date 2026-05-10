// lib/database/database_helper.dart

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../../models/flashcard_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static const String _dbName = 'flashcards.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'flashcards';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id TEXT PRIMARY KEY,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Seed with sample flashcards
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert(_tableName, {
      'id': 'seed-1',
      'question': 'What is the powerhouse of the cell?',
      'answer': 'The Mitochondria — it produces ATP through cellular respiration.',
      'created_at': now - 5000,
    });
    await db.insert(_tableName, {
      'id': 'seed-2',
      'question': 'What does DNA stand for?',
      'answer': 'Deoxyribonucleic Acid — the molecule carrying genetic instructions.',
      'created_at': now - 4000,
    });
    await db.insert(_tableName, {
      'id': 'seed-3',
      'question': 'What is Newton\'s Second Law of Motion?',
      'answer': 'Force = Mass × Acceleration (F = ma). The net force on an object equals its mass times its acceleration.',
      'created_at': now - 3000,
    });
    await db.insert(_tableName, {
      'id': 'seed-4',
      'question': 'What year did World War II end?',
      'answer': '1945 — with Germany surrendering in May and Japan in September.',
      'created_at': now - 2000,
    });
    await db.insert(_tableName, {
      'id': 'seed-5',
      'question': 'What is the chemical symbol for Gold?',
      'answer': 'Au — from the Latin word "Aurum".',
      'created_at': now - 1000,
    });
  }

  Future<List<Flashcard>> getAllFlashcards() async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      orderBy: 'created_at ASC',
    );
    return maps.map((map) => Flashcard.fromMap(map)).toList();
  }

  Future<void> insertFlashcard(Flashcard flashcard) async {
    final db = await database;
    await db.insert(
      _tableName,
      flashcard.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateFlashcard(Flashcard flashcard) async {
    final db = await database;
    await db.update(
      _tableName,
      flashcard.toMap(),
      where: 'id = ?',
      whereArgs: [flashcard.id],
    );
  }

  Future<void> deleteFlashcard(String id) async {
    final db = await database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> closeDatabase() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
