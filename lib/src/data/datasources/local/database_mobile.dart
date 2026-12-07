import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

DatabaseFactory get factory => databaseFactory;
Future<String> databasePath() async => path.join(await getDatabasesPath(), 'vendas.db');
