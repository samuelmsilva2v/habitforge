import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:habitforge/game.dart';
import 'package:habitforge/main.dart';
import 'package:habitforge/ui.dart';
import 'package:material_ui/material_ui.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  for (final (name, s, c) in [
    ('claro', lightScheme, lightColors),
    ('escuro', darkScheme, darkColors),
  ]) {
    test('contraste AA no tema $name', () {
      void check(String what, Color a, Color b, double least) => expect(
        contrast(a, b),
        greaterThanOrEqualTo(least),
        reason: '$what: $a sobre $b',
      );
      for (final bg in [s.surface, c.card, c.muted, c.raised, c.sheet]) {
        check('texto', s.onSurface, bg, 4.5);
        check('texto secundário', s.onSurfaceVariant, bg, 4.5);
      }
      for (final bg in [c.card, c.sheet]) {
        check('primária', s.primary, bg, 4.5);
        check('secundária', s.secondary, bg, 4.5);
        check('preço', s.tertiary, bg, 4.5);
        check('erro', s.error, bg, 4.5);
        for (final v in Vocation.values) {
          check(v.name, c.vocation(v), bg, 4.5);
          // Cartão da vocação selecionada.
          check('${v.name} selecionada', c.vocation(v), c.picked(v), 4.5);
        }
      }
      for (final (what, fg, bg) in [
        ('botão', s.onPrimary, s.primary),
        ('região ativa', s.onSecondary, s.secondary),
        ('info', s.onPrimaryContainer, s.primaryContainer),
        ('sucesso', s.onSecondaryContainer, s.secondaryContainer),
        ('atenção', s.onTertiaryContainer, s.tertiaryContainer),
        ('perda', s.onErrorContainer, s.errorContainer),
        ('texto em perda', s.onSurface, s.errorContainer),
        ('texto em região', s.onSurface, s.secondaryContainer),
        ('ouro', c.onGoldSoft, c.goldSoft),
        ('poção', c.hp, c.hpSoft),
        ('desativado', s.onSurfaceVariant, s.surfaceContainerHighest),
        ('aba', s.onSurfaceVariant, s.surfaceContainerHigh),
        ('aba ativa', s.onSurface, c.selectedTab),
        for (final v in Vocation.values) (v.name, c.onVocation, c.vocation(v)),
      ]) {
        check(what, fg, bg, 4.5);
      }
      check('barra de vida', c.hp, c.hpSoft, 3);
      check('barra do monstro', c.monster, c.monsterSoft, 3);
      check('barra de XP', c.xp, c.xpSoft, 3);
      check('borda do campo', s.outline, c.field, 3);
    });
  }

  testWidgets('segue o tema do Android e troca com o app aberto', (
    tester,
  ) async {
    final now = DateTime(2026, 12, 28, 12);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      HabitforgeApp(
        home: Home(game: Game(dayOf(now)), save: (_) async {}, now: () => now),
      ),
    );
    Color card() => tester.widget<Material>(find.byType(Material).at(3)).color!;
    Color background() =>
        Theme.of(tester.element(find.text('Seu herói espera por você')))
            .scaffoldBackgroundColor;
    expect(background(), lightScheme.surface);
    final before = card();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(background(), darkScheme.surface);
    expect(card(), isNot(before));
  });
}
