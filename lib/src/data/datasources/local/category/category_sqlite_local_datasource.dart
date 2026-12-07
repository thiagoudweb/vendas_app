import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'category_local_datasource.dart';

class CategorySqliteLocalDatasource implements CategoryLocalDatasource {
  final Database db;

  CategorySqliteLocalDatasource(this.db);

  @override
  Future<List<CategoryModel>> getAll() async {
    final rows = await db.query('categories', orderBy: 'rowid');
    return rows.map(CategoryModel.fromMap).toList();
  }

  @override
  Future<void> add(CategoryModel category) async {
    await db.insert('categories', category.toMap());
  }

  @override
  Future<void> update(CategoryModel category) async {
    await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  @override
  Future<void> delete(String id) async {
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}
