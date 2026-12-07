import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'database_mobile.dart' if (dart.library.js_interop) 'database_web.dart' as platform;

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();
  late final Future<Database> database = _open();

  Future<Database> _open() async {
    return open(platform.factory, await platform.databasePath());
  }

  Future<Database> open(DatabaseFactory factory, String path) {
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE clients (
        id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL,
        email TEXT NOT NULL, phone TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE products (
        id TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL,
        price REAL NOT NULL, image_url TEXT NOT NULL,
        category TEXT NOT NULL, is_favorite INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY NOT NULL, date TEXT NOT NULL,
        client_id TEXT NOT NULL, client_name TEXT NOT NULL,
        client_email TEXT NOT NULL, client_phone TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE order_items (
        order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
        position INTEGER NOT NULL, product_id TEXT NOT NULL,
        name TEXT NOT NULL, price REAL NOT NULL, image_url TEXT NOT NULL,
        category TEXT NOT NULL, is_favorite INTEGER NOT NULL,
        quantity INTEGER NOT NULL CHECK (quantity > 0),
        PRIMARY KEY (order_id, position)
      )
    ''');

    for (final name in ['Informática', 'Móveis', 'Geral']) {
      await db.insert('categories', CategoryModel(name: name).toMap());
    }
  }
}
