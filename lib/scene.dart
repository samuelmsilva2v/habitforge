import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flame/game.dart' hide Game;
import 'package:material_ui/material_ui.dart';

import 'game.dart';

const _skies = [Color(0xFF8FD3E8), Color(0xFF9CCFA4), Color(0xFF5B7FA0)];
const _hills = [Color(0xFF7DB86A), Color(0xFF4E8757), Color(0xFF45607F)];
const _grounds = [Color(0xFF5B9A4B), Color(0xFF3A6B42), Color(0xFF344A63)];
const _monsterColors = [
  [Color(0xFF9A7B62), Color(0xFFC9574E)],
  [Color(0xFFB08A3E), Color(0xFF8E5AA8)],
  [Color(0xFF6FB3B0)],
];

Color vocationColor(Vocation? v) => switch (v) {
  Vocation.cavaleiro => const Color(0xFFB5473C),
  Vocation.sentinela => const Color(0xFF3F7D4E),
  Vocation.druida => const Color(0xFF2F8F8A),
  Vocation.feiticeiro => const Color(0xFF6A54B0),
  null => const Color(0xFF8A6B4A),
};

/// Cena de combate com formas simples, no lugar da arte definitiva.
class BattleScene extends FlameGame {
  BattleScene(this._g)
    : _region = _g.region,
      _monster = _g.monster,
      _monsterHp = _g.monsterHpLeft,
      _hp = _g.hp;

  Game _g;
  int _region, _monster, _monsterHp, _hp;
  late final _Figure _hero = _Figure(_paintHero);
  late final _Figure _enemy = _Figure(_paintMonster);

  double get _floor => size.y * 0.78;

  @override
  Future<void> onLoad() async => addAll([_hero, _enemy]);

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _place();
  }

  void _place() {
    _hero.home = Vector2(size.x * 0.28, _floor);
    _enemy.home = Vector2(size.x * 0.72, _floor);
  }

  /// Compara com o estado anterior e anima o que mudou.
  void sync(Game g) {
    final sameMonster = g.region == _region && g.monster == _monster;
    if (g.hp < _hp) {
      _enemy.lunge(-40);
      _float('-${_hp - g.hp}', _hero.home, const Color(0xFFD33A2C));
    } else if (g.monsterHpLeft < _monsterHp && sameMonster) {
      _hero.lunge(40);
      _float('-${_monsterHp - g.monsterHpLeft}', _enemy.home, Colors.white);
    } else if (g.monsterHpLeft != _monsterHp && g.region == _region) {
      _hero.lunge(40);
    }
    _g = g;
    _region = g.region;
    _monster = g.monster;
    _monsterHp = g.monsterHpLeft;
    _hp = g.hp;
  }

  void _float(String text, Vector2 at, Color color) {
    add(
      TextComponent(
        text: text,
        anchor: Anchor.center,
        position: at - Vector2(0, 90),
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
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = _skies[_g.region],
    );
    final hill = Paint()..color = _hills[_g.region];
    canvas.drawOval(Rect.fromLTWH(-w * .2, h * .45, w * .8, h * .8), hill);
    canvas.drawOval(Rect.fromLTWH(w * .4, h * .52, w * .9, h * .7), hill);
    canvas.drawRect(
      Rect.fromLTWH(0, _floor, w, h - _floor),
      Paint()..color = _grounds[_g.region],
    );
    super.render(canvas);
  }

  void _paintHero(Canvas c) {
    final plus = _g.equipped.values.fold(0, (m, i) => i.plus > m ? i.plus : m);
    if (plus > 0) {
      final glow = plus >= 6
          ? const Color(0xFFC58BFF)
          : plus >= 4
          ? const Color(0xFFFFC94D)
          : Colors.white;
      c.drawOval(
        const Rect.fromLTWH(-30, -74, 60, 78),
        Paint()
          ..color = glow.withValues(alpha: 0.35 + plus * 0.07)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    final cloth = Paint()..color = vocationColor(_g.vocation);
    final dark = Paint()..color = const Color(0xFF3B3340);
    final skin = Paint()..color = const Color(0xFFE2B48C);
    final metal = Paint()..color = const Color(0xFFDDE4EA);
    c.drawRect(const Rect.fromLTWH(-12, -18, 9, 18), dark);
    c.drawRect(const Rect.fromLTWH(3, -18, 9, 18), dark);
    c.drawRect(const Rect.fromLTWH(-15, -46, 30, 30), cloth);
    c.drawRect(const Rect.fromLTWH(-10, -64, 20, 18), skin);
    c.drawRect(const Rect.fromLTWH(-12, -68, 24, 8), dark);
    c.drawRect(const Rect.fromLTWH(3, -57, 4, 4), dark);
    c.drawRect(const Rect.fromLTWH(15, -38, 30, 5), metal);
    c.drawRect(const Rect.fromLTWH(15, -42, 4, 13), dark);
  }

  void _paintMonster(Canvas c) {
    final body = Paint()..color = _monsterColors[_g.region][_g.monster];
    final eye = Paint()..color = Colors.white;
    final dark = Paint()..color = const Color(0xFF2B2530);
    c.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(-28, -48, 56, 48),
        topLeft: const Radius.circular(26),
        topRight: const Radius.circular(26),
      ),
      body,
    );
    c.drawRect(const Rect.fromLTWH(-18, -34, 11, 11), eye);
    c.drawRect(const Rect.fromLTWH(1, -34, 11, 11), eye);
    c.drawRect(const Rect.fromLTWH(-18, -30, 5, 6), dark);
    c.drawRect(const Rect.fromLTWH(1, -30, 5, 6), dark);
    c.drawRect(const Rect.fromLTWH(-18, -14, 28, 4), dark);
  }
}

class _Figure extends PositionComponent {
  _Figure(this._paint);
  final void Function(Canvas) _paint;

  set home(Vector2 v) {
    removeAll(children.whereType<MoveByEffect>().toList());
    _home = v;
    position = v.clone();
  }

  Vector2 get home => _home;
  Vector2 _home = Vector2.zero();

  void lunge(double dx) {
    home = _home;
    add(
      MoveByEffect(
        Vector2(dx, 0),
        EffectController(duration: 0.1, reverseDuration: 0.2),
      ),
    );
  }

  @override
  void render(Canvas canvas) => _paint(canvas);
}
