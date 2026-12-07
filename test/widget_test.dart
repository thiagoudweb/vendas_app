import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendas_app/src/app.dart';

void main() {
  testWidgets('O tema acompanha a navegação e o controle do menu', (tester) async {
    await tester.pumpWidget(const App());

    final toggle = find.byType(SwitchListTile);
    bool darkMode() => tester.widget<SwitchListTile>(toggle).value;
    Brightness brightness() =>
        Theme.of(tester.element(find.byType(Scaffold))).brightness;

    // A tela inicial tem uma animação contínua.
    Future<void> animate() async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
    }

    expect(brightness(), Brightness.light);
    await tester.tap(find.byIcon(Icons.menu));
    await animate();
    expect(darkMode(), isFalse);

    await tester.tap(toggle);
    await animate();
    expect(darkMode(), isTrue);
    expect(brightness(), Brightness.dark);

    await tester.tap(find.text('Categorias'));
    await animate();
    expect(find.widgetWithText(AppBar, 'Categorias'), findsOneWidget);
    expect(brightness(), Brightness.dark);

    await tester.pageBack();
    await animate();
    expect(darkMode(), isTrue);
    await tester.tap(toggle);
    await animate();
    expect(darkMode(), isFalse);
    expect(brightness(), Brightness.light);
  });
}
