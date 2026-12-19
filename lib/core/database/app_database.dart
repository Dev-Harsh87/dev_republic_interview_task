
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {

  static Database? _database;

  AppDatabase._();

  Future<Database> get database async {

    if (_database != null){
      return _database!;
    }
    _database = await _initDatabase();

    return _database!;

  }

  Future<Database> _initDatabase() async {
    final databasePath  = await getDatabasesPath();

    final path = join(databasePath, "order-management.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db,int version) async {
    await db.execute('''
    create table orders(
    id INTEGER AUTOINCREMENT NOT NULL,
    order_number INTEGER NOT NULL,
    customer_name  INTEGER NOT NULL,
    total_amount INTEGER NOT NULL,
    date TEXT NOT NULL,
    sync_status TEXT NULL,
    );
    ''');
  }
}