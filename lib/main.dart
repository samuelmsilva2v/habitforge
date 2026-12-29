import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'balance.dart';
import 'game.dart';
import 'store.dart';
import 'tabs.dart';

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
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3F7D4E),
        surface: const Color(0xFFF6EFDC),
      ),
      cardTheme: const CardThemeData(color: Color(0xFFFFFAEC)),
    ),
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
            builder: (_) => _YesterdayDialog(open),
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
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () => act(() => game = Game.fromJson(jsonDecode(before))),
        ),
      ),
    );
  }

  void _showDeath() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Você morreu'),
      content: Text(
        game.corpse == null
            ? 'Você acorda no vilarejo, mais fraco, mas de pé.'
            : 'Seus pertences ficaram onde você caiu. Cumpra todas as '
                  'diárias do próximo dia ativo para recuperá-los.',
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Levantar'),
        ),
      ],
    ),
  );

  Future<void> _travel() async {
    if (game.travelTo != null && game.travelTo! >= game.day) {
      final cancel = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Modo viagem'),
          content: Text(
            'Diárias pausadas de ${shortDate(game.travelFrom!)} '
            'a ${shortDate(game.travelTo!)}.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Encerrar viagem'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Manter'),
            ),
          ],
        ),
      );
      if (cancel == true && mounted) act(game.cancelTravel);
      return;
    }
    final today = dateOf(game.day);
    final range = await showDateRangePicker(
      context: context,
      helpText: 'Quando você viaja?',
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (range == null || !mounted) return;
    int noon(DateTime d) => dayOf(DateTime(d.year, d.month, d.day, 12));
    act(() => game.setTravel(noon(range.start), noon(range.end)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Nível ${game.level}'),
        actions: [
          Center(child: Text('${game.gold} de ouro')),
          IconButton(
            tooltip: 'Modo viagem',
            onPressed: _travel,
            icon: Icon(
              game.travelling(game.day)
                  ? Icons.luggage
                  : Icons.luggage_outlined,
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
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          const NavigationDestination(icon: Icon(Icons.shield), label: 'Herói'),
          const NavigationDestination(
            icon: Icon(Icons.checklist),
            label: 'Tarefas',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible:
                  game.freePoints > 0 ||
                  (game.vocation == null && game.level >= vocationLevel),
              child: const Icon(Icons.person),
            ),
            label: 'Personagem',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront),
            label: 'Loja',
          ),
        ],
      ),
    );
  }
}

class _YesterdayDialog extends StatefulWidget {
  const _YesterdayDialog(this.tasks);
  final List<Task> tasks;
  @override
  State<_YesterdayDialog> createState() => _YesterdayDialogState();
}

class _YesterdayDialogState extends State<_YesterdayDialog> {
  final done = <Task>{};

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: AlertDialog(
      title: const Text('Você fez isto ontem?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('O que ficar desmarcado vai causar dano.'),
            for (final t in widget.tasks)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.title),
                value: done.contains(t),
                onChanged: (v) =>
                    setState(() => v! ? done.add(t) : done.remove(t)),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, done),
          child: const Text('Começar o dia'),
        ),
      ],
    ),
  );
}
