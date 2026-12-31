import 'package:material_ui/material_ui.dart';

import 'balance.dart';
import 'game.dart';
import 'pages.dart';
import 'scene.dart';
import 'ui.dart';

const _types = [
  ('Diária', Icons.event_repeat),
  ('Hábito', Icons.bolt),
  ('Afazer', Icons.task_alt),
];
const _weekdays = [
  ('Seg', 'Segunda-feira'),
  ('Ter', 'Terça-feira'),
  ('Qua', 'Quarta-feira'),
  ('Qui', 'Quinta-feira'),
  ('Sex', 'Sexta-feira'),
  ('Sáb', 'Sábado'),
  ('Dom', 'Domingo'),
];
const _slots = [
  ('Arma', Icons.colorize),
  ('Armadura', Icons.checkroom),
  ('Capacete', Icons.sports_mma),
  ('Escudo', Icons.shield_outlined),
];
const _attrs = {
  Attr.forca: ('Força', 'Mais dano nos monstros'),
  Attr.vigor: ('Vigor', 'Mais vida e menos dano ao falhar'),
  Attr.disciplina: ('Disciplina', 'XP extra que cresce com a sequência'),
  Attr.sorte: ('Sorte', 'Mais ouro, itens e chance no aprimoramento'),
};

class _Header extends StatelessWidget {
  const _Header(this.text, {this.icon, this.color, this.trailing});
  final String text;
  final IconData? icon;
  final Color? color;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      spacing: 4,
      children: [
        if (icon != null) Icon(icon, size: 18, color: color),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: context.text.titleMedium),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Lista com o espaçamento padrão das abas.
class _TabList extends StatelessWidget {
  const _TabList(this.children, {this.bottom = 16});
  final List<Widget> children;
  final double bottom;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(16, 12, 16, bottom),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: children,
    ),
  );
}

/// Dois cartões por linha, com a mesma altura.
Widget _pair(Widget a, Widget b) => IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Expanded(child: a),
      Expanded(child: b),
    ],
  ),
);

// ---------- Herói ----------

class HeroTab extends StatefulWidget {
  const HeroTab({
    super.key,
    required this.game,
    required this.act,
    required this.onHabit,
  });
  final Game game;
  final Act act;
  final void Function(Task) onHabit;
  @override
  State<HeroTab> createState() => _HeroTabState();
}

class _HeroTabState extends State<HeroTab> {
  bool fullLog = false;

  Widget _check(Task t) {
    final done = t.doneDay == widget.game.day;
    final d = t.difficulty.index;
    final easy = t.difficulty == Difficulty.easy && !done;
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Panel(
          padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
          color: done ? context.colors.muted : null,
          onTap: () => widget.act(() => widget.game.toggle(t)),
          child: Row(
            spacing: 8,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: done ? context.scheme.secondary : null,
                  borderRadius: BorderRadius.circular(
                    t.type == TaskType.todo ? 18 : 12,
                  ),
                  border: Border.all(
                    width: 2,
                    color: done
                        ? context.scheme.secondary
                        : context.scheme.primary,
                  ),
                ),
                child: done
                    ? Icon(
                        Icons.check,
                        size: 20,
                        color: context.scheme.onSecondary,
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  t.title,
                  style: context.text.bodyLarge!.copyWith(
                    color: done ? context.scheme.onSurfaceVariant : null,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Pill(
                difficultyNames[d] + (done ? ' · Feita' : ''),
                icon: done ? null : difficultyIcons[d],
                radius: 8,
                color: easy
                    ? context.scheme.secondaryContainer
                    : done
                    ? context.scheme.surfaceContainer
                    : null,
                onColor: easy ? context.scheme.onSecondaryContainer : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _habit(Task t) => Panel(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.title, style: context.text.bodyLarge),
              Text(
                '${t.negative ? 'Hábito ruim' : 'Bom'}'
                ' · ${t.countOn(widget.game.day)}x hoje',
                style: context.text.labelSmall!.copyWith(
                  color: t.negative
                      ? context.scheme.error
                      : context.scheme.secondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: t.negative ? 'Cedi: ${t.title}' : 'Fiz: ${t.title}',
          onPressed: () => widget.onHabit(t),
          style: IconButton.styleFrom(
            minimumSize: const Size(48, 48),
            backgroundColor: t.negative
                ? context.scheme.errorContainer
                : context.scheme.secondaryContainer,
            foregroundColor: t.negative
                ? context.scheme.onErrorContainer
                : context.scheme.onSecondaryContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: Icon(t.negative ? Icons.remove : Icons.add),
        ),
      ],
    ),
  );

  String _corpseText(Game g, int pending, bool hasDailies) {
    final c = g.corpse!;
    final n = c.items.length + c.potions;
    final what = n == 1 ? 'seu item' : 'seus $n itens';
    if (c.day == g.day || !hasDailies) {
      return 'Pertences caídos: cumpra todas as diárias do próximo dia ativo '
          'para recuperar $what.';
    }
    return pending == 0
        ? 'Tudo cumprido: você recupera $what na virada do dia.'
        : 'Pertences caídos: cumpra mais '
              '${plural(pending, 'diária', 'diárias')} hoje para recuperar '
              '$what.';
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final dailies = g.tasks.where((t) => g.isDue(t, g.day)).toList();
    final habits = g.tasks.where((t) => t.type == TaskType.habit);
    final todos = g.tasks.where((t) => t.type == TaskType.todo);
    final pending = dailies.where((t) => t.doneDay != g.day);
    final done = dailies.where((t) => t.doneDay == g.day);
    final floor = Game.xpForLevel(g.level);

    return ListView(
      children: [
        if (g.corpse != null)
          Container(
            color: context.scheme.tertiaryContainer,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  Icons.backpack_outlined,
                  color: context.scheme.onTertiaryContainer,
                ),
                Expanded(
                  child: Text(
                    _corpseText(g, pending.length, dailies.isNotEmpty),
                    style: context.text.labelMedium!.copyWith(
                      color: context.scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 12,
                children: [
                  Semantics(
                    button: true,
                    label: 'Personalizar herói',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () =>
                          openPage(context, LookPage(game: g, act: widget.act)),
                      child: HeroArt(g, size: 104),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      spacing: 8,
                      children: [
                        StatBar(
                          Icons.favorite,
                          'Vida',
                          g.hp,
                          g.maxHp,
                          context.colors.hp,
                          context.colors.hpSoft,
                        ),
                        StatBar(
                          Icons.star,
                          'XP',
                          g.xp - floor,
                          Game.xpForLevel(g.level + 1) - floor,
                          context.colors.xp,
                          context.colors.xpSoft,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (g.tasks.isEmpty)
                _welcome()
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: Pill(
                        'Sequência: ${plural(g.streak, 'dia', 'dias')}',
                        icon: Icons.local_fire_department,
                        color: context.scheme.primaryContainer,
                        onColor: context.scheme.onPrimaryContainer,
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: g.potions > 0 && g.hp < g.maxHp
                          ? () => widget.act(g.drinkPotion)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: context.colors.hpSoft,
                        foregroundColor: context.colors.hp,
                        side: g.potions > 0 && g.hp < g.maxHp
                            ? BorderSide(color: context.colors.hp)
                            : null,
                      ),
                      icon: const Icon(Icons.science_outlined, size: 18),
                      label: Text('Poção (${g.potions})'),
                    ),
                  ],
                ),
              if (g.tasks.isNotEmpty) _hunt(g),
              if (g.travelling(g.day))
                Notice(
                  Icons.luggage,
                  'Em viagem: diárias pausadas.',
                  context.scheme.primaryContainer,
                  context.scheme.onPrimaryContainer,
                )
              else if (dailies.isNotEmpty) ...[
                _Header(
                  'Diárias de hoje',
                  trailing: Text(
                    pending.isEmpty
                        ? 'Tudo cumprido'
                        : plural(pending.length, 'pendente', 'pendentes'),
                    style: context.text.labelSmall!.copyWith(
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final t in pending) _check(t),
                for (final t in done) _check(t),
              ],
              if (habits.isNotEmpty) const _Header('Hábitos'),
              for (final t in habits) _habit(t),
              if (todos.isNotEmpty) const _Header('Afazeres'),
              for (final t in todos) _check(t),
              if (g.tasks.isNotEmpty) _log(g),
            ],
          ),
        ),
      ],
    );
  }

  Widget _hunt(Game g) => Semantics(
    button: true,
    child: Panel(
      onTap: () {
        final blow = g.unseenDamage;
        var ok = false; // o dia pode ter virado
        widget.act(() {
          g.unseenDamage = 0;
          ok = true;
        });
        if (ok) {
          openPage(context, HuntPage(game: g, act: widget.act, blow: blow));
        }
      },
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.pest_control, size: 22, color: context.colors.monster),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Missão', style: context.text.titleMedium),
                Text(
                  !g.hunting
                      ? 'Opcional: escolha um monstro'
                      : g.fighting
                      ? '${g.monsterName} · ${g.monsterHpLeft}/${g.monsterMaxHp}'
                      : '${g.monsterName} derrotado!',
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    ),
  );

  Widget _welcome() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Panel(
      radius: 16,
      padding: const EdgeInsets.all(24),
      child: Column(
        spacing: 12,
        children: [
          Disc(vocationInfo[widget.game.vocation]?.$3 ?? Icons.shield),
          Text(
            'Seu herói espera por você',
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          const Text(
            'Crie sua primeira tarefa. Cumpri-la rende XP e ouro.',
            textAlign: TextAlign.center,
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => editTask(context, widget.game, widget.act),
              child: const Text('Criar primeira tarefa'),
            ),
          ),
        ],
      ),
    ),
  );

  /// Mostra a última linha; tocar abre as oito mais recentes.
  Widget _log(Game g) => Semantics(
    button: true,
    hint: fullLog ? 'Recolher o registro' : 'Ver mais do registro',
    child: Panel(
      color: context.scheme.surfaceContainerLow,
      onTap: () => setState(() => fullLog = !fullLog),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Icon(Icons.history, size: 16, color: context.scheme.onSurfaceVariant),
          Expanded(
            child: Text(
              g.log.reversed.take(fullLog ? 8 : 1).join('\n'),
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                color: context.scheme.onSurfaceVariant,
              ),
            ),
          ),
          Icon(fullLog ? Icons.expand_less : Icons.expand_more, size: 16),
        ],
      ),
    ),
  );
}

// ---------- Tarefas ----------

Future<void> editTask(
  BuildContext context,
  Game game,
  Act act, [
  Task? task,
]) async {
  final r = await showModalBottomSheet<_TaskDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _TaskForm(task),
  );
  if (r == null) return;
  act(() {
    if (task == null) {
      game.addTask(
        r.title,
        r.type,
        difficulty: r.difficulty,
        weekdays: r.weekdays,
        negative: r.type == TaskType.habit && r.negative,
      );
    } else {
      task
        ..title = r.title
        ..difficulty = r.difficulty
        ..weekdays = r.weekdays
        ..negative = r.negative;
    }
  });
}

class TasksTab extends StatelessWidget {
  const TasksTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;

  String _describe(Task t) => [
    difficultyNames[t.difficulty.index],
    switch (t.type) {
      TaskType.habit => t.negative ? 'Negativo (−)' : 'Positivo (+)',
      TaskType.todo => 'Tarefa única',
      TaskType.daily when t.weekdays.length == 7 => 'Todos os dias',
      TaskType.daily => [
        for (var d = 1; d <= 7; d++)
          if (t.weekdays.contains(d)) _weekdays[d - 1].$1,
      ].join(', '),
    },
  ].join(' · ');

  Widget _row(BuildContext context, Task t) => Panel(
    padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
    onTap: () => editTask(context, game, act, t),
    child: Row(
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(t.title, style: context.text.bodyLarge),
              Text(
                _describe(t),
                style: context.text.labelSmall!.copyWith(
                  color: t.type != TaskType.habit
                      ? context.scheme.onSurfaceVariant
                      : t.negative
                      ? context.scheme.error
                      : context.scheme.secondary,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Excluir ${t.title}',
          color: context.scheme.error,
          icon: const Icon(Icons.delete_outline, size: 20),
          onPressed: () async {
            if (await confirm(
              context,
              'Excluir tarefa?',
              '"${t.title}" será removida.',
              'Excluir',
            )) {
              act(() => game.tasks.remove(t));
            }
          },
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => editTask(context, game, act),
      icon: const Icon(Icons.add),
      label: const Text('Nova tarefa'),
    ),
    body: game.tasks.isEmpty
        ? const Center(child: Text('Nenhuma tarefa ainda.'))
        : _TabList(bottom: 88, [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Gerenciar tarefas',
                    style: context.text.headlineSmall,
                  ),
                ),
                Text(
                  'Toque para editar',
                  style: context.text.labelSmall!.copyWith(
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            for (final type in TaskType.values)
              if (game.tasks.any((t) => t.type == type)) ...[
                _Header(
                  _types[type.index].$1,
                  icon: _types[type.index].$2,
                  color: [
                    context.scheme.primary,
                    context.scheme.secondary,
                    context.scheme.tertiary,
                  ][type.index],
                ),
                for (final t in game.tasks.where((t) => t.type == type))
                  _row(context, t),
              ],
          ]),
  );
}

typedef _TaskDraft = ({
  String title,
  TaskType type,
  Difficulty difficulty,
  Set<int> weekdays,
  bool negative,
});

class _TaskForm extends StatefulWidget {
  const _TaskForm(this.task);
  final Task? task;
  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  late final title = TextEditingController(text: widget.task?.title);
  late TaskType type = widget.task?.type ?? TaskType.daily;
  late Difficulty difficulty = widget.task?.difficulty ?? Difficulty.medium;
  late Set<int> weekdays = {...?widget.task?.weekdays};
  late bool negative = widget.task?.negative ?? false;

  @override
  void initState() {
    super.initState();
    if (widget.task == null) weekdays = {1, 2, 3, 4, 5, 6, 7};
  }

  @override
  void dispose() {
    title.dispose();
    super.dispose();
  }

  Widget _field(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 4,
    children: [
      Text(label, style: context.text.labelLarge),
      child,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final valid =
        title.text.trim().isNotEmpty &&
        (type != TaskType.daily || weekdays.isNotEmpty);
    final border = OutlineInputBorder(borderRadius: BorderRadius.circular(12));
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.task == null ? 'Nova tarefa' : 'Editar tarefa',
                  style: context.text.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: 'Fechar painel',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, size: 22),
              ),
            ],
          ),
          _field(
            'O que você vai fazer?',
            Semantics(
              label: 'O que você vai fazer?',
              child: TextField(
                controller: title,
                autofocus: widget.task == null,
                maxLength: 60,
                style: context.text.bodyLarge,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Ex.: Ler 10 páginas',
                  counterText: '',
                  filled: true,
                  fillColor: context.colors.field,
                  border: border,
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          if (widget.task == null)
            _field(
              'Tipo',
              Choices(tray: true, [
                for (final t in TaskType.values)
                  Choice(
                    _types[t.index].$1,
                    flat: true,
                    selected: type == t,
                    onTap: () => setState(() => type = t),
                  ),
              ]),
            ),
          _field(
            'Dificuldade',
            Choices([
              for (final d in Difficulty.values)
                Choice(
                  difficultyNames[d.index],
                  icon: difficultyIcons[d.index],
                  selected: difficulty == d,
                  onTap: () => setState(() => difficulty = d),
                ),
            ]),
          ),
          if (type == TaskType.daily)
            _field(
              'Dias da semana',
              Choices([
                for (final d in const [7, 1, 2, 3, 4, 5, 6])
                  Choice(
                    _weekdays[d - 1].$1[0],
                    semanticLabel: _weekdays[d - 1].$2,
                    color: context.scheme.secondaryContainer,
                    accent: context.scheme.secondary,
                    selected: weekdays.contains(d),
                    onTap: () => setState(
                      () => weekdays.contains(d)
                          ? weekdays.remove(d)
                          : weekdays.add(d),
                    ),
                  ),
              ]),
            ),
          if (type == TaskType.habit)
            Panel(
              padding: EdgeInsets.zero,
              color: negative
                  ? context.scheme.errorContainer
                  : context.colors.raised,
              border: negative ? context.scheme.error : null,
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                activeTrackColor: context.scheme.error,
                title: Text('É um hábito ruim', style: context.text.labelLarge),
                subtitle: const Text('Cada vez que ceder, você perde vida.'),
                value: negative,
                onChanged: (v) => setState(() => negative = v),
              ),
            ),
          FilledButton(
            onPressed: valid
                ? () => Navigator.pop<_TaskDraft>(context, (
                    title: title.text.trim(),
                    type: type,
                    difficulty: difficulty,
                    weekdays: weekdays,
                    negative: negative,
                  ))
                : null,
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

// ---------- Personagem ----------

class CharacterTab extends StatefulWidget {
  const CharacterTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;
  @override
  State<CharacterTab> createState() => _CharacterTabState();
}

class _CharacterTabState extends State<CharacterTab> {
  int section = 0;
  Game get game => widget.game;
  Act get act => widget.act;

  void _upgrade(Item i) =>
      openPage(context, UpgradePage(game: game, item: i, act: act));

  @override
  Widget build(BuildContext context) => _TabList([
    _look(),
    _vocation(),
    Choices(tray: true, [
      for (final (i, name) in ['Atributos', 'Equipar', 'Cenários'].indexed)
        Choice(
          name,
          flat: true,
          color: context.colors.selectedTab,
          accent: context.scheme.outlineVariant,
          selected: section == i,
          onTap: () => setState(() => section = i),
        ),
    ]),
    ...switch (section) {
      0 => _attributes(),
      1 => _equipment(),
      _ => _regions(),
    },
  ]);

  Widget _look() => Panel(
    radius: 16,
    child: Row(
      spacing: 12,
      children: [
        HeroArt(game, size: 112),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text('Seu herói', style: context.text.titleMedium),
              FilledButton(
                onPressed: () =>
                    openPage(context, LookPage(game: game, act: act)),
                child: const Text('Personalizar'),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _vocation() {
    final v = game.vocation;
    if (v == null) {
      final ready = canChooseVocation(game);
      return Panel(
        radius: 16,
        color: ready ? context.scheme.primaryContainer : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(
              ready ? 'Vocação desbloqueada' : 'Sem vocação',
              style: context.text.titleMedium,
            ),
            Text(
              ready
                  ? 'Escolha o caminho do seu herói.'
                  : 'Você escolhe sua vocação no nível $vocationLevel. '
                        'Até lá, morrer não derruba itens.',
            ),
            if (ready)
              FilledButton(
                onPressed: () =>
                    openPage(context, VocationPage(game: game, act: act)),
                child: const Text('Escolher vocação'),
              ),
          ],
        ),
      );
    }
    final (name, info, icon, _) = vocationInfo[v]!;
    return Panel(
      radius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Pill(
                name,
                icon: icon,
                color: context.colors.vocation(v),
                onColor: context.colors.onVocation,
                style: context.text.titleSmall,
              ),
              Text(
                'Vocação atual',
                style: context.text.labelSmall!.copyWith(
                  color: context.scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          Text(info),
        ],
      ),
    );
  }

  List<Widget> _attributes() => [
    _Header(
      'Distribuir pontos',
      trailing: Pill(
        plural(game.freePoints, 'ponto livre', 'pontos livres'),
        color: context.scheme.primaryContainer,
        onColor: context.scheme.onPrimaryContainer,
      ),
    ),
    for (final e in _attrs.entries)
      Panel(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Row(
          spacing: 8,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Text(e.value.$1, style: context.text.titleMedium),
                      Text(
                        '${game.points(e.key)}',
                        style: context.text.titleSmall!.copyWith(
                          color: context.scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Text(e.value.$2),
                ],
              ),
            ),
            IconButton.filled(
              tooltip: 'Aumentar ${e.value.$1}',
              style: IconButton.styleFrom(
                minimumSize: const Size(48, 48),
                backgroundColor: context.scheme.primaryContainer,
                foregroundColor: context.scheme.onPrimaryContainer,
              ),
              onPressed: game.freePoints > 0
                  ? () => act(() => game.spend(e.key))
                  : null,
              icon: const Icon(Icons.add, size: 22),
            ),
          ],
        ),
      ),
    FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: context.colors.muted,
        foregroundColor: context.scheme.onSurface,
        side: BorderSide(color: context.scheme.outlineVariant),
      ),
      onPressed: game.spent.isNotEmpty && game.gold >= game.respecCost
          ? () => act(game.respec)
          : null,
      icon: const Icon(Icons.restart_alt, size: 18),
      label: Text('Redistribuir (${game.respecCost} de ouro)'),
    ),
  ];

  Widget _slot(Slot s) {
    final i = game.equipped[s];
    final (name, icon) = _slots[s.index];
    final label = Text(
      name,
      style: context.text.labelSmall!.copyWith(
        color: context.scheme.onSurfaceVariant,
      ),
    );
    if (i == null) {
      return Panel(
        radius: 16,
        color: context.colors.muted,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 4,
          children: [
            Icon(icon, size: 32, color: context.scheme.onSurfaceVariant),
            label,
            Text('Vazio', style: context.text.labelSmall),
          ],
        ),
      );
    }
    final canUpgrade = i.plus < 7;
    return Panel(
      radius: 16,
      onTap: canUpgrade ? () => _upgrade(i) : null,
      child: Column(
        spacing: 4,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: itemTile(context, i),
          ),
          label,
          Text(
            i.name,
            textAlign: TextAlign.center,
            style: context.text.titleSmall,
          ),
          Text('Poder ${i.power}'),
          const Spacer(),
          Text(
            canUpgrade ? 'Aprimorar' : 'Nível máximo',
            style: context.text.labelMedium!.copyWith(
              color: context.scheme.tertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _bagItem(Item i) {
    Widget button(String label, Color color, Color on, VoidCallback? tap) =>
        FilledButton(
          onPressed: tap,
          style: FilledButton.styleFrom(
            backgroundColor: color,
            foregroundColor: on,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            textStyle: context.text.labelMedium,
          ),
          child: Text(label, textAlign: TextAlign.center),
        );
    return Panel(
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              itemTile(context, i, size: 40),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(i.name, style: context.text.titleMedium),
                    Text(
                      '${_slots[i.slot.index].$1} · Poder ${i.power}',
                      style: context.text.labelSmall!.copyWith(
                        color: context.scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Choices([
            button(
              'Aprimorar',
              context.colors.goldSoft,
              context.colors.onGoldSoft,
              i.plus < 7 ? () => _upgrade(i) : null,
            ),
            button(
              'Equipar',
              context.scheme.primary,
              context.scheme.onPrimary,
              () => act(() => game.equip(i)),
            ),
            button(
              'Vender por ${i.sellPrice}',
              context.scheme.surfaceContainerHigh,
              context.scheme.onSurface,
              () => act(() => game.sell(i)),
            ),
          ]),
        ],
      ),
    );
  }

  List<Widget> _equipment() => [
    _pair(_slot(Slot.arma), _slot(Slot.armadura)),
    _pair(_slot(Slot.capacete), _slot(Slot.escudo)),
    _Header('Mochila (${game.bag.length})'),
    if (game.bag.isEmpty) const Text('Derrote monstros ou visite a loja.'),
    for (final i in game.bag) _bagItem(i),
  ];

  List<Widget> _regions() => [
    for (final (r, name) in regionNames.indexed)
      () {
        final here = game.region == r, locked = game.level < regionLevels[r];
        return Semantics(
          selected: here,
          child: Panel(
            radius: 16,
            padding: const EdgeInsets.all(16),
            color: here
                ? context.scheme.secondaryContainer
                : locked
                ? context.colors.muted
                : null,
            border: here ? context.scheme.secondary : null,
            borderWidth: here ? 2 : 1,
            onTap: here || locked
                ? null
                : () async {
                    if (game.fighting &&
                        !await confirm(
                          context,
                          'Mudar de cenário?',
                          'A missão atual será abandonada.',
                          'Mudar',
                        )) {
                      return;
                    }
                    act(() => game.travelToRegion(r));
                  },
            child: Row(
              spacing: 12,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        name,
                        style: context.text.titleMedium!.copyWith(
                          color: locked
                              ? context.scheme.onSurfaceVariant
                              : null,
                        ),
                      ),
                      Text(
                        locked
                            ? 'Liberado no nível ${regionLevels[r]}'
                            : const [
                                'Seguro, recompensa baixa.',
                                'Mais recompensa. Na missão, falhar dói 30% mais.',
                                'Melhor recompensa. Na missão, falhar dói 70% mais.',
                              ][r],
                      ),
                    ],
                  ),
                ),
                if (locked)
                  Icon(
                    Icons.lock_outline,
                    color: context.scheme.onSurfaceVariant,
                  )
                else
                  Pill(
                    here ? 'Ativa' : 'Escolher',
                    icon: here ? Icons.check_circle : null,
                    color: here
                        ? context.scheme.secondary
                        : context.scheme.primary,
                    onColor: here
                        ? context.scheme.onSecondary
                        : context.scheme.onPrimary,
                  ),
              ],
            ),
          ),
        );
      }(),
  ];
}

// ---------- Loja ----------

class ShopTab extends StatelessWidget {
  const ShopTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;

  Widget _buy(int price, VoidCallback buy, {bool sold = false}) => FilledButton(
    onPressed: !sold && game.gold >= price ? () => act(buy) : null,
    child: Text(
      sold
          ? 'Ativa'
          : game.gold >= price
          ? 'Comprar'
          : 'Faltam ${price - game.gold}',
    ),
  );

  Widget _price(BuildContext context, int price) => Text(
    '$price de ouro',
    style: context.text.titleSmall!.copyWith(color: context.scheme.tertiary),
  );

  Widget _provision(
    BuildContext context,
    String art,
    String name,
    String info,
    int price,
    VoidCallback buy, {
    bool sold = false,
  }) => Panel(
    radius: 16,
    child: Row(
      spacing: 12,
      children: [
        artTile(context, art),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(name, style: context.text.titleMedium),
              Text(info),
              _price(context, price),
            ],
          ),
        ),
        _buy(price, buy, sold: sold),
      ],
    ),
  );

  Widget _gear(BuildContext context, Slot s) => Panel(
    radius: 16,
    child: Column(
      spacing: 4,
      children: [
        artTile(context, '${s.name}_1'),
        Text(
          itemNames[s]!.first,
          textAlign: TextAlign.center,
          style: context.text.titleSmall,
        ),
        _price(context, shopItemPrice),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: _buy(shopItemPrice, () => game.buyItem(s)),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => _TabList([
    Text('Provisões', style: context.text.headlineSmall),
    _provision(
      context,
      'pocao',
      'Poção de vida',
      'Recupera ${(potionHeal * 100).round()}% da vida',
      potionPrice,
      game.buyPotion,
    ),
    _provision(
      context,
      'bencao',
      'Bênção',
      'Na próxima morte: metade da perda de XP e nenhum item perdido',
      blessingPrice(game.level),
      game.buyBlessing,
      sold: game.blessed,
    ),
    const SizedBox(height: 4),
    Text('Equipamento básico', style: context.text.headlineSmall),
    _pair(_gear(context, Slot.arma), _gear(context, Slot.armadura)),
    _pair(_gear(context, Slot.capacete), _gear(context, Slot.escudo)),
  ]);
}
