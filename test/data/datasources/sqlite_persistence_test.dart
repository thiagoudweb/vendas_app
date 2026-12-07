import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:vendas_app/src/data/datasources/local/app_database.dart';
import 'package:vendas_app/src/data/datasources/local/category/category_sqlite_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/client/client_sqlite_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/order/order_sqlite_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_sqlite_local_datasource.dart';
import 'package:vendas_app/src/data/repositories/order/order_repository_impl.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/models/category_model.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';

void main() {
  sqfliteFfiInit();
  late Directory dir;
  late Database db;
  late ClientSqliteLocalDatasource clients;
  late CategorySqliteLocalDatasource categories;
  late ProductSqliteLocalDatasource products;
  late OrderSqliteLocalDatasource orders;

  Future<void> open() async {
    db = await AppDatabase.instance.open(databaseFactoryFfi, path.join(dir.path, 'vendas.db'));
    clients = ClientSqliteLocalDatasource(db);
    categories = CategorySqliteLocalDatasource(db);
    products = ProductSqliteLocalDatasource(db);
    orders = OrderSqliteLocalDatasource(db);
  }

  Future<void> reopen() async {
    await db.close();
    await open();
  }

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('vendas_test_');
    await open();
  });

  tearDown(() async {
    await db.close();
    await dir.delete(recursive: true);
  });

  final client = ClientModel(name: "D'Ávila", email: 'ana@example.com', phone: '123');
  final category = CategoryModel(name: 'Livros');
  final book = ProductModel(name: 'Livro', price: 12.50, imageUrl: 'capa.png', category: category.name);

  test('Cadastros, alterações e exclusões persistem ao reabrir o arquivo', () async {
    await clients.add(client);
    await categories.add(category);
    await products.add(book);
    await reopen();
    expect((await clients.getAll()).single.email, client.email);
    expect((await products.getAll()).single.category, category.name);
    expect((await categories.getAll()).last.id, category.id);

    await clients.update(client.copyWith(phone: '456'));
    await categories.update(category.copyWith(name: 'Leitura'));
    await products.update(book.copyWith(isFavorite: true, category: 'Leitura'));
    await reopen();
    expect((await clients.getAll()).single.phone, '456');
    expect((await categories.getAll()).last.name, 'Leitura');
    expect((await products.getAll()).single.isFavorite, isTrue);

    await clients.delete(client.id);
    await products.delete(book.id);
    for (final entry in await categories.getAll()) {
      await categories.delete(entry.id);
    }
    await reopen();
    expect(await clients.getAll(), isEmpty);
    expect(await products.getAll(), isEmpty);
    expect(await categories.getAll(), isEmpty);
  });

  test('Venda preserva cliente, data, itens e preços e permite edição e exclusão', () async {
    final pen = ProductModel(name: 'Caneta', price: 3.25, imageUrl: '');
    await clients.add(client);
    await products.add(book);
    await products.add(pen);
    final cart = CartViewModel(OrderRepositoryImpl(orders))
      ..selectClient(client)
      ..addToCart(book)
      ..addToCart(book)
      ..addToCart(pen);
    final sale = await cart.checkout();
    expect(cart.items, isEmpty);
    await products.update(book.copyWith(price: 99));
    await products.delete(pen.id);
    await clients.delete(client.id);
    await reopen();

    final saved = (await orders.getAll()).single;
    expect(saved.id, sale.id);
    expect(saved.date, sale.date);
    expect(saved.client.name, client.name);
    expect(saved.client.phone, client.phone);
    expect(saved.items.map((i) => i.product.id), [book.id, pen.id]);
    expect(saved.items.map((i) => i.quantity), [2, 1]);
    expect(saved.totalAmount, 28.25);
    await orders.update(saved.copyWith(items: [saved.items.first]));
    await reopen();
    expect((await orders.getAll()).single.totalAmount, 25);
    await orders.delete(saved.id);
    await reopen();
    expect(await orders.getAll(), isEmpty);
    expect(await db.query('order_items'), isEmpty);
  });

  test('Uma falha ao substituir os itens mantém a venda anterior completa', () async {
    final sale = OrderModel(
      client: client,
      items: [OrderItem(product: book, quantity: 1)],
    );
    await orders.add(sale);
    final invalid = sale.copyWith(
      client: client.copyWith(name: 'Outro'),
      items: [
        OrderItem(product: book, quantity: 0),
      ],
    );
    await expectLater(orders.update(invalid), throwsA(isA<DatabaseException>()));
    await reopen();
    final saved = (await orders.getAll()).single;
    expect(saved.client.name, client.name);
    expect(saved.totalAmount, book.price);
  });
}
