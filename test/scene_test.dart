import 'dart:io';

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter_test/flutter_test.dart';
import 'package:habitforge/game.dart';
import 'package:habitforge/scene.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a cena anima golpe, morte, dano e viagem', (tester) async {
    final g = Game(20000)..monster = 0;
    for (final s in Slot.values) {
      g.equipped[s] = Item(s.index + 1, s, s.index % 3 + 1);
    }
    g.look = {for (final l in Look.values) l: l.options - 1};
    Game copy(void Function(Map<String, dynamic>) edit) {
      final j = g.toJson();
      edit(j);
      return Game.fromJson(j);
    }

    final scene = BattleScene(g);
    await tester.pumpWidget(MaterialApp(home: GameWidget(game: scene)));
    // Decodificar imagens é trabalho real, fora do relógio do teste.
    for (var i = 0; i < 100 && !scene.isLoaded; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(scene.isLoaded, isTrue);

    Future<void> step(Game next) async {
      scene.sync(next);
      for (var i = 0; i < 15; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    }

    for (final v in [null, ...Vocation.values]) {
      await step(
        copy((j) {
          j['vocation'] = v?.name;
          j['monsterHpLeft'] = g.monsterHpLeft - 5;
        }),
      );
      await step(
        copy((j) {
          j['vocation'] = v?.name;
          j['monsterHpLeft'] = 0;
        }),
      );
      await step(copy((j) => j['hp'] = g.hp - 5));
      await step(copy((j) => j['region'] = 1));
      await step(copy((j) => j['region'] = 2));
      await step(g);
    }
  });

  test('toda opção de aparência tem imagem ou cor', () {
    bool has(String name) => File('assets/images/hero/$name.png').existsSync();
    for (var i = 1; i <= Look.rosto.options; i++) {
      expect(has('rosto_$i'), isTrue);
      expect(has('olhos_$i'), isTrue);
    }
    for (final part in [Look.cabelo, Look.barba]) {
      for (var i = 1; i < part.options; i++) {
        expect(has('${part.name}_$i'), isTrue);
      }
    }
    for (final MapEntry(:key, :value) in lookColors.entries) {
      expect(value.length, key.options);
    }
    for (final slot in Slot.values) {
      for (var tier = 1; tier <= 3; tier++) {
        expect(has('${slot.name}_$tier'), isTrue);
      }
    }
    for (var tier = 0; tier <= 3; tier++) {
      expect(has('roupa_$tier'), isTrue);
      expect(has('armadura_$tier'), isTrue);
      if (tier > 0) expect(has('mao_$tier'), isTrue);
    }
    expect(has('asas'), isTrue);
    for (final v in ['aventureiro', ...Vocation.values.map((v) => v.name)]) {
      expect(has('capa_$v'), isTrue);
    }
  });

  test('todo item tem ícone', () {
    for (final MapEntry(key: slot, value: names) in itemNames.entries) {
      for (var tier = 1; tier <= names.length; tier++) {
        expect(
          File('assets/images/items/${slot.name}_$tier.png').existsSync(),
          isTrue,
        );
      }
    }
  });
}
