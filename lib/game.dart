import 'dart:math';

import 'balance.dart';

enum TaskType { daily, habit, todo }

enum Difficulty { easy, medium, hard }

enum Attr { forca, vigor, disciplina, sorte }

enum Vocation { cavaleiro, sentinela, druida, feiticeiro }

enum Slot { arma, armadura, capacete, escudo }

/// Aparência do herói e quantas opções há em cada parte. Em [cabelo] e
/// [barba], a opção 0 é não ter.
enum Look {
  pele(6),
  rosto(4),
  cabelo(9),
  corCabelo(8),
  barba(4),
  roupa(8);

  const Look(this.options);
  final int options;
}

const regionNames = ['Campos', 'Bosque', 'Ruínas'];

const regionMonsters = [
  ['Rato', 'Cogumelo'],
  ['Saqueador', 'Olho Alado'],
  ['Guarda'],
];
const itemNames = {
  Slot.arma: ['Lâmina Simples', 'Lâmina Reforçada', 'Lâmina Superior'],
  Slot.armadura: ['Gibão Simples', 'Couraça Reforçada', 'Couraça Superior'],
  Slot.capacete: ['Capuz Simples', 'Elmo Reforçado', 'Elmo Superior'],
  Slot.escudo: ['Broquel Simples', 'Escudo Reforçado', 'Escudo Superior'],
};

/// Número do dia local, que só vira às [dayStartHour].
int dayOf(DateTime now) {
  final day = now.hour < dayStartHour ? now.day - 1 : now.day;
  return DateTime.utc(now.year, now.month, day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}

DateTime dateOf(int day) => DateTime.utc(1970).add(Duration(days: day));

class Item {
  Item(this.id, this.slot, this.tier, [this.plus = 0]);
  final int id;
  final Slot slot;
  final int tier;
  int plus;

  String get name =>
      '${itemNames[slot]![tier - 1]}${plus > 0 ? ' +$plus' : ''}';
  int get power => tier * 3 + plus * 2;
  int get sellPrice => tier * 8 + plus * 5;

  Map<String, dynamic> toJson() => {
    'id': id,
    'slot': slot.name,
    'tier': tier,
    'plus': plus,
  };
  factory Item.fromJson(Map<String, dynamic> j) {
    final item = Item(
      j['id'],
      Slot.values.byName(j['slot']),
      j['tier'],
      j['plus'],
    );
    if (item.tier < 1 || item.tier > 3 || item.plus < 0 || item.plus > 7) {
      throw const FormatException('Item inválido');
    }
    return item;
  }
}

/// O que uma conclusão rendeu, para desmarcar devolver exatamente isso.
class Receipt {
  Receipt(this.xp, this.gold, this.hp, this.damage, this.itemId, this.kill);
  final int xp, gold, hp, damage;
  final int? itemId;
  final bool kill;

  Map<String, dynamic> toJson() => {
    'xp': xp,
    'gold': gold,
    'hp': hp,
    'damage': damage,
    'itemId': itemId,
    'kill': kill,
  };
  factory Receipt.fromJson(Map<String, dynamic> j) => Receipt(
    j['xp'],
    j['gold'],
    j['hp'],
    j['damage'],
    j['itemId'],
    j['kill'] ?? false,
  );
}

class Task {
  Task({
    required this.id,
    required this.title,
    required this.type,
    required this.createdDay,
    this.difficulty = Difficulty.medium,
    this.weekdays = const {1, 2, 3, 4, 5, 6, 7},
    this.negative = false,
  });
  final int id;
  final TaskType type;
  final int createdDay;
  String title;
  Difficulty difficulty;

  /// Só diárias: 1 = segunda … 7 = domingo.
  Set<int> weekdays;

  /// Só hábitos.
  bool negative;
  int? doneDay;
  int count = 0;
  int countDay = 0;
  Receipt? receipt;

  int countOn(int day) => countDay == day ? count : 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'type': type.name,
    'createdDay': createdDay,
    'difficulty': difficulty.name,
    'weekdays': weekdays.toList(),
    'negative': negative,
    'doneDay': doneDay,
    'count': count,
    'countDay': countDay,
    'receipt': receipt?.toJson(),
  };
  factory Task.fromJson(Map<String, dynamic> j) =>
      Task(
          id: j['id'],
          title: j['title'],
          type: TaskType.values.byName(j['type']),
          createdDay: j['createdDay'],
          difficulty: Difficulty.values.byName(j['difficulty']),
          weekdays: Set<int>.from(j['weekdays']),
          negative: j['negative'],
        )
        ..doneDay = j['doneDay']
        ..count = j['count']
        ..countDay = j['countDay']
        ..receipt = j['receipt'] == null
            ? null
            : Receipt.fromJson(j['receipt']);
}

/// Itens deixados na última morte.
class Corpse {
  Corpse(this.day, this.potions, this.items);
  final int day, potions;
  final List<Item> items;

  Map<String, dynamic> toJson() => {
    'day': day,
    'potions': potions,
    'items': [for (final i in items) i.toJson()],
  };
  factory Corpse.fromJson(Map<String, dynamic> j) => Corpse(
    j['day'],
    j['potions'],
    [for (final i in j['items']) Item.fromJson(i)],
  );
}

class Game {
  Game(this.day, {Random? random}) : random = random ?? Random() {
    hp = maxHp;
    endHunt();
  }

  final Random random;

  /// Último dia ainda aberto; os anteriores já foram cobrados.
  int day;
  int xp = 0, gold = 0, potions = 0, streak = 0, deaths = 0, respecs = 0;
  int region = 0, monster = 0, monsterHpLeft = 0, _nextId = 1;
  late int hp;

  /// Missão aceita; com o monstro em zero, falta só concluí-la.
  bool hunting = false;

  /// Dano causado desde a última visita à tela da missão.
  int unseenDamage = 0;
  bool blessed = false;
  Vocation? vocation;
  int? travelFrom, travelTo;
  Corpse? corpse;

  /// Só para a tela de morte; não é gravado.
  ({int xp, int from, int to})? lastDeath;

  /// Pontos na ordem em que foram gastos: perder nível remove os últimos.
  List<Attr> spent = [];
  List<Task> tasks = [];
  List<Item> bag = [];
  Map<Slot, Item> equipped = {};
  Map<Look, int> look = {for (final l in Look.values) l: 0, Look.cabelo: 1};

  /// O capacete vestido esconde o cabelo; desligado, só some do desenho.
  bool showHelmet = true;
  List<String> log = ['Sua jornada começa.'];

  // ---------- Valores derivados ----------

  static int xpForLevel(int level) => xpCurve * (level - 1) * (level - 1);

  int get level {
    var l = 1;
    while (xp >= xpForLevel(l + 1)) {
      l++;
    }
    return l;
  }

  int points(Attr a) => spent.where((s) => s == a).length;
  int get freePoints => pointsPerLevel * (level - 1) - spent.length;
  int _power(Slot s) => equipped[s]?.power ?? 0;

  int get _levelHp => baseHp + hpPerLevel * (level - 1);
  int get maxHp {
    final voc = switch (vocation) {
      Vocation.cavaleiro => 1.2,
      Vocation.feiticeiro => 0.8,
      _ => 1.0,
    };
    return (_levelHp * voc * (1 + 0.6 * curve(points(Attr.vigor)))).round();
  }

  /// Fração do dano recebido que ainda passa.
  double get _guard {
    final armor = min(0.4, (_power(Slot.armadura) + _power(Slot.escudo)) / 100);
    return (1 - armor) * (1 - 0.4 * curve(points(Attr.vigor)));
  }

  double get damageMult {
    final voc = switch (vocation) {
      Vocation.cavaleiro || Vocation.druida => 0.9,
      Vocation.feiticeiro => 1 + 0.05 * min(streak, 10),
      _ => 1.0,
    };
    return voc *
        (1 + 0.05 * (level - 1)) *
        (1 + 1.5 * curve(points(Attr.forca))) *
        (1 + 0.02 * _power(Slot.arma));
  }

  double get xpMult =>
      1 +
      0.8 * curve(points(Attr.disciplina)) * min(streak, 14) / 14 +
      0.005 * _power(Slot.capacete);

  double get goldMult =>
      (vocation == Vocation.sentinela ? 1.25 : 1.0) + curve(points(Attr.sorte));

  double get lootChance => min(
    0.9,
    dropChance * regionPower[region] +
        0.2 * curve(points(Attr.sorte)) +
        (vocation == Vocation.sentinela ? 0.1 : 0),
  );

  int get monsterMaxHp =>
      (monsterHp * (1 + 0.05 * (level - 1)) * regionPower[region]).round();
  String get monsterName => regionMonsters[region][monster];
  bool get fighting => hunting && monsterHpLeft > 0;

  bool travelling(int d) =>
      travelFrom != null && d >= travelFrom! && d <= travelTo!;

  bool isDue(Task t, int d) =>
      t.type == TaskType.daily &&
      t.createdDay <= d &&
      t.weekdays.contains(dateOf(d).weekday) &&
      !travelling(d);

  // ---------- Tarefas ----------

  Task addTask(
    String title,
    TaskType type, {
    Difficulty difficulty = Difficulty.medium,
    Set<int> weekdays = const {1, 2, 3, 4, 5, 6, 7},
    bool negative = false,
  }) {
    final t = Task(
      id: _nextId++,
      title: title,
      type: type,
      createdDay: day,
      difficulty: difficulty,
      weekdays: weekdays,
      negative: negative,
    );
    tasks.add(t);
    return t;
  }

  /// Marca ou desmarca uma diária ou um afazer no dia aberto.
  void toggle(Task t) {
    assert(t.type != TaskType.habit);
    if (t.doneDay == day) {
      _undo(t);
    } else if (t.doneDay == null || t.type == TaskType.daily) {
      _complete(t);
    }
  }

  void _complete(Task t) {
    final d = t.difficulty.index;
    final daily = t.type == TaskType.daily;
    final xp0 = xp, gold0 = gold, hp0 = hp;
    if (daily && vocation == Vocation.druida) _heal(0.05);
    _gain((daily ? dailyXp : todoXp)[d], (daily ? dailyGold : todoGold)[d]);
    var damage = 0;
    Item? loot;
    if (fighting && (daily || vocation == Vocation.sentinela)) {
      (damage, loot) = _hit(dailyDamage[d]);
    }
    t.doneDay = day;
    t.receipt = Receipt(
      xp - xp0,
      gold - gold0,
      hp - hp0,
      damage,
      loot?.id,
      damage > 0 && !fighting,
    );
  }

  void _undo(Task t) {
    final r = t.receipt!;
    t.doneDay = null;
    t.receipt = null;
    // shortcut: ouro já gasto não vira dívida, rever se houver ranking.
    gold = max(0, gold - r.gold);
    _loseXp(r.xp);
    hp = (hp - r.hp).clamp(1, maxHp);
    // Só desmarcar o golpe final revive o monstro: a vitória está nele.
    if (fighting || (hunting && r.kill)) {
      monsterHpLeft = min(monsterMaxHp, monsterHpLeft + r.damage);
      unseenDamage = max(0, unseenDamage - r.damage);
    }
    bag.removeWhere((i) => i.id == r.itemId);
    equipped.removeWhere((_, i) => i.id == r.itemId);
    _clampHp();
    _say('Você desmarcou "${t.title}" e devolveu a recompensa.');
  }

  void tapHabit(Task t) {
    assert(t.type == TaskType.habit);
    final n = t.countOn(day);
    t.countDay = day;
    t.count = n + 1;
    if (t.negative) {
      _hurt(_levelHp * badHabitDamage * _guard, t.title);
      return;
    }
    if (n >= habitYield.length) {
      _say('"${t.title}" já rendeu tudo que podia hoje.');
      return;
    }
    final d = t.difficulty.index;
    _gain(habitXp[d] * habitYield[n], habitGold[d] * habitYield[n]);
    if (fighting) _hit(habitDamage[d] * habitYield[n]);
  }

  // ---------- Virada do dia ----------

  /// Diárias de ontem ainda abertas, para confirmar antes do dano.
  List<Task> unconfirmed(int today) => day >= today
      ? []
      : [
          for (final t in tasks)
            if (isDue(t, today - 1) && t.doneDay != today - 1) t,
        ];

  /// Cobra todos os dias até [today]. [doneYesterday] são as confirmadas.
  void closeDays(int today, [Set<Task> doneYesterday = const {}]) {
    var died = false;
    while (day < today) {
      if (day == today - 1) {
        for (final t in doneYesterday) {
          if (isDue(t, day) && t.doneDay != day) _complete(t);
        }
      }
      // Uma ausência longa mata no máximo uma vez.
      if (_closeDay(harmless: died)) died = true;
      tasks.removeWhere((t) => t.type == TaskType.todo && t.doneDay != null);
      day++;
    }
  }

  bool _closeDay({required bool harmless}) {
    final due = tasks.where((t) => isDue(t, day)).toList();
    if (due.isEmpty) return false;
    final missed = due.where((t) => t.doneDay != day).toList();

    final c = corpse;
    if (c != null && c.day < day) {
      if (missed.isEmpty) {
        bag.addAll(c.items);
        potions += c.potions;
        _say('Você voltou ao local da queda e recuperou tudo.');
      } else {
        _say('Seus pertences perdidos não foram recuperados.');
      }
      corpse = null;
    }

    if (missed.isEmpty) {
      streak++;
      _heal(fullDayHeal);
      _say('Dia completo! Sequência de $streak.');
      return false;
    }
    streak = 0;
    if (harmless) return false;
    var share = missed.length.toDouble();
    if (vocation == Vocation.cavaleiro) share -= 0.5;
    return _hurt(
      _levelHp *
          fullMissDamage *
          share /
          due.length *
          (fighting ? regionPower[region] : 1) *
          _guard,
      missed.length == 1
          ? missed.first.title
          : '${missed.length} diárias falhadas',
    );
  }

  // ---------- Combate, XP e morte ----------

  void _gain(num baseXp, num baseGold) {
    final before = level;
    final moreXp = (baseXp * xpMult).round();
    final moreGold = (baseGold * goldMult).round();
    xp += moreXp;
    gold += moreGold;
    _say('Você ganha $moreXp de XP e $moreGold de ouro.');
    if (level > before) {
      hp = maxHp;
      _say('Você avançou do nível $before para o $level.');
    }
  }

  (int, Item?) _hit(num base) {
    final damage = min(monsterHpLeft, max(1, (base * damageMult).round()));
    monsterHpLeft -= damage;
    unseenDamage += damage;
    if (monsterHpLeft > 0) {
      _say('$monsterName perde $damage de vida.');
      return (damage, null);
    }
    _say('$monsterName foi derrotado!');
    Item? loot;
    if (random.nextDouble() < lootChance) {
      loot = Item(_nextId++, Slot.values[random.nextInt(4)], region + 1);
      bag.add(loot);
      _say('Encontrado: ${loot.name}.');
    }
    _gain(monsterXp * regionPower[region], monsterGold * regionPower[region]);
    return (damage, loot);
  }

  void startHunt(int m) {
    if (hunting) return;
    monster = m;
    monsterHpLeft = monsterMaxHp;
    hunting = true;
    _say('Você aceita a missão: $monsterName.');
  }

  /// Conclui ou abandona a missão.
  void endHunt() {
    hunting = false;
    monster = 0;
    monsterHpLeft = monsterMaxHp;
    unseenDamage = 0;
  }

  void _heal(double fraction) =>
      hp = min(maxHp, hp + (maxHp * fraction).round());

  /// Retorna true se matou.
  bool _hurt(double amount, String cause) {
    final damage = max(1, amount.round());
    hp -= damage;
    _say('Você perde $damage de vida: $cause.');
    if (hp > 0) return false;
    _die();
    return true;
  }

  void _die() {
    deaths++;
    streak = 0;
    final novice = level < vocationLevel;
    final lost = (xp * (blessed ? blessedXpLoss : deathXpLoss)).round();
    _say('Você morreu e perdeu $lost de XP.');
    if (blessed) {
      blessed = false;
      _say('Sua bênção protegeu seus pertences.');
    } else if (!novice) {
      final dropped = [...bag];
      bag.clear();
      for (final s in Slot.values) {
        if (equipped[s] != null && random.nextDouble() < equippedDropChance) {
          dropped.add(equipped.remove(s)!);
        }
      }
      if (dropped.isNotEmpty || potions > 0) {
        corpse = Corpse(day, potions, dropped);
        potions = 0;
        _say('Seus pertences ficaram no local da queda.');
      }
    }
    final from = level;
    _loseXp(lost);
    lastDeath = (xp: lost, from: from, to: level);
    hp = maxHp;
  }

  void _loseXp(int amount) {
    final before = level;
    xp = max(0, xp - amount);
    final allowed = pointsPerLevel * (level - 1);
    if (spent.length > allowed) spent.removeRange(allowed, spent.length);
    if (level < before) _say('Você caiu do nível $before para o $level.');
    if (level < regionLevels[region]) {
      region = 0;
      endHunt();
    }
    monsterHpLeft = min(monsterHpLeft, monsterMaxHp);
    _clampHp();
  }

  void _clampHp() => hp = min(hp, maxHp);

  void _say(String s) {
    log.add(s);
    if (log.length > 60) log.removeAt(0);
  }

  // ---------- Personagem e loja ----------

  bool _pay(int price) {
    if (gold < price) return false;
    gold -= price;
    return true;
  }

  void spend(Attr a) {
    if (freePoints > 0) spent.add(a);
  }

  int get respecCost => respecPrice * (respecs + 1);
  bool respec() {
    if (spent.isEmpty || !_pay(respecCost)) return false;
    respecs++;
    spent.clear();
    _clampHp();
    return true;
  }

  void chooseVocation(Vocation v) {
    if (vocation != null || level < vocationLevel) return;
    vocation = v;
    _clampHp();
    _say('Um novo caminho começa.');
  }

  void travelToRegion(int r) {
    if (r == region || level < regionLevels[r]) return;
    region = r;
    endHunt();
    _say('Novo cenário: ${regionNames[r]}.');
  }

  void equip(Item i) {
    if (!bag.remove(i)) return;
    final old = equipped[i.slot];
    if (old != null) bag.add(old);
    equipped[i.slot] = i;
  }

  void sell(Item i) {
    if (bag.remove(i)) gold += i.sellPrice;
  }

  int upgradeCost(Item i) => upgradePrice * (i.plus + 1) * i.tier;
  double upgradeOdds(Item i) =>
      min(1, upgradeChance[i.plus] + 0.2 * curve(points(Attr.sorte)));

  /// null = não foi possível tentar.
  bool? upgrade(Item i) {
    if (i.plus >= 7 || !_pay(upgradeCost(i))) return null;
    final ok = random.nextDouble() < upgradeOdds(i);
    i.plus += ok ? 1 : -1;
    _say(ok ? 'Aprimorado: ${i.name}.' : 'O aprimoramento falhou: ${i.name}.');
    return ok;
  }

  bool buyPotion() {
    if (!_pay(potionPrice)) return false;
    potions++;
    return true;
  }

  void drinkPotion() {
    if (potions == 0 || hp == maxHp) return;
    potions--;
    _heal(potionHeal);
  }

  bool buyBlessing() {
    if (blessed || !_pay(blessingPrice(level))) return false;
    return blessed = true;
  }

  bool buyItem(Slot s) {
    if (!_pay(shopItemPrice)) return false;
    bag.add(Item(_nextId++, s, 1));
    return true;
  }

  /// Só do dia aberto em diante, para não apagar falhas passadas.
  bool setTravel(int from, int to) {
    if (from < day || to < from) return false;
    travelFrom = from;
    travelTo = to;
    return true;
  }

  void cancelTravel() => travelFrom = travelTo = null;

  // ---------- Dados ----------

  Map<String, dynamic> toJson() => {
    'version': 1,
    'day': day,
    'xp': xp,
    'gold': gold,
    'hp': hp,
    'potions': potions,
    'streak': streak,
    'deaths': deaths,
    'respecs': respecs,
    'region': region,
    'monster': monster,
    'monsterHpLeft': monsterHpLeft,
    'hunting': hunting,
    'unseenDamage': unseenDamage,
    'nextId': _nextId,
    'blessed': blessed,
    'vocation': vocation?.name,
    'travelFrom': travelFrom,
    'travelTo': travelTo,
    'corpse': corpse?.toJson(),
    'spent': [for (final a in spent) a.name],
    'tasks': [for (final t in tasks) t.toJson()],
    'bag': [for (final i in bag) i.toJson()],
    'equipped': [for (final i in equipped.values) i.toJson()],
    'look': {for (final e in look.entries) e.key.name: e.value},
    'showHelmet': showHelmet,
    'log': log,
  };

  /// Lança erro se os dados não forem de um personagem válido.
  factory Game.fromJson(Map<String, dynamic> j, {Random? random}) {
    if (j['version'] != 1) throw const FormatException('Versão desconhecida');
    final g = Game(j['day'], random: random)
      ..xp = j['xp']
      ..gold = j['gold']
      ..potions = j['potions']
      ..streak = j['streak']
      ..deaths = j['deaths']
      ..respecs = j['respecs']
      ..region = j['region']
      ..monster = j['monster']
      ..monsterHpLeft = j['monsterHpLeft']
      .._nextId = j['nextId']
      ..blessed = j['blessed']
      ..vocation = j['vocation'] == null
          ? null
          : Vocation.values.byName(j['vocation'])
      ..travelFrom = j['travelFrom']
      ..travelTo = j['travelTo']
      ..corpse = j['corpse'] == null ? null : Corpse.fromJson(j['corpse'])
      ..spent = [for (final a in j['spent']) Attr.values.byName(a)]
      ..tasks = [for (final t in j['tasks']) Task.fromJson(t)]
      ..bag = [for (final i in j['bag']) Item.fromJson(i)]
      ..log = List<String>.from(j['log']);
    for (final i in j['equipped']) {
      final item = Item.fromJson(i);
      g.equipped[item.slot] = item;
    }
    // Ausente nos dados de antes da personalização.
    for (final MapEntry(:key, :value) in (j['look'] ?? {}).entries) {
      final part = Look.values.byName(key);
      if (value < 0 || value >= part.options) {
        throw const FormatException('Aparência inválida');
      }
      g.look[part] = value;
    }
    g.showHelmet = j['showHelmet'] ?? true;
    g.monsterName; // valida região e monstro
    // Antes das missões havia sempre um monstro: o já ferido vira missão.
    g.hunting = j['hunting'] ?? g.monsterHpLeft < g.monsterMaxHp;
    g.unseenDamage = j['unseenDamage'] ?? 0;
    if (g.xp < 0 || g.gold < 0 || g.potions < 0 || g.freePoints < 0) {
      throw const FormatException('Valores inválidos');
    }
    g.hp = (j['hp'] as int).clamp(1, g.maxHp);
    return g;
  }
}
