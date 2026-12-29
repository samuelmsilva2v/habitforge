import 'package:flame/game.dart' show GameWidget;
import 'package:material_ui/material_ui.dart';

import 'balance.dart';
import 'game.dart';
import 'scene.dart';

typedef Act = void Function(VoidCallback change);

const difficultyNames = ['Fácil', 'Média', 'Difícil'];
const typeNames = ['Diária', 'Hábito', 'Afazer'];
const weekdayNames = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
const slotNames = ['Arma', 'Armadura', 'Capacete', 'Escudo'];
const slotIcons = [
  Icons.colorize,
  Icons.checkroom,
  Icons.sports_mma,
  Icons.shield,
];
const attrInfo = {
  Attr.forca: ('Força', 'Mais dano nos monstros'),
  Attr.vigor: ('Vigor', 'Mais vida e menos dano ao falhar'),
  Attr.disciplina: ('Disciplina', 'XP extra que cresce com a sequência'),
  Attr.sorte: ('Sorte', 'Mais ouro, itens e chance no aprimoramento'),
};
const vocationInfo = {
  Vocation.cavaleiro: (
    'Cavaleiro',
    'Mais vida, e a primeira falha do dia dói metade. Dano menor.',
  ),
  Vocation.sentinela: (
    'Sentinela',
    'Arqueiro: mais ouro e itens, e afazeres também atacam. Sem proteção.',
  ),
  Vocation.druida: (
    'Druida',
    'Recupera vida a cada diária cumprida. Dano menor.',
  ),
  Vocation.feiticeiro: (
    'Feiticeiro',
    'Dano cresce com a sequência de dias. Pouca vida.',
  ),
};

String shortDate(int day) {
  final d = dateOf(day);
  return '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}';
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

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar(this.label, this.value, this.max, this.color);
  final String label;
  final int value, max;
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(label), Text('$value / $max')],
        ),
        LinearProgressIndicator(
          value: value / max,
          minHeight: 10,
          color: color,
          backgroundColor: color.withValues(alpha: 0.2),
        ),
      ],
    ),
  );
}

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
  late final scene = BattleScene(widget.game);

  @override
  void didUpdateWidget(HeroTab old) {
    super.didUpdateWidget(old);
    scene.sync(widget.game);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    final dailies = g.tasks.where((t) => g.isDue(t, g.day)).toList();
    final habits = g.tasks.where((t) => t.type == TaskType.habit).toList();
    final todos = g.tasks.where((t) => t.type == TaskType.todo).toList();
    final floor = Game.xpForLevel(g.level);

    Widget check(Task t) => CheckboxListTile(
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(t.title),
      subtitle: Text(difficultyNames[t.difficulty.index]),
      value: t.doneDay == g.day,
      onChanged: (_) => widget.act(() => g.toggle(t)),
    );

    return ListView(
      children: [
        SizedBox(height: 190, child: GameWidget(game: scene)),
        _Bar(
          g.monsterName,
          g.monsterHpLeft,
          g.monsterMaxHp,
          const Color(0xFF8E5AA8),
        ),
        _Bar('Vida', g.hp, g.maxHp, const Color(0xFFB5473C)),
        _Bar(
          'XP',
          g.xp - floor,
          Game.xpForLevel(g.level + 1) - floor,
          const Color(0xFF3F7D4E),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(child: Text('Sequência: ${g.streak} dias')),
              TextButton.icon(
                onPressed: g.potions > 0 && g.hp < g.maxHp
                    ? () => widget.act(g.drinkPotion)
                    : null,
                icon: const Icon(Icons.local_drink),
                label: Text('Poção (${g.potions})'),
              ),
            ],
          ),
        ),
        if (g.corpse != null)
          const Card(
            margin: EdgeInsets.all(12),
            child: ListTile(
              leading: Icon(Icons.warning_amber),
              title: Text('Há pertences seus caídos'),
              subtitle: Text(
                'Cumpra todas as diárias do próximo dia ativo '
                'para recuperá-los.',
              ),
            ),
          ),
        if (g.tasks.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Crie sua primeira tarefa na aba Tarefas. '
              'Cumpri-la é o que faz seu herói atacar.',
            ),
          ),
        if (g.travelling(g.day))
          const _Header('Em viagem: diárias pausadas')
        else if (dailies.isNotEmpty) ...[
          const _Header('Diárias de hoje'),
          for (final t in dailies) check(t),
        ],
        if (habits.isNotEmpty) ...[
          const _Header('Hábitos'),
          for (final t in habits)
            ListTile(
              title: Text(t.title),
              subtitle: Text('${t.countOn(g.day)}x hoje'),
              trailing: IconButton.filledTonal(
                tooltip: t.negative ? 'Cedi: ${t.title}' : 'Fiz: ${t.title}',
                onPressed: () => widget.onHabit(t),
                icon: Icon(t.negative ? Icons.remove : Icons.add),
              ),
            ),
        ],
        if (todos.isNotEmpty) ...[
          const _Header('Afazeres'),
          for (final t in todos) check(t),
        ],
        const _Header('Registro'),
        for (final line in g.log.reversed.take(8))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Text(line, style: const TextStyle(fontFamily: 'monospace')),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ---------- Tarefas ----------

class TasksTab extends StatelessWidget {
  const TasksTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;

  Future<void> _edit(BuildContext context, [Task? task]) async {
    final r = await showModalBottomSheet<_TaskDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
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

  String _describe(Task t) => [
    difficultyNames[t.difficulty.index],
    if (t.type == TaskType.habit) t.negative ? 'negativo' : 'positivo',
    if (t.type == TaskType.daily)
      t.weekdays.length == 7
          ? 'todos os dias'
          : [
              for (var d = 1; d <= 7; d++)
                if (t.weekdays.contains(d)) weekdayNames[d - 1],
            ].join(', '),
  ].join(' · ');

  @override
  Widget build(BuildContext context) => Scaffold(
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _edit(context),
      icon: const Icon(Icons.add),
      label: const Text('Nova tarefa'),
    ),
    body: game.tasks.isEmpty
        ? const Center(child: Text('Nenhuma tarefa ainda.'))
        : ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final type in TaskType.values)
                if (game.tasks.any((t) => t.type == type)) ...[
                  _Header(typeNames[type.index]),
                  for (final t in game.tasks.where((t) => t.type == type))
                    ListTile(
                      title: Text(t.title),
                      subtitle: Text(_describe(t)),
                      onTap: () => _edit(context, t),
                      trailing: IconButton(
                        tooltip: 'Excluir ${t.title}',
                        icon: const Icon(Icons.delete_outline),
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
                    ),
                ],
            ],
          ),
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

  @override
  Widget build(BuildContext context) {
    final valid =
        title.text.trim().isNotEmpty &&
        (type != TaskType.daily || weekdays.isNotEmpty);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          TextField(
            controller: title,
            autofocus: widget.task == null,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'O que você vai fazer?',
            ),
            onChanged: (_) => setState(() {}),
          ),
          if (widget.task == null)
            SegmentedButton(
              segments: [
                for (final t in TaskType.values)
                  ButtonSegment(value: t, label: Text(typeNames[t.index])),
              ],
              selected: {type},
              onSelectionChanged: (s) => setState(() => type = s.first),
            ),
          SegmentedButton(
            segments: [
              for (final d in Difficulty.values)
                ButtonSegment(value: d, label: Text(difficultyNames[d.index])),
            ],
            selected: {difficulty},
            onSelectionChanged: (s) => setState(() => difficulty = s.first),
          ),
          if (type == TaskType.daily)
            Wrap(
              spacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(weekdayNames[d - 1]),
                    selected: weekdays.contains(d),
                    onSelected: (on) => setState(
                      () => on ? weekdays.add(d) : weekdays.remove(d),
                    ),
                  ),
              ],
            ),
          if (type == TaskType.habit)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('É um hábito ruim'),
              subtitle: const Text('Cada vez que ceder, você perde vida'),
              value: negative,
              onChanged: (v) => setState(() => negative = v),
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

class CharacterTab extends StatelessWidget {
  const CharacterTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;

  Widget _item(Item i, {required bool worn}) => ListTile(
    leading: Icon(slotIcons[i.slot.index]),
    title: Text(i.name),
    subtitle: Text(
      i.plus >= 7
          ? 'Poder ${i.power} · aprimoramento máximo'
          : 'Poder ${i.power} · aprimorar: ${game.upgradeCost(i)} de ouro, '
                '${(game.upgradeOdds(i) * 100).round()}%',
    ),
    trailing: Wrap(
      children: [
        IconButton(
          tooltip: 'Aprimorar ${i.name}',
          onPressed: i.plus < 7 && game.gold >= game.upgradeCost(i)
              ? () => act(() => game.upgrade(i))
              : null,
          icon: const Icon(Icons.auto_awesome),
        ),
        if (!worn) ...[
          IconButton(
            tooltip: 'Equipar ${i.name}',
            onPressed: () => act(() => game.equip(i)),
            icon: const Icon(Icons.back_hand),
          ),
          IconButton(
            tooltip: 'Vender ${i.name} por ${i.sellPrice} de ouro',
            onPressed: () => act(() => game.sell(i)),
            icon: const Icon(Icons.sell),
          ),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final voc = vocationInfo[game.vocation];
    return ListView(
      children: [
        _Header(voc?.$1 ?? 'Sem vocação'),
        if (voc != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(voc.$2),
          )
        else if (game.level < vocationLevel)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Você escolhe sua vocação no nível $vocationLevel. '
              'Até lá, morrer não derruba itens.',
            ),
          )
        else
          for (final e in vocationInfo.entries)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: vocationColor(e.key)),
                title: Text(e.value.$1),
                subtitle: Text(e.value.$2),
                onTap: () async {
                  if (await confirm(
                    context,
                    'Seguir como ${e.value.$1}?',
                    'Essa escolha é permanente.',
                    'Escolher',
                  )) {
                    act(() => game.chooseVocation(e.key));
                  }
                },
              ),
            ),
        _Header('Atributos · ${game.freePoints} pontos livres'),
        for (final e in attrInfo.entries)
          ListTile(
            title: Text('${e.value.$1}: ${game.points(e.key)}'),
            subtitle: Text(e.value.$2),
            trailing: IconButton.filledTonal(
              tooltip: 'Aumentar ${e.value.$1}',
              onPressed: game.freePoints > 0
                  ? () => act(() => game.spend(e.key))
                  : null,
              icon: const Icon(Icons.add),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: game.spent.isNotEmpty && game.gold >= game.respecCost
                ? () => act(game.respec)
                : null,
            child: Text('Redistribuir (${game.respecCost} de ouro)'),
          ),
        ),
        const _Header('Equipado'),
        for (final s in Slot.values)
          if (game.equipped[s] case final i?)
            _item(i, worn: true)
          else
            ListTile(
              leading: Icon(slotIcons[s.index]),
              title: Text('${slotNames[s.index]}: vazio'),
            ),
        _Header('Mochila (${game.bag.length})'),
        if (game.bag.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Derrote monstros ou visite a loja.'),
          ),
        for (final i in game.bag) _item(i, worn: false),
        const _Header('Onde caçar'),
        RadioGroup<int>(
          groupValue: game.region,
          onChanged: (v) => act(() => game.travelToRegion(v!)),
          child: Column(
            children: [
              for (var r = 0; r < regionNames.length; r++)
                RadioListTile(
                  value: r,
                  enabled: game.level >= regionLevels[r],
                  title: Text(regionNames[r]),
                  subtitle: Text(
                    game.level < regionLevels[r]
                        ? 'Liberado no nível ${regionLevels[r]}'
                        : const [
                            'Seguro, recompensa baixa',
                            'Mais recompensa, falhar dói 30% mais',
                            'Melhor recompensa, falhar dói 70% mais',
                          ][r],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ---------- Loja ----------

class ShopTab extends StatelessWidget {
  const ShopTab({super.key, required this.game, required this.act});
  final Game game;
  final Act act;

  Widget _offer(
    IconData icon,
    String name,
    String info,
    int price,
    VoidCallback buy, {
    bool sold = false,
  }) => ListTile(
    leading: Icon(icon),
    title: Text(name),
    subtitle: Text(info),
    trailing: FilledButton.tonal(
      onPressed: !sold && game.gold >= price ? () => act(buy) : null,
      child: Text(sold ? 'Ativa' : '$price'),
    ),
  );

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      const _Header('Provisões'),
      _offer(
        Icons.local_drink,
        'Poção de vida',
        'Recupera ${(potionHeal * 100).round()}% da vida',
        potionPrice,
        game.buyPotion,
      ),
      _offer(
        Icons.brightness_7,
        'Bênção do Viajante',
        'Na próxima morte: metade da perda de XP e nenhum item perdido',
        blessingPrice(game.level),
        game.buyBlessing,
        sold: game.blessed,
      ),
      const _Header('Equipamento básico'),
      for (final s in Slot.values)
        _offer(
          slotIcons[s.index],
          itemNames[s]!.first,
          slotNames[s.index],
          shopItemPrice,
          () => game.buyItem(s),
        ),
    ],
  );
}
