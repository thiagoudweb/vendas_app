import 'package:flutter/material.dart';
import 'src/app.dart';
import 'src/data/datasources/local/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.instance.database;
  runApp(App(database: database));
}
