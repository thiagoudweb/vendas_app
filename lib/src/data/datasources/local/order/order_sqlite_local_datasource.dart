import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'order_local_datasource.dart';

class OrderSqliteLocalDatasource implements OrderLocalDatasource {
  final Database db;

  OrderSqliteLocalDatasource(this.db);

  Map<String, Object?> _toMap(OrderModel order) => {
    'id': order.id,
    'date': order.date.toIso8601String(),
    'client_id': order.client.id,
    'client_name': order.client.name,
    'client_email': order.client.email,
    'client_phone': order.client.phone,
  };

  Future<void> _saveItems(Transaction txn, OrderModel order) async {
    for (final (position, item) in order.items.indexed) {
      final product = item.product.toMap();
      final productId = product.remove('id');
      await txn.insert('order_items', {
        'order_id': order.id,
        'position': position,
        'product_id': productId,
        ...product,
        'quantity': item.quantity,
      });
    }
  }

  @override
  Future<void> add(OrderModel order) {
    return db.transaction((txn) async {
      await txn.insert('orders', _toMap(order));
      await _saveItems(txn, order);
    });
  }

  @override
  Future<void> update(OrderModel order) {
    return db.transaction((txn) async {
      final count = await txn.update('orders', _toMap(order), where: 'id = ?', whereArgs: [order.id]);
      if (count == 0) return;
      await txn.delete('order_items', where: 'order_id = ?', whereArgs: [order.id]);
      await _saveItems(txn, order);
    });
  }

  @override
  Future<void> delete(String id) async {
    await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<OrderModel>> getAll() {
    return db.transaction((txn) async {
      final orders = await txn.query('orders', orderBy: 'rowid DESC');
      final rows = await txn.query('order_items', orderBy: 'order_id, position');
      final items = <String, List<OrderItem>>{};
      for (final row in rows) {
        final id = row['order_id'] as String;
        final product = ProductModel.fromMap({...row, 'id': row['product_id']});
        (items[id] ??= []).add(OrderItem(product: product, quantity: row['quantity'] as int));
      }
      return orders.map((row) {
        final id = row['id'] as String;
        return OrderModel(
          id: id,
          date: DateTime.parse(row['date'] as String),
          client: ClientModel(
            id: row['client_id'] as String,
            name: row['client_name'] as String,
            email: row['client_email'] as String,
            phone: row['client_phone'] as String,
          ),
          items: items[id] ?? [],
        );
      }).toList();
    });
  }
}
