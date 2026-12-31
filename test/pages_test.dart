import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitforge/game.dart';
import 'package:habitforge/main.dart';
import 'package:material_ui/material_ui.dart';

/// Sorteios sempre em [value]: 0 = todo aprimoramento dá certo, 0,99 = falha.
class _Fixed implements Random {
  _Fixed(this.value);
  final double value;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  final now = DateTime(2026, 12, 28, 12);

  Future<Future<void> Function(String)> open(
    WidgetTester tester,
    Game game,
  ) async {
    // Celular estreito com letra grande: qualquer estouro falha o teste.
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final old = FlutterError.onError;
    FlutterError.onError = (d) {
      debugPrint(d.toString());
    };
    await tester.pumpWidget(
      HabitforgeApp(
        home: Home(game: game, save: (_) async {}, now: () => now),
      ),
    );
    FlutterError.onError = old;
    return (String label) async {
      final target = find.text(label).last;
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(tester.takeException(), isNull, reason: label);
    };
  }

  Game veteran(double luck) => Game(dayOf(now), random: _Fixed(luck))
    ..xp = Game.xpForLevel(7)
    ..gold = 5000;

  testWidgets('vocação, viagem e todas as seções', (tester) async {
    final g = veteran(0);
    final tap = await open(tester, g);
    await tap('Personagem');
    await tap('Escolher vocação');
    await tap('Druida');
    await tap('Confirmar Druida');
    expect(g.vocation, Vocation.druida);
    await tap('Equipar');
    await tap('Cenários');
    await tap('Escolher');
    expect(g.region, 1);
    await tap('Loja');

    await tester.tap(find.byTooltip('Modo viagem'));
    await tester.pumpAndSettle();
    await tap('Ativar modo viagem');
    expect(g.travelling(g.day), isTrue);
    await tap('Herói');
    await tester.tap(find.byTooltip('Modo viagem'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tap('Encerrar viagem');
    await tap('Encerrar');
    expect(g.travelling(g.day), isFalse);
  });

  testWidgets('personalizar o herói', (tester) async {
    final g = veteran(0)..equipped[Slot.capacete] = Item(1, Slot.capacete, 3);
    final tap = await open(tester, g);
    await tap('Personagem');
    await tap('Personalizar');
    for (final (label, part, value) in [
      ('Cabelo 8', Look.cabelo, 8),
      ('Sem cabelo', Look.cabelo, 0),
      ('Barba 3', Look.barba, 3),
      ('Pele 6', Look.pele, 5),
      ('Roupa 2', Look.roupa, 1),
    ]) {
      final option = find.bySemanticsLabel(label);
      await tester.ensureVisible(option);
      await tester.pump();
      await tester.tap(option);
      await tester.pump();
      expect(g.look[part], value, reason: label);
      expect(tester.takeException(), isNull);
    }
    await tap('Mostrar capacete');
    expect(g.showHelmet, isFalse);
    final copy = Game.fromJson(g.toJson());
    expect([copy.look, copy.showHelmet], [g.look, false]);
  });

  testWidgets('aceitar, vencer e concluir uma missão', (tester) async {
    final g = Game(dayOf(now), random: _Fixed(0));
    g.addTask('Ler', TaskType.daily);
    final tap = await open(tester, g);
    await tap('Missão');
    await tap('Cogumelo');
    await tap('Aceitar missão');
    expect([g.fighting, g.monster], [true, 1]);
    g.monsterHpLeft = 1;
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tap('Ler');
    expect(find.text('Cogumelo derrotado!'), findsOneWidget);
    await tap('Missão');
    expect(g.unseenDamage, 0);
    expect(find.textContaining('Vitória!'), findsOneWidget);
    await tap('Concluir missão');
    expect(g.hunting, isFalse);
    expect(find.text('Opcional: escolha um monstro'), findsOneWidget);
  });

  testWidgets('aprimorar mostra o resultado certo', (tester) async {
    for (final (luck, plus, message) in [
      (0.0, 5, 'Aprimoramento bem-sucedido'),
      (0.99, 3, 'O aprimoramento falhou'),
    ]) {
      final g = veteran(luck)..bag = [Item(1, Slot.arma, 2, 4)];
      final tap = await open(tester, g);
      await tap('Personagem');
      await tap('Equipar');
      await tap('Aprimorar');
      expect(find.text('Se falhar, o item perde um nível.'), findsOneWidget);
      await tap('Aprimorar por ${g.upgradeCost(g.bag.single)} de ouro');
      expect(find.text(message), findsOneWidget);
      expect(g.bag.single.plus, plus);
      await tap('Voltar para o personagem');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('morrer mostra perdas e pertences caídos', (tester) async {
    final g = veteran(0.99)
      ..vocation = Vocation.sentinela
      ..bag = [Item(1, Slot.armadura, 1, 1)]
      ..hp = 1;
    g.addTask('Roer unha', TaskType.habit, negative: true);
    final tap = await open(tester, g);
    final cedi = find.byTooltip('Cedi: Roer unha');
    await tester.ensureVisible(cedi);
    await tester.pump();
    await tester.tap(cedi);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Você morreu'), findsOneWidget);
    expect(find.text('-108 XP'), findsOneWidget);
    expect(find.text('7 → 6'), findsOneWidget);
    expect(find.text('Gibão Simples +1'), findsOneWidget);
    await tap('Levantar');
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pump();
    expect(find.textContaining('Pertences caídos'), findsOneWidget);
  });
}
