import 'package:flutter_test/flutter_test.dart';

import 'package:mocktail/mocktail.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vendas_app/src/app.dart';

class MockDatabase extends Mock implements Database {}

void main() {
  testWidgets('A tela inicial carrega os produtos do banco', (tester) async {
    final db = MockDatabase();
    when(() => db.query('products', orderBy: 'rowid')).thenAnswer((_) async => []);
    // Build our app and trigger a frame.
    await tester.pumpWidget(App(database: db));
    await tester.pump();
    // Verify that our initial text is shown.
    expect(find.text('Nenhum produto cadastrado.'), findsOneWidget);
    verify(() => db.query('products', orderBy: 'rowid')).called(1);
  });
}
