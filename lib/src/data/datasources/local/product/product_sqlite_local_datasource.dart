import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductSqliteLocalDatasource implements ProductLocalDatasource {
  final Database db;

  ProductSqliteLocalDatasource(this.db);

  @override
  Future<List<ProductModel>> getAll() async {
    final rows = await db.query('products', orderBy: 'rowid');
    return rows.map(ProductModel.fromMap).toList();
  }

  @override
  Future<void> add(ProductModel product) async {
    await db.insert('products', product.toMap());
  }

  @override
  Future<void> update(ProductModel product) async {
    await db.update('products', product.toMap(), where: 'id = ?', whereArgs: [product.id]);
  }

  @override
  Future<void> delete(String id) async {
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }
}
