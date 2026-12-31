import 'package:material_ui/material_ui.dart';

import 'game.dart';
import 'scene.dart' show vocationColor;

// Cores, tipografia e peças do projeto "Habitforge" no Stitch.

/// Cores do jogo, fora do Material: cada uma tem par claro e escuro.
class GameColors {
  const GameColors({
    required this.hp,
    required this.hpSoft,
    required this.monster,
    required this.monsterSoft,
    required this.xp,
    required this.xpSoft,
    required this.gold,
    required this.goldSoft,
    required this.onGoldSoft,
    required this.vocations,
    required this.onVocation,
    required this.card,
    required this.muted,
    required this.raised,
    required this.field,
    required this.sheet,
    required this.selectedTab,
  });
  final Color hp, hpSoft, monster, monsterSoft, xp, xpSoft;
  final Color gold, goldSoft, onGoldSoft;

  /// Na ordem de [Vocation].
  final List<Color> vocations;
  final Color onVocation;

  /// Cartão comum, cartão apagado, opção sobre painel, campo de texto e
  /// fundo de painel ou diálogo, e aba selecionada.
  final Color card, muted, raised, field, sheet, selectedTab;

  Color vocation(Vocation v) => vocations[v.index];

  /// Fundo do cartão da vocação selecionada.
  Color picked(Vocation v) => Color.lerp(card, vocation(v), 0.06)!;
}

final lightColors = GameColors(
  hp: const Color(0xFFC92A2A),
  hpSoft: const Color(0xFFFFE3E3),
  monster: const Color(0xFF6E3CBC),
  monsterSoft: const Color(0xFFF3EBFF),
  xp: const Color(0xFF237A37),
  xpSoft: const Color(0xFFDCFCE3),
  gold: const Color(0xFF9F6D00),
  goldSoft: const Color(0xFFFFF3D1),
  onGoldSoft: const Color(0xFF432C00),
  vocations: [for (final v in Vocation.values) vocationColor(v)],
  onVocation: Colors.white,
  card: lightScheme.surfaceContainerLowest,
  muted: lightScheme.surfaceContainerLow,
  raised: lightScheme.surfaceContainerLowest,
  field: lightScheme.surfaceContainerLowest,
  sheet: lightScheme.surface,
  selectedTab: lightScheme.surfaceContainerLowest,
);

final darkColors = GameColors(
  hp: const Color(0xFFFF8A80),
  hpSoft: const Color(0xFF4A1C1C),
  monster: const Color(0xFFC9A7FF),
  monsterSoft: const Color(0xFF35254F),
  xp: const Color(0xFF89D98D),
  xpSoft: const Color(0xFF1B3D22),
  gold: const Color(0xFFFEBA45),
  goldSoft: const Color(0xFF3D2C00),
  onGoldSoft: const Color(0xFFFFE9CD),
  vocations: const [
    Color(0xFFFF8A80),
    Color(0xFF89D98D),
    Color(0xFF6FD6D2),
    Color(0xFFC9A7FF),
  ],
  onVocation: darkScheme.surface,
  card: darkScheme.surfaceContainer,
  muted: darkScheme.surfaceContainerHigh,
  raised: darkScheme.surfaceContainerHigh,
  field: darkScheme.surface,
  sheet: darkScheme.surfaceContainer,
  selectedTab: darkScheme.surfaceContainerHighest,
);

const lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF005688),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFD3E9FF),
  onPrimaryContainer: Color(0xFF001D33),
  secondary: Color(0xFF1D6C2E),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFC7F5C8),
  onSecondaryContainer: Color(0xFF002107),
  tertiary: Color(0xFF704B00),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFFE9CD),
  onTertiaryContainer: Color(0xFF281800),
  error: Color(0xFFBA1A1A),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFFDAD6),
  onErrorContainer: Color(0xFF410002),
  surface: Color(0xFFFDF9EF),
  onSurface: Color(0xFF1C1C16),
  surfaceDim: Color(0xFFDDDAD0),
  surfaceBright: Color(0xFFFDF9EF),
  surfaceContainerLowest: Color(0xFFFFFFFF),
  surfaceContainerLow: Color(0xFFF7F3E9),
  surfaceContainer: Color(0xFFF1EEE4),
  surfaceContainerHigh: Color(0xFFECE8DE),
  surfaceContainerHighest: Color(0xFFE6E2D8),
  onSurfaceVariant: Color(0xFF404750),
  outline: Color(0xFF717881),
  outlineVariant: Color(0xFFC0C7D1),
  inverseSurface: Color(0xFF31312A),
  onInverseSurface: Color(0xFFF4F0E7),
  inversePrimary: Color(0xFF97CBFF),
);

const darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF97CBFF),
  onPrimary: Color(0xFF003353),
  primaryContainer: Color(0xFF004A76),
  onPrimaryContainer: Color(0xFFD3E9FF),
  secondary: Color(0xFF89D98D),
  onSecondary: Color(0xFF003910),
  secondaryContainer: Color(0xFF015B1F),
  onSecondaryContainer: Color(0xFFC7F5C8),
  tertiary: Color(0xFFFEBA45),
  onTertiary: Color(0xFF432C00),
  tertiaryContainer: Color(0xFF604100),
  onTertiaryContainer: Color(0xFFFFE9CD),
  error: Color(0xFFFFB4AB),
  onError: Color(0xFF690005),
  errorContainer: Color(0xFF93000A),
  onErrorContainer: Color(0xFFFFDAD6),
  surface: Color(0xFF14140E),
  onSurface: Color(0xFFE6E2D8),
  surfaceDim: Color(0xFF14140E),
  surfaceBright: Color(0xFF3A3933),
  surfaceContainerLowest: Color(0xFF0F0E09),
  surfaceContainerLow: Color(0xFF1C1C16),
  surfaceContainer: Color(0xFF20201A),
  surfaceContainerHigh: Color(0xFF2B2A24),
  surfaceContainerHighest: Color(0xFF36352E),
  onSurfaceVariant: Color(0xFFC0C7D1),
  outline: Color(0xFF8A919B),
  outlineVariant: Color(0xFF404750),
  inverseSurface: Color(0xFFE6E2D8),
  onInverseSurface: Color(0xFF31312A),
  inversePrimary: Color(0xFF00639B),
);

TextStyle _style(String family, double size, double line, int weight) =>
    TextStyle(
      fontFamily: family,
      fontSize: size,
      height: line / size,
      fontWeight: FontWeight(weight),
      letterSpacing: 0,
    );
final _text = TextTheme(
  headlineLarge: _style('Fredoka', 28, 34, 600),
  headlineMedium: _style('Fredoka', 24, 30, 600),
  headlineSmall: _style('Fredoka', 20, 26, 600),
  titleLarge: _style('Fredoka', 20, 26, 600),
  titleMedium: _style('Fredoka', 16, 22, 600),
  titleSmall: _style('Fredoka', 14, 18, 600),
  bodyLarge: _style('InstrumentSans', 15, 21, 500),
  bodyMedium: _style('InstrumentSans', 14, 20, 400),
  bodySmall: _style('InstrumentSans', 12, 16, 400),
  labelLarge: _style('InstrumentSans', 14, 18, 600),
  labelMedium: _style('InstrumentSans', 12, 16, 600),
  labelSmall: _style('InstrumentSans', 12, 16, 600),
);

final lightTheme = _theme(lightScheme, lightColors);
final darkTheme = _theme(darkScheme, darkColors);

ThemeData _theme(ColorScheme scheme, GameColors colors) => ThemeData(
  colorScheme: scheme,
  fontFamily: 'InstrumentSans',
  textTheme: _text,
  scaffoldBackgroundColor: scheme.surface,
  appBarTheme: AppBarTheme(
    toolbarHeight: 64,
    backgroundColor: scheme.surfaceContainerLow,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    titleTextStyle: _text.titleMedium!.copyWith(color: scheme.onSurface),
    shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      disabledBackgroundColor: scheme.surfaceContainerHighest,
      disabledForegroundColor: scheme.onSurfaceVariant,
    ),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: scheme.primary,
    foregroundColor: scheme.onPrimary,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
  ),
  bottomSheetTheme: BottomSheetThemeData(
    backgroundColor: colors.sheet,
    dragHandleColor: scheme.outlineVariant,
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: colors.sheet,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(color: scheme.outlineVariant),
    ),
  ),
);

extension Styles on BuildContext {
  TextTheme get text => Theme.of(this).textTheme;
  ColorScheme get scheme => Theme.of(this).colorScheme;
  GameColors get colors =>
      scheme.brightness == Brightness.dark ? darkColors : lightColors;
}

typedef Act = void Function(VoidCallback change);

const difficultyNames = ['Fácil', 'Média', 'Difícil'];
const difficultyIcons = [
  Icons.signal_cellular_alt_1_bar,
  Icons.signal_cellular_alt_2_bar,
  Icons.signal_cellular_alt,
];

const vocationInfo = {
  Vocation.cavaleiro: (
    'Cavaleiro',
    'Mais vida, e a primeira falha do dia dói metade. Dano menor.',
    Icons.shield,
    'Defesa',
  ),
  Vocation.sentinela: (
    'Sentinela',
    'Arqueiro: mais ouro e itens, e afazeres também ferem monstros. Sem proteção.',
    Icons.forest,
    'Fortuna',
  ),
  Vocation.druida: (
    'Druida',
    'Recupera vida a cada diária cumprida. Dano menor.',
    Icons.spa,
    'Cura',
  ),
  Vocation.feiticeiro: (
    'Feiticeiro',
    'Dano cresce com a sequência de dias. Pouca vida.',
    Icons.auto_fix_high,
    'Ataque',
  ),
};

String plural(int n, String one, String many) => '$n ${n == 1 ? one : many}';

/// Abre uma tela por cima. O "Desfazer" some antes, porque ele troca o
/// personagem inteiro e a tela ficaria com o antigo.
Future<void> openPage(BuildContext context, Widget page) {
  ScaffoldMessenger.of(context).removeCurrentSnackBar();
  return Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String body,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Voltar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

/// Cartão liso com borda fina; vira botão quando recebe [onTap].
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color,
    this.border,
    this.borderWidth = 1,
    this.radius = 12,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
  });
  final Widget child;
  final Color? color, border;
  final double borderWidth, radius;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? context.colors.card,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(
        color: border ?? context.scheme.outlineVariant,
        width: borderWidth,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Cartão com nome, valor e barra.
class StatBar extends StatelessWidget {
  const StatBar(
    this.icon,
    this.label,
    this.value,
    this.max,
    this.color,
    this.track, {
    super.key,
    this.big = false,
  });
  final IconData icon;
  final String label;
  final int value, max;
  final Color color, track;
  final bool big;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Column(
      spacing: 4,
      children: [
        Row(
          spacing: 4,
          children: [
            Icon(icon, size: 16, color: color),
            Expanded(
              child: Text(
                label,
                style: big ? context.text.titleMedium : context.text.labelSmall,
              ),
            ),
            Text(
              '$value/$max',
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
        ExcludeSemantics(
          child: LinearProgressIndicator(
            value: value / max,
            minHeight: big ? 10 : 8,
            borderRadius: BorderRadius.circular(99),
            color: color,
            backgroundColor: track,
          ),
        ),
      ],
    ),
  );
}

/// Aviso colorido com ícone.
class Notice extends StatelessWidget {
  const Notice(this.icon, this.text, this.color, this.onColor, {super.key});
  final IconData icon;
  final String text;
  final Color color, onColor;

  @override
  Widget build(BuildContext context) => Panel(
    color: color,
    border: onColor.withValues(alpha: 0.4),
    child: Row(
      spacing: 12,
      children: [
        Icon(icon, size: 22, color: onColor),
        Expanded(
          child: Text(
            text,
            style: context.text.bodyMedium!.copyWith(color: onColor),
          ),
        ),
      ],
    ),
  );
}

class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    this.icon,
    this.color,
    this.onColor,
    this.border,
    this.radius = 99,
    this.style,
  });
  final String label;
  final IconData? icon;
  final Color? color, onColor, border;
  final double radius;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fg = onColor ?? context.scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? context.scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(radius),
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (icon != null) Icon(icon, size: 16, color: fg),
          Flexible(
            child: Text(
              label,
              style: (style ?? context.text.labelSmall!).copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class GoldPill extends StatelessWidget {
  const GoldPill(this.amount, {super.key});
  final int amount;
  @override
  Widget build(BuildContext context) => Pill(
    '$amount de ouro',
    icon: Icons.monetization_on_outlined,
    color: context.colors.goldSoft,
    onColor: context.colors.onGoldSoft,
    border: context.colors.gold,
    style: context.text.titleSmall,
  );
}

/// Ícone dentro de um círculo.
class Disc extends StatelessWidget {
  const Disc(this.icon, {super.key, this.size = 56, this.color, this.onColor});
  final IconData icon;
  final double size;
  final Color? color, onColor;
  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: color ?? context.scheme.primaryContainer,
    foregroundColor: onColor ?? context.scheme.onPrimaryContainer,
    child: Icon(icon, size: size * 0.54),
  );
}

/// Uma opção de um grupo, com alvo de toque de 48.
class Choice extends StatelessWidget {
  const Choice(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
    this.icon,
    this.semanticLabel,
    this.flat = false,
    this.color,
    this.accent,
  });
  final String label;
  final String? semanticLabel;
  final bool selected, flat;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color, accent;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: semanticLabel ?? label,
    excludeSemantics: true,
    onTap: onTap,
    child: Panel(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      color: selected
          ? color ?? context.scheme.primaryContainer
          : flat
          ? Colors.transparent
          : context.colors.raised,
      border: selected
          ? accent ?? context.scheme.primary
          : flat
          ? Colors.transparent
          : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            if (icon != null) Icon(icon, size: 16),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.text.labelLarge!.copyWith(
                  color: selected
                      ? context.scheme.onSurface
                      : context.scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Opções lado a lado; [tray] as junta numa bandeja, como abas.
class Choices extends StatelessWidget {
  const Choices(this.children, {super.key, this.tray = false});
  final List<Widget> children;
  final bool tray;
  @override
  Widget build(BuildContext context) {
    final row = Row(
      spacing: 4,
      children: [for (final c in children) Expanded(child: c)],
    );
    return tray
        ? Panel(
            color: context.scheme.surfaceContainerHigh,
            radius: 16,
            padding: const EdgeInsets.all(4),
            child: row,
          )
        : row;
  }
}

Widget _art(String name, double size) => Image.asset(
  'assets/images/items/$name.png',
  width: size,
  height: size,
  fit: BoxFit.contain,
  filterQuality: FilterQuality.medium,
  excludeFromSemantics: true,
);

/// Item em pixel art sobre fundo creme.
Widget artTile(BuildContext context, String name, {double size = 48}) =>
    Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.muted,
        borderRadius: BorderRadius.circular(size / 4),
      ),
      child: _art(name, size * 0.8),
    );

/// Item equipável: o brilho cresce de +1 a +7.
Widget itemTile(BuildContext context, Item i, {double size = 48}) =>
    DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size / 4),
        boxShadow: i.plus == 0
            ? null
            : [
                BoxShadow(
                  color: context.colors.gold.withValues(
                    alpha: 0.15 + 0.1 * i.plus,
                  ),
                  blurRadius: 4 + 4.0 * i.plus,
                ),
                BoxShadow(color: context.colors.gold, spreadRadius: 2),
              ],
      ),
      child: artTile(context, '${i.slot.name}_${i.tier}', size: size),
    );

/// Tela simples: conteúdo rolável e um único botão fixo embaixo.
class ActionPage extends StatelessWidget {
  const ActionPage({
    super.key,
    this.title,
    this.trailing,
    required this.children,
    required this.action,
    required this.onAction,
    this.center = false,
  });
  final String? title;
  final Widget? trailing;
  final List<Widget> children;
  final String action;
  final VoidCallback? onAction;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final list = SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: children,
      ),
    );
    return Scaffold(
      appBar: title == null
          ? null
          : AppBar(
              title: Text(title!),
              actionsPadding: const EdgeInsets.only(right: 16),
              actions: [?trailing],
            ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: center ? Center(child: list) : list),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(onPressed: onAction, child: Text(action)),
            ),
          ],
        ),
      ),
    );
  }
}
