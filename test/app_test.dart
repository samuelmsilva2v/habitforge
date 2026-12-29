import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitforge/game.dart';
import 'package:habitforge/main.dart';

void main() {
  testWidgets('criar, cumprir e virar o dia', (tester) async {
    var now = DateTime(2026, 12, 28, 12);
    final game = Game(dayOf(now));
    var saves = 0;
    await tester.pumpWidget(
      HabitforgeApp(
        home: Home(game: game, save: (_) async => saves++, now: () => now),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    await tester.tap(find.text('Tarefas'));
    await settle();
    await tester.tap(find.text('Nova tarefa'));
    await settle();
    await tester.enterText(find.byType(TextField), 'Ler 10 páginas');
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await settle();
    expect(game.tasks.single.title, 'Ler 10 páginas');

    await tester.tap(find.text('Herói'));
    await settle();
    await tester.ensureVisible(find.text('Ler 10 páginas'));
    await tester.tap(find.text('Ler 10 páginas'));
    await settle();
    expect(game.xp, greaterThan(0));

    // O app ficou aberto por dois dias: a próxima ação cobra a virada antes.
    now = DateTime(2026, 12, 30, 9);
    await tester.tap(find.text('Ler 10 páginas'));
    await settle();
    expect(find.text('Você fez isto ontem?'), findsOneWidget);
    await tester.tap(find.text('Começar o dia'));
    await settle();
    expect(game.day, dayOf(now));
    expect(game.hp, lessThan(game.maxHp));
    expect(saves, 3);

    for (final tab in ['Personagem', 'Loja']) {
      await tester.tap(find.text(tab));
      await settle();
      expect(tester.takeException(), isNull);
    }
  });
}
