import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/car_record.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('car_records.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, fileName);

    return await openDatabase(
      fullPath,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE car_records (
        id TEXT PRIMARY KEY,
        image_path TEXT NOT NULL,
        gorunen_ad TEXT NOT NULL,
        guven REAL NOT NULL,
        tahminler TEXT NOT NULL,
        tarih TEXT NOT NULL,
        is_liked INTEGER NOT NULL DEFAULT 0,
        is_saved INTEGER NOT NULL DEFAULT 0,
        note TEXT
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE car_records ADD COLUMN note TEXT');
    }
  }

  Future<String> saveImagePermanently(File tempFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(appDir.path, 'car_images'));

    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final ext = p.extension(tempFile.path).isNotEmpty
        ? p.extension(tempFile.path)
        : '.jpg';
    final fileName = 'car_${DateTime.now().microsecondsSinceEpoch}$ext';
    final savedFile = await tempFile.copy(p.join(imagesDir.path, fileName));

    return savedFile.path;
  }

  Future<void> insertRecord(CarRecord record) async {
    final db = await database;
    await db.insert(
      'car_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<CarRecord>> getAllRecords() async {
    final db = await database;
    final rows = await db.query('car_records', orderBy: 'tarih DESC');
    return rows.map((row) => CarRecord.fromMap(row)).toList();
  }

  Future<void> updateFlags(CarRecord record) async {
    final db = await database;
    await db.update(
      'car_records',
      {'is_liked': record.isLiked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> updateNote(String id, String? note) async {
    final db = await database;
    final cleaned = (note == null || note.trim().isEmpty) ? null : note.trim();
    await db.update(
      'car_records',
      {'note': cleaned},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Kaydı hem SQLite'tan hem de diskteki fotoğraf dosyasından siler
  Future<void> deleteRecord(CarRecord record) async {
    final db = await database;
    await db.delete('car_records', where: 'id = ?', whereArgs: [record.id]);

    final imageFile = File(record.imagePath);
    if (await imageFile.exists()) {
      await imageFile.delete();
    }
  }
}
