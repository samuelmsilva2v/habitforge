import 'dart:math';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/game.dart' hide Game;
import 'package:material_ui/material_ui.dart';

import 'game.dart';

const _scenery = ['campos', 'bosque', 'ruinas'];

/// Na ordem de [regionMonsters].
const _enemies = [
  ['rato', 'cogumelo'],
  ['saqueador', 'olho'],
  ['guarda'],
];

/// Cores que multiplicam as camadas em cinza do herói.
const lookColors = {
  Look.pele: [
    Color(0xFFF7D7B5),
    Color(0xFFF2C9A1),
    Color(0xFFE0AC7E),
    Color(0xFFB97A4B),
    Color(0xFF8D5A36),
    Color(0xFF65402B),
  ],
  Look.corCabelo: [
    Color(0xFF8A5A2B),
    Color(0xFF5A3A22),
    Color(0xFF4A4550),
    Color(0xFFE0B04A),
    Color(0xFFD9483B),
    Color(0xFFD8D8DE),
    Color(0xFF4F7FD0),
    Color(0xFFB565C9),
  ],
  Look.roupa: [
    Color(0xFF4F7FB5),
    Color(0xFF5E9A5A),
    Color(0xFFC9584C),
    Color(0xFFC9B27A),
    Color(0xFF9A6AB0),
    Color(0xFFE08A3C),
    Color(0xFF6B7280),
    Color(0xFFE6E1D6),
  ],
};

Color vocationColor(Vocation v) => switch (v) {
  Vocation.cavaleiro => const Color(0xFFC92A2A),
  Vocation.sentinela => const Color(0xFF1D6C2E),
  Vocation.druida => const Color(0xFF0E7C7B),
  Vocation.feiticeiro => const Color(0xFF6E3CBC),
};

/// Camadas do herói, de trás para a frente, todas do mesmo tamanho.
/// Com [preview], mostra só essa aparência, sem equipamento.
List<(String, Color?)> _heroLayers(Game g, [Map<Look, int>? preview]) {
  final look = preview ?? g.look;
  Color tint(Look l) => lookColors[l]![look[l]!];
  final hair = look[Look.cabelo]!, beard = look[Look.barba]!;
  int? worn(Slot s) => preview == null ? g.equipped[s]?.tier : null;
  final armor = worn(Slot.armadura) ?? 0, weapon = worn(Slot.arma);
  final shield = worn(Slot.escudo);
  final helmet = g.showHelmet ? worn(Slot.capacete) : null;
  return [
    // A armadura do último nível traz asas no lugar da capa.
    if (armor == 3)
      ('asas', null)
    else if (preview == null)
      ('capa_${g.vocation?.name ?? 'aventureiro'}', null),
    ('corpo', tint(Look.pele)),
    // Cada armadura tem o seu tecido, que recebe a cor da roupa.
    ('roupa_$armor', tint(Look.roupa)),
    ('armadura_$armor', null),
    ('rosto_${look[Look.rosto]! + 1}', tint(Look.pele)),
    ('olhos_${look[Look.rosto]! + 1}', null),
    if (beard > 0) ('barba_$beard', tint(Look.corCabelo)),
    if (helmet != null)
      ('capacete_$helmet', null)
    else if (hair > 0)
      ('cabelo_$hair', tint(Look.corCabelo)),
    if (weapon != null) ...[
      ('arma_$weapon', null),
      ('mao_$weapon', tint(Look.pele)),
    ],
    if (shield != null) ('escudo_$shield', null),
  ];
}

class BattleScene extends FlameGame {
  BattleScene(this._g)
    : _region = _g.region,
      _monster = _g.monster,
      _monsterHp = _g.monsterHpLeft,
      _hp = _g.hp;

  Game _g;
  int _region, _monster, _monsterHp, _hp;
  late final _Figure _hero = _Hero(() => _g);
  late final _Figure _enemy = _Figure();

  double get _floor => size.y * 0.9;

  @override
  Color backgroundColor() => const Color(0xFF10181C);

  @override
  Future<void> onLoad() async {
    await images.loadAll([
      for (final s in _scenery) 'scenery/$s.jpg',
      for (final (name, _) in _heroLayers(_g)) 'hero/$name.png',
      for (final e in _enemies.expand((r) => r))
        for (final p in ['parado', 'dano', 'derrotado']) 'enemies/${e}_$p.png',
    ]);
    _hero.layers = [
      for (final (name, tint) in _heroLayers(_g))
        (
          images.fromCache('hero/$name.png'),
          Paint()
            ..colorFilter = tint == null
                ? null
                : ColorFilter.mode(tint, BlendMode.modulate),
        ),
    ];
    _enemyIdle();
    addAll([_enemy, _hero]);
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _hero.home = Vector2(size.x * 0.27, _floor);
    _enemy.home = Vector2(size.x * 0.73, _floor);
  }

  void _enemyPose(String pose) => _enemy.layers = [
    (
      images.fromCache('enemies/${_enemies[_region][_monster]}_$pose.png'),
      Paint(),
    ),
  ];

  void _enemyIdle() => _enemyPose(_monsterHp == 0 ? 'derrotado' : 'parado');

  void _after(double seconds, void Function() then) =>
      add(TimerComponent(period: seconds, removeOnFinish: true, onTick: then));

  /// Anima o golpe e chama [land] quando ele acerta.
  void _heroAttack(void Function() land) {
    final v = _g.vocation;
    if (v == null || v == Vocation.cavaleiro) {
      _hero.lunge(size.x * 0.2, hold: 0.16);
      _after(0.18, land);
      return;
    }
    _after(0.18, () {
      add(
        _Shot(v, _hero.home + Vector2(40, -50))..addAll([
          MoveToEffect(
            _enemy.home + Vector2(0, -50),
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
      if (hurt) {
        final damage = _hp - g.hp;
        _enemy.lunge(-size.x * 0.2, hold: 0.16);
        _after(0.18, () {
          _hero.shake();
          _float('-$damage', _hero.home, const Color(0xFFD33A2C));
        });
      } else if (killed) {
        final damage = _monsterHp;
        _heroAttack(() {
          _enemy.shake();
          _enemyPose('derrotado');
          _float('-$damage', _enemy.home, Colors.white);
        });
      } else if (hit) {
        final damage = _monsterHp - g.monsterHpLeft;
        _heroAttack(() {
          _enemy.shake();
          _enemyPose('dano');
          _after(0.45, _enemyIdle);
          _float('-$damage', _enemy.home, Colors.white);
        });
      }
    }
    _g = g;
    _region = g.region;
    _monster = g.monster;
    _monsterHp = g.monsterHpLeft;
    _hp = g.hp;
    if (!isLoaded) return;
    if (!sameMonster) _enemyIdle();
  }

  void _float(String text, Vector2 at, Color color) {
    add(
      TextComponent(
        text: text,
        anchor: Anchor.center,
        position: at - Vector2(0, 124),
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
    final image = images.fromCache('scenery/${_scenery[_region]}.jpg');
    paintImage(
      canvas: canvas,
      rect: Rect.fromLTWH(0, 0, w, h),
      image: image,
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
    );
    super.render(canvas);
  }
}

/// Tamanho na tela; as imagens têm o dobro de pixels.
const _artSize = 128.0;

/// Pés dos personagens, na mesma linha em todas as imagens.
const _feet = 119.0;

/// O herói com a aparência e os equipamentos atuais.
class HeroArt extends StatelessWidget {
  const HeroArt(this.game, {super.key, required this.size})
    : preview = null,
      _head = false;

  /// Só a cabeça, sem equipamento, para comparar opções de [preview].
  const HeroArt.head(this.game, this.preview, {super.key, required this.size})
    : _head = true;
  final Game game;
  final Map<Look, int>? preview;
  final double size;
  final bool _head;

  @override
  Widget build(BuildContext context) {
    final art = Stack(
      children: [
        for (final (name, tint) in _heroLayers(game, preview))
          Image.asset(
            'assets/images/hero/$name.png',
            width: _artSize,
            height: _artSize,
            color: tint,
            colorBlendMode: BlendMode.modulate,
            filterQuality: FilterQuality.medium,
            gaplessPlayback: true,
            excludeFromSemantics: true,
          ),
      ],
    );
    return SizedBox.square(
      dimension: size,
      child: ClipRect(
        child: FittedBox(
          child: _head
              ? SizedBox.square(
                  dimension: 34,
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    maxWidth: _artSize,
                    maxHeight: _artSize,
                    child: Transform.translate(
                      offset: const Offset(-48, -6),
                      child: art,
                    ),
                  ),
                )
              : art,
        ),
      ),
    );
  }
}

class EnemyArt extends StatelessWidget {
  const EnemyArt(this.region, this.monster, {super.key, required this.size});
  final int region, monster;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/enemies/${_enemies[region][monster]}_parado.png',
    width: size,
    height: size,
    filterQuality: FilterQuality.medium,
    excludeFromSemantics: true,
  );
}

/// Desenho parado, movido por código: respira, avança e treme.
class _Figure extends PositionComponent {
  _Figure()
    : super(
        size: Vector2.all(_artSize),
        anchor: const Anchor(0.5, _feet / _artSize),
      );

  List<(ui.Image, Paint)> layers = [];
  double _time = 0, _hurt = 0;

  set home(Vector2 v) {
    removeAll(children.whereType<MoveByEffect>().toList());
    _home = v;
    position = v.clone();
  }

  Vector2 get home => _home;
  Vector2 _home = Vector2.zero();

  void shake() => _hurt = 0.35;

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    _hurt = max(0, _hurt - dt);
  }

  @override
  void render(Canvas canvas) {
    canvas
      ..save()
      ..translate(sin(_hurt * 50) * _hurt * 14, _feet)
      ..scale(1, 1 + 0.012 * sin(_time * 3))
      ..translate(0, -_feet);
    if (_hurt > 0) {
      canvas.saveLayer(
        null,
        Paint()
          ..colorFilter = ColorFilter.mode(
            const Color(0xFFD33A2C).withValues(alpha: _hurt),
            BlendMode.srcATop,
          ),
      );
    }
    for (final (image, paint) in layers) {
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & const Size.square(_artSize),
        paint..filterQuality = FilterQuality.medium,
      );
    }
    if (_hurt > 0) canvas.restore();
    canvas.restore();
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
        const Rect.fromLTWH(28, 12, 70, 104),
        Paint()
          ..color = glow.withValues(alpha: 0.2 + plus * 0.04)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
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
