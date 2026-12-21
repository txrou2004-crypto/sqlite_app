import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'student.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Return the database or initialise it.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDB('student.db');
    return _database!;
  }

  // Open or create the database file.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Create the students table.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        age INTEGER NOT NULL
      )
    ''');
  }

  // CREATE: Insert a student record.
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(
      'students',
      student.toMap(),
    );
  }

  // READ: Retrieve all student records.
  Future<List<Student>> getStudents() async {
    final db = await database;
    final result = await db.query(
      'students',
      orderBy: 'id DESC',
    );
    return result.map((map) => Student.fromMap(map)).toList();
  }

  // DELETE: Remove a record using its primary key.
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      'students',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Close the database when required.
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}