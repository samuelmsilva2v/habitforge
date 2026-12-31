import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/game.dart' hide Game;
import 'package:material_ui/material_ui.dart';

import 'game.dart';

/// Camadas do cenário e a faixa vertical da imagem que aparece na cena.
const _scenery = [
  (['campos_1', 'campos_2', 'campos_3'], 56.0, 216.0),
  (['bosque_1', 'bosque_2'], 55.0, 220.0),
  (['ruinas_1', 'ruinas_2', 'ruinas_3'], 33.0, 192.0),
];

/// Na ordem de [regionMonsters].
const _enemies = [
  ['rato', 'cogumelo'],
  ['saqueador', 'olho'],
  ['guarda'],
];

Color vocationColor(Vocation v) => switch (v) {
  Vocation.cavaleiro => const Color(0xFFC92A2A),
  Vocation.sentinela => const Color(0xFF1D6C2E),
  Vocation.druida => const Color(0xFF0E7C7B),
  Vocation.feiticeiro => const Color(0xFF6E3CBC),
};

String _heroSheet(Vocation? v, String action) =>
    'hero/${v?.name ?? 'aventureiro'}_$action.png';
String _enemySheet(String name, String action) => 'enemies/${name}_$action.png';

class BattleScene extends FlameGame {
  BattleScene(this._g)
    : _region = _g.region,
      _monster = _g.monster,
      _monsterHp = _g.monsterHpLeft,
      _hp = _g.hp,
      _vocation = _g.vocation;

  Game _g;
  int _region, _monster, _monsterHp, _hp;
  Vocation? _vocation;
  late final _Figure _hero = _Hero(() => _g);
  late final _Figure _enemy = _Figure();

  double get _floor => size.y * 0.84;

  @override
  Color backgroundColor() => const Color(0xFF8FD3E8);

  @override
  Future<void> onLoad() async {
    await images.loadAll([
      for (final (layers, _, _) in _scenery)
        for (final l in layers) 'scenery/$l.png',
      for (final v in [null, ...Vocation.values])
        for (final a in ['idle', 'attack', 'hit']) _heroSheet(v, a),
      for (final e in _enemies.expand((r) => r))
        for (final a in ['idle', 'attack', 'hit', 'death']) _enemySheet(e, a),
    ]);
    _hero
      ..size = Vector2.all(150)
      ..anchor = const Anchor(0.5, 95 / 150)
      ..scale = Vector2.all(2);
    _heroIdle();
    _enemyIdle();
    addAll([_enemy, _hero]);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _hero.home = Vector2(size.x * 0.28, _floor);
    _enemy.home = Vector2(size.x * 0.72, _floor);
  }

  /// Os quadros são quadrados, lado a lado na mesma imagem.
  SpriteAnimation _strip(String path, {bool loop = false}) {
    final image = images.fromCache(path);
    return SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: image.width ~/ image.height,
        stepTime: loop ? 0.13 : 0.09,
        textureSize: Vector2.all(image.height.toDouble()),
        loop: loop,
      ),
    );
  }

  void _heroIdle() =>
      _hero.animation = _strip(_heroSheet(_vocation, 'idle'), loop: true);

  void _heroDo(String action) =>
      _hero.play(_strip(_heroSheet(_vocation, action)), _heroIdle);

  void _enemyIdle() {
    final name = _enemies[_region][_monster];
    final rat = name == 'rato'; // pacote com quadros menores
    _enemy
      ..animation = _strip(_enemySheet(name, 'idle'), loop: true)
      ..size = Vector2.all(rat ? 64 : 150)
      ..anchor = Anchor(0.5, rat ? 1 : 101 / 150)
      ..scale = rat ? Vector2(-3, 3) : Vector2(-2, 2);
    if (_monsterHp == 0) _enemyDie(name);
  }

  /// Fica caído: a animação para no último quadro.
  void _enemyDie(String name) =>
      _enemy.animation = _strip(_enemySheet(name, 'death'));

  void _enemyDo(String name, String action) =>
      _enemy.play(_strip(_enemySheet(name, action)), _enemyIdle);

  void _after(double seconds, void Function() then) =>
      add(TimerComponent(period: seconds, removeOnFinish: true, onTick: then));

  /// Anima o golpe e chama [land] quando ele acerta.
  void _heroAttack(void Function() land) {
    _heroDo('attack');
    final v = _vocation;
    if (v == null || v == Vocation.cavaleiro) {
      _hero.lunge(size.x * 0.2, hold: 0.16);
      _after(0.18, land);
      return;
    }
    _after(0.18, () {
      add(
        _Shot(v, _hero.home + Vector2(60, -44))..addAll([
          MoveToEffect(
            _enemy.home + Vector2(0, -44),
            EffectController(duration: 0.16),
          ),
          RemoveEffect(delay: 0.16),
        ]),
      );
      _after(0.16, land);
    });
  }

  /// Compara com o estado anterior e anima o que mudou.
  void sync(Game g) {
    final sameMonster = g.region == _region && g.monster == _monster;
    final killed = sameMonster && _monsterHp > 0 && g.monsterHpLeft == 0;
    final hurt = g.hp < _hp;
    final hit = sameMonster && g.monsterHpLeft < _monsterHp;
    if (isLoaded) {
      final name = _enemies[_region][_monster];
      if (hurt) {
        final damage = _hp - g.hp;
        _enemyDo(name, 'attack');
        final archer = name == 'rato'; // atira de longe, no fim da animação
        if (!archer) _enemy.lunge(-size.x * 0.2, hold: 0.5);
        _after(archer ? 0.72 : 0.5, () {
          _heroDo('hit');
          _float('-$damage', _hero.home, const Color(0xFFD33A2C));
        });
      } else if (killed) {
        final damage = _monsterHp;
        _heroAttack(() {
          _enemyDie(name);
          _float('-$damage', _enemy.home, Colors.white);
        });
      } else if (hit) {
        final damage = _monsterHp - g.monsterHpLeft;
        _heroAttack(() {
          _enemyDo(name, 'hit');
          _float('-$damage', _enemy.home, Colors.white);
        });
      }
    }
    final newLook = g.vocation != _vocation;
    _g = g;
    _region = g.region;
    _monster = g.monster;
    _monsterHp = g.monsterHpLeft;
    _hp = g.hp;
    _vocation = g.vocation;
    if (!isLoaded) return;
    if (newLook) _heroIdle();
    if (!sameMonster) _enemyIdle();
  }

  void _float(String text, Vector2 at, Color color) {
    add(
      TextComponent(
        text: text,
        anchor: Anchor.center,
        position: at - Vector2(0, 104),
        textRenderer: TextPaint(
          style: TextStyle(
            color: color,
            fontSize: 22,
            fontWeight: FontWeight.w900,
            shadows: const [Shadow(offset: Offset(2, 2))],
          ),
        ),
      )..addAll([
        MoveByEffect(Vector2(0, -26), EffectController(duration: 0.8)),
        RemoveEffect(delay: 0.8),
      ]),
    );
  }

  @override
  void render(Canvas canvas) {
    final w = size.x, h = size.y;
    canvas.clipRect(Rect.fromLTWH(0, 0, w, h));
    final (layers, top, bottom) = _scenery[_region];
    final zoom = h / (bottom - top);
    final paint = Paint()..isAntiAlias = false;
    for (final l in layers) {
      final image = images.fromCache('scenery/$l.png');
      final iw = image.width.toDouble();
      for (var x = 0.0; x < w; x += iw * zoom) {
        canvas.drawImageRect(
          image,
          Rect.fromLTRB(0, top, iw, bottom),
          Rect.fromLTWH(x, 0, iw * zoom, h),
          paint,
        );
      }
    }
    super.render(canvas);
  }
}

/// Primeiro quadro parado de um personagem, para usar fora da cena.
class Portrait extends StatelessWidget {
  Portrait.hero(Vocation? v, {super.key, this.scale = 1.6})
    : sheet = _heroSheet(v, 'idle'),
      crop = const Rect.fromLTWH(48, 44, 54, 54);
  Portrait.enemy(int region, int monster, {super.key, this.scale = 1.2})
    : sheet = _enemySheet(_enemies[region][monster], 'idle'),
      crop = _enemies[region][monster] == 'rato'
          ? const Rect.fromLTWH(5, 10, 54, 54)
          : const Rect.fromLTWH(48, 49, 54, 54);
  final String sheet;
  final Rect crop;
  final double scale;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: crop.width * scale,
    height: crop.height * scale,
    child: ClipRect(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: Transform.translate(
          offset: -crop.topLeft * scale,
          child: Image.asset(
            'assets/images/$sheet',
            scale: 1 / scale,
            filterQuality: FilterQuality.none,
            excludeFromSemantics: true,
          ),
        ),
      ),
    ),
  );
}

class _Figure extends SpriteAnimationComponent {
  _Figure() : super(size: Vector2.zero(), paint: Paint()..isAntiAlias = false);

  set home(Vector2 v) {
    removeAll(children.whereType<MoveByEffect>().toList());
    _home = v;
    position = v.clone();
  }

  Vector2 get home => _home;
  Vector2 _home = Vector2.zero();

  void play(SpriteAnimation once, void Function() then) {
    animation = once;
    animationTicker!.onComplete = then;
  }

  void lunge(double dx, {required double hold}) {
    home = _home;
    add(
      MoveByEffect(
        Vector2(dx, 0),
        EffectController(
          duration: 0.12,
          atMaxDuration: hold,
          reverseDuration: 0.18,
        ),
      ),
    );
  }
}

class _Hero extends _Figure {
  _Hero(this._game);
  final Game Function() _game;

  /// Brilho que cresce com o maior aprimoramento equipado.
  @override
  void render(Canvas canvas) {
    final plus = _game().equipped.values.fold(
      0,
      (m, i) => i.plus > m ? i.plus : m,
    );
    if (plus > 0) {
      final glow = plus >= 6
          ? const Color(0xFFC58BFF)
          : plus >= 4
          ? const Color(0xFFFFC94D)
          : Colors.white;
      canvas.drawOval(
        const Rect.fromLTWH(57, 50, 36, 48),
        Paint()
          ..color = glow.withValues(alpha: 0.35 + plus * 0.07)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    super.render(canvas);
  }
}

/// Flecha do Sentinela ou esfera dos magos.
class _Shot extends PositionComponent {
  _Shot(this._vocation, Vector2 at) : super(position: at);
  final Vocation _vocation;

  @override
  void render(Canvas canvas) {
    if (_vocation == Vocation.sentinela) {
      canvas.drawRect(
        const Rect.fromLTWH(-30, -2, 42, 4),
        Paint()..color = const Color(0xFFF3E3C2),
      );
      canvas.drawRect(
        const Rect.fromLTWH(12, -5, 10, 10),
        Paint()..color = Colors.white,
      );
    } else {
      final color = vocationColor(_vocation);
      canvas.drawCircle(
        Offset.zero,
        14,
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
      canvas.drawCircle(Offset.zero, 6, Paint()..color = Colors.white);
    }
  }
}
