import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitforge/balance.dart';
import 'package:habitforge/game.dart';

/// Sorteio fixo: 0.0 sempre acerta, 0.99 sempre falha.
class Fixed implements Random {
  Fixed(this.value);
  double value;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
}

void main() {
  final monday = dayOf(DateTime(2026, 12, 28, 12));
  late Fixed rng;
  late Game g;
  setUp(() {
    rng = Fixed(0.99);
    g = Game(monday, random: rng);
  });

  test('o dia só vira às 4h, inclusive na virada do ano', () {
    expect(
      dayOf(DateTime(2027, 1, 1, 3, 59)),
      dayOf(DateTime(2026, 12, 31, 12)),
    );
    expect(
      dayOf(DateTime(2027, 1, 1, 4)),
      dayOf(DateTime(2026, 12, 31, 12)) + 1,
    );
    expect(dateOf(monday).weekday, DateTime.monday);
  });

  test(
    'desmarcar devolve XP, ouro, dano e loot, mesmo após subir de nível',
    () {
      rng.value = 0;
      final t = g.addTask(
        'Treino',
        TaskType.daily,
        difficulty: Difficulty.hard,
      );
      g.startHunt(0);
      g.monsterHpLeft = 1;
      g.xp = 20;
      g.toggle(t);
      expect(g.level, 2);
      expect(g.bag, hasLength(1));
      g.toggle(t);
      expect([g.xp, g.gold, g.level, g.bag.length], [20, 0, 1, 0]);
      expect(t.doneDay, isNull);
      expect([g.fighting, g.monsterHpLeft, g.unseenDamage], [true, 1, 0]);
    },
  );

  test('sem missão a tarefa rende, mas não fere nem dá vitória', () {
    g.toggle(g.addTask('A', TaskType.daily));
    expect([g.xp, g.gold], [12, 3]);
    expect([g.hunting, g.monsterHpLeft], [false, g.monsterMaxHp]);
  });

  test('só desmarcar o golpe final desfaz a vitória', () {
    final a = g.addTask('A', TaskType.daily);
    final b = g.addTask('B', TaskType.daily);
    g.startHunt(1);
    g.toggle(a);
    g.monsterHpLeft = 5;
    g.toggle(b);
    expect([g.hunting, g.fighting], [true, false]);
    g.toggle(a);
    expect(g.monsterHpLeft, 0);
    g.toggle(b);
    expect([g.monsterHpLeft, g.xp, g.gold], [5, 0, 0]);
    g.endHunt();
    expect(g.hunting, isFalse);
  });

  test('região só pesa na falha durante a missão', () {
    int lost(bool hunt) {
      final g = Game(monday, random: rng)
        ..xp = Game.xpForLevel(10)
        ..travelToRegion(2);
      g.hp = g.maxHp;
      if (hunt) g.startHunt(0);
      g.addTask('A', TaskType.daily);
      g.closeDays(monday + 1);
      return g.maxHp - g.hp;
    }

    expect([lost(false), lost(true)], [38, 65]);
  });

  test('save antigo: monstro ferido vira missão, intacto não', () {
    Map<String, dynamic> old() => g.toJson()
      ..remove('hunting')
      ..remove('unseenDamage');
    expect(Game.fromJson(old()).hunting, isFalse);
    g.monsterHpLeft -= 5;
    final loaded = Game.fromJson(old());
    expect([loaded.fighting, loaded.unseenDamage], [true, 0]);
  });

  test('hábito rende menos a cada vez e zera na 5ª', () {
    final t = g.addTask('Água', TaskType.habit, difficulty: Difficulty.hard);
    final gains = <int>[];
    for (var i = 0; i < 6; i++) {
      final before = g.xp;
      g.monsterHpLeft = 1000;
      g.tapHabit(t);
      gains.add(g.xp - before);
    }
    expect(gains, [9, 7, 5, 2, 0, 0]);
  });

  test('personagem inicial morre no 3º dia falhando tudo', () {
    g.addTask('A', TaskType.daily);
    g.closeDays(monday + 1);
    g.closeDays(monday + 2);
    expect(g.deaths, 0);
    g.closeDays(monday + 3);
    expect(g.deaths, 1);
  });

  test('ausência longa mata só uma vez', () {
    g.addTask('A', TaskType.daily);
    g.closeDays(monday + 60);
    expect(g.deaths, 1);
    expect(g.day, monday + 60);
  });

  test('confirmar ontem recompensa e evita o dano', () {
    final t = g.addTask('A', TaskType.daily);
    expect(g.unconfirmed(monday + 1), [t]);
    g.closeDays(monday + 1, {t});
    expect(g.hp, g.maxHp);
    expect(g.xp, greaterThan(0));
    expect(g.streak, 1);
    expect(g.isDue(t, g.day) && t.doneDay != g.day, isTrue);
  });

  test('relógio atrasado não cobra nem reabre dias', () {
    g.addTask('A', TaskType.daily);
    g.closeDays(monday - 5);
    expect([g.day, g.hp], [monday, g.maxHp]);
  });

  test('viagem e dias fora da agenda não causam dano', () {
    g.addTask('Só terça', TaskType.daily, weekdays: {2});
    g.closeDays(monday + 1);
    expect(g.setTravel(monday, monday + 3), isFalse);
    expect(g.setTravel(monday + 1, monday + 3), isTrue);
    g.closeDays(monday + 4);
    expect(g.hp, g.maxHp);
  });

  group('morte', () {
    setUp(() {
      g.xp = Game.xpForLevel(6);
      g.spent = List.filled(15, Attr.vigor, growable: true);
      g.bag.add(Item(100, Slot.arma, 1));
      g.equipped[Slot.escudo] = Item(101, Slot.escudo, 1);
      g.potions = 2;
      g.hp = 1;
    });
    Task bad(Game g) => g.addTask('Vício', TaskType.habit, negative: true);

    test('tira 10% do XP, nível, pontos e mochila', () {
      g.tapHabit(bad(g));
      expect(g.xp, 675);
      expect(g.level, 5);
      expect(g.spent, hasLength(12));
      expect([g.bag.length, g.potions], [0, 0]);
      expect(g.equipped, hasLength(1));
      expect(g.hp, g.maxHp);
    });

    test('itens voltam ao cumprir o próximo dia ativo', () {
      final t = g.addTask('A', TaskType.daily);
      g.tapHabit(bad(g));
      g.closeDays(monday + 1);
      expect(g.corpse, isNotNull);
      g.toggle(t);
      g.closeDays(monday + 2);
      expect([g.corpse, g.bag.length, g.potions], [null, 1, 2]);
    });

    test('itens somem ao falhar o próximo dia ativo', () {
      g.addTask('A', TaskType.daily);
      g.tapHabit(bad(g));
      g.closeDays(monday + 2);
      expect([g.corpse, g.bag.length], [null, 0]);
    });

    test('bênção reduz a perda e é consumida', () {
      g.blessed = true;
      g.tapHabit(bad(g));
      expect(g.xp, 712);
      expect([g.bag.length, g.potions, g.blessed], [1, 2, false]);
    });

    test('novato não perde itens', () {
      g.xp = Game.xpForLevel(3);
      g.spent = [];
      g.tapHabit(bad(g));
      expect(g.bag, hasLength(1));
      expect(g.corpse, isNull);
    });
  });

  test('upgrade é garantido até +3 e volta um nível ao falhar', () {
    g.gold = 10000;
    final i = Item(1, Slot.arma, 1);
    for (var n = 0; n < 3; n++) {
      expect(g.upgrade(i), isTrue);
    }
    expect(g.upgrade(i), isFalse);
    expect(i.plus, 2);
    i.plus = 7;
    expect(g.upgrade(i), isNull);
  });

  test('vocação só no nível 5 e permanente', () {
    g.chooseVocation(Vocation.druida);
    expect(g.vocation, isNull);
    g.xp = Game.xpForLevel(5);
    g.chooseVocation(Vocation.druida);
    g.chooseVocation(Vocation.cavaleiro);
    expect(g.vocation, Vocation.druida);
  });

  test('cair de nível tira de uma região bloqueada', () {
    g.xp = Game.xpForLevel(5);
    g.travelToRegion(1);
    expect(g.region, 1);
    g.hp = 1;
    g.tapHabit(g.addTask('Vício', TaskType.habit, negative: true));
    expect(g.region, 0);
  });

  test('salvar e carregar preserva tudo; lixo é recusado', () {
    rng.value = 0;
    g.startHunt(1);
    g.monsterHpLeft = 1;
    g.toggle(g.addTask('A', TaskType.daily, weekdays: {1, 3}));
    g.addTask('B', TaskType.todo);
    g.equip(g.bag.first);
    final json = jsonEncode(g.toJson());
    expect(jsonEncode(Game.fromJson(jsonDecode(json)).toJson()), json);
    expect(() => Game.fromJson({'version': 1}), throwsA(anything));
    expect(() => Game.fromJson({'version': 9}), throwsFormatException);
  });

  test('ritmo: um mês de rotina típica termina perto do nível 10', () {
    final levels = <int>[];
    for (var seed = 0; seed < 20; seed++) {
      final g = Game(monday, random: Random(seed));
      final dailies = [
        for (var i = 0; i < 4; i++) g.addTask('$i', TaskType.daily),
      ];
      final habit = g.addTask('h', TaskType.habit);
      for (var d = 0; d < 30; d++) {
        if (!g.fighting) {
          g.endHunt();
          g.startHunt(0);
        }
        for (final t in dailies) {
          g.toggle(t);
        }
        g.tapHabit(habit);
        g.tapHabit(habit);
        if (d == 0) expect(g.level, greaterThanOrEqualTo(2));
        g.closeDays(g.day + 1);
      }
      levels.add(g.level);
    }
    final avg = levels.reduce((a, b) => a + b) / levels.length;
    expect(avg, inInclusiveRange(9, 11.5));
    expect(blessingPrice(10), 250);
  });
}
