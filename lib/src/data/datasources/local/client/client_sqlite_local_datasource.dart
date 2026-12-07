import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'client_local_datasource.dart';

class ClientSqliteLocalDatasource implements ClientLocalDatasource {
  final Database db;

  ClientSqliteLocalDatasource(this.db);

  @override
  Future<List<ClientModel>> getAll() async {
    final rows = await db.query('clients', orderBy: 'rowid');
    return rows.map(ClientModel.fromMap).toList();
  }

  @override
  Future<void> add(ClientModel client) async {
    await db.insert('clients', client.toMap());
  }

  @override
  Future<void> update(ClientModel client) async {
    await db.update('clients', client.toMap(), where: 'id = ?', whereArgs: [client.id]);
  }

  @override
  Future<void> delete(String id) async {
    await db.delete('clients', where: 'id = ?', whereArgs: [id]);
  }
}
