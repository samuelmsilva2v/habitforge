import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'game.dart';
import 'pages.dart';
import 'store.dart';
import 'tabs.dart';
import 'ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final store = await Store.open();
    final game = await store.load() ?? Game(dayOf(DateTime.now()));
    runApp(
      HabitforgeApp(
        home: Home(game: game, save: store.save),
      ),
    );
  } catch (e) {
    // Sem abrir o jogo: gravar por cima apagaria o personagem.
    runApp(
      HabitforgeApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Não foi possível abrir seu personagem. '
                'Nada foi apagado.\n\n$e',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HabitforgeApp extends StatelessWidget {
  const HabitforgeApp({super.key, required this.home});
  final Widget home;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Habitforge',
    debugShowCheckedModeBanner: false,
    locale: const Locale('pt', 'BR'),
    supportedLocales: const [Locale('pt', 'BR')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: lightTheme,
    darkTheme: darkTheme,
    home: home,
  );
}

class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.game,
    required this.save,
    this.now = DateTime.now,
  });
  final Game game;
  final Future<void> Function(Game) save;
  final DateTime Function() now;

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with WidgetsBindingObserver {
  late Game game = widget.game;
  int tab = 0;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkDay());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _checkDay();
  }

  bool get _dayIsOver => dayOf(widget.now()) > game.day;

  Future<void> _checkDay() async {
    if (_closing || !_dayIsOver) return;
    _closing = true;
    final today = dayOf(widget.now());
    final open = game.unconfirmed(today);
    final done = open.isEmpty
        ? <Task>{}
        : await showDialog<Set<Task>>(
            context: context,
            barrierDismissible: false,
            builder: (_) => YesterdayDialog(open),
          );
    _closing = false;
    if (!mounted || done == null) return;
    _apply(() => game.closeDays(today, done));
  }

  /// Toda mudança passa por aqui: cobra dias pendentes, grava e avisa.
  void act(VoidCallback change) {
    if (_dayIsOver) {
      _checkDay();
      return;
    }
    _apply(change);
  }

  void _apply(VoidCallback change) {
    ScaffoldMessenger.of(context).clearSnackBars();
    final deaths = game.deaths, level = game.level, hp = game.hp;
    setState(change);
    unawaited(_save());
    if (game.deaths > deaths) {
      HapticFeedback.heavyImpact();
      _showDeath();
    } else if (game.level > level || game.hp < hp) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _save() async {
    try {
      await widget.save(game);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Não foi possível salvar: $e')));
    }
  }

  void _tapHabit(Task t) {
    final before = jsonEncode(game.toJson());
    act(() => game.tapHabit(t));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(game.log.last),
        persist: false,
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => act(() => game = Game.fromJson(jsonDecode(before))),
        ),
      ),
    );
  }

  void _showDeath() => showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (_) => DeathDialog(game),
  );

  Widget _destination(int i, IconData icon, IconData active, String label) {
    final on = tab == i;
    final color = on
        ? context.scheme.onPrimaryContainer
        : context.scheme.onSurfaceVariant;
    return Expanded(
      child: Semantics(
        selected: on,
        button: true,
        child: Material(
          color: on ? context.scheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => tab = i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Badge(
                    isLabelVisible:
                        i == 2 &&
                        (game.freePoints > 0 || canChooseVocation(game)),
                    backgroundColor: context.colors.hp,
                    child: Icon(on ? active : icon, size: 22, color: color),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSmall!.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = game.vocation;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Disc(
              vocationInfo[v]?.$3 ?? Icons.shield_outlined,
              size: 32,
              color: v == null
                  ? context.scheme.primary
                  : context.colors.vocation(v),
              onColor: v == null
                  ? context.scheme.onPrimary
                  : context.colors.onVocation,
            ),
            Flexible(
              child: Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'Nível ${game.level}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        actionsPadding: const EdgeInsets.only(right: 16),
        actions: [
          GoldPill(game.gold),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: 'Modo viagem',
            onPressed: () =>
                openPage(context, TravelPage(game: game, act: act)),
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              backgroundColor: context.colors.card,
              side: BorderSide(color: context.scheme.outlineVariant),
            ),
            icon: Icon(
              game.travelling(game.day)
                  ? Icons.luggage
                  : Icons.luggage_outlined,
              size: 22,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (tab) {
          0 => HeroTab(game: game, act: act, onHabit: _tapHabit),
          1 => TasksTab(game: game, act: act),
          2 => CharacterTab(game: game, act: act),
          _ => ShopTab(game: game, act: act),
        },
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.scheme.surfaceContainerLow,
          border: Border(top: BorderSide(color: context.scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              spacing: 4,
              children: [
                _destination(0, Icons.shield_outlined, Icons.shield, 'Herói'),
                _destination(1, Icons.checklist, Icons.checklist, 'Tarefas'),
                _destination(
                  2,
                  Icons.person_outline,
                  Icons.person,
                  'Personagem',
                ),
                _destination(
                  3,
                  Icons.storefront_outlined,
                  Icons.storefront,
                  'Loja',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
