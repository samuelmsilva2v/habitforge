import 'package:flame/game.dart' show GameWidget;
import 'package:material_ui/material_ui.dart';

import 'balance.dart';
import 'game.dart';
import 'scene.dart';
import 'ui.dart';

// ---------- Virada do dia ----------

class YesterdayDialog extends StatefulWidget {
  const YesterdayDialog(this.tasks, {super.key});
  final List<Task> tasks;
  @override
  State<YesterdayDialog> createState() => _YesterdayDialogState();
}

class _YesterdayDialogState extends State<YesterdayDialog> {
  final done = <Task>{};

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                const Disc(Icons.wb_sunny, size: 40),
                Expanded(
                  child: Text(
                    'Você fez isto ontem?',
                    style: context.text.headlineSmall,
                  ),
                ),
              ],
            ),
            Text(
              'Marque o que você conseguiu concluir antes da virada do dia.',
              style: context.text.bodyMedium!.copyWith(
                color: context.scheme.onSurfaceVariant,
              ),
            ),
            for (final t in widget.tasks)
              Panel(
                color: context.colors.raised,
                padding: EdgeInsets.zero,
                child: CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(t.title, style: context.text.bodyLarge),
                  subtitle: Text(
                    difficultyNames[t.difficulty.index],
                    style: context.text.labelSmall!.copyWith(
                      color: context.scheme.onSurfaceVariant,
                    ),
                  ),
                  value: done.contains(t),
                  onChanged: (v) =>
                      setState(() => v! ? done.add(t) : done.remove(t)),
                ),
              ),
            Notice(
              Icons.info_outline,
              'O que ficar desmarcado vai causar dano.',
              context.scheme.errorContainer,
              context.scheme.onErrorContainer,
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, done),
              child: const Text('Começar o dia'),
            ),
          ],
        ),
      ),
    ),
  );
}

// ---------- Morte ----------

/// Diálogo de tela cheia, sem Scaffold, para o "Desfazer" não cobrir o botão.
class DeathDialog extends StatelessWidget {
  const DeathDialog(this.game, {super.key});
  final Game game;

  @override
  Widget build(BuildContext context) {
    final loss = game.lastDeath!, corpse = game.corpse;
    Widget lost(String label, String value) => Expanded(
      child: Panel(
        color: context.scheme.errorContainer,
        border: Colors.transparent,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: context.text.labelSmall),
            Text(value, style: context.text.headlineSmall),
          ],
        ),
      ),
    );
    Widget dropped(Widget art, String name) => Panel(
      color: context.colors.muted,
      padding: const EdgeInsets.all(8),
      child: Row(
        spacing: 12,
        children: [
          art,
          Expanded(child: Text(name, style: context.text.bodyLarge)),
        ],
      ),
    );
    return Dialog.fullscreen(
      backgroundColor: context.scheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      spacing: 16,
                      children: [
                        Disc(
                          Icons.heart_broken,
                          size: 64,
                          color: context.colors.hpSoft,
                          onColor: context.colors.hp,
                        ),
                        Text('Você morreu', style: context.text.headlineLarge),
                        Text(
                          'O peso das falhas derrubou seu herói, '
                          'mas a jornada continua.',
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium!.copyWith(
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ),
                        Panel(
                          radius: 16,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 8,
                            children: [
                              Row(
                                spacing: 8,
                                children: [
                                  lost('XP perdido', '-${loss.xp} XP'),
                                  loss.from == loss.to
                                      ? lost('Nível', 'Mantido: ${loss.to}')
                                      : lost(
                                          'Nível perdido',
                                          '${loss.from} → ${loss.to}',
                                        ),
                                ],
                              ),
                              if (corpse != null) ...[
                                Text(
                                  'Pertences caídos',
                                  style: context.text.titleMedium,
                                ),
                                for (final i in corpse.items)
                                  dropped(
                                    itemTile(context, i, size: 40),
                                    i.name,
                                  ),
                                if (corpse.potions > 0)
                                  dropped(
                                    artTile(context, 'pocao', size: 40),
                                    plural(corpse.potions, 'poção', 'poções'),
                                  ),
                              ],
                            ],
                          ),
                        ),
                        Notice(
                          corpse == null ? Icons.home : Icons.backpack,
                          corpse == null
                              ? 'Você acorda no vilarejo, mais fraco, '
                                    'mas de pé.'
                              : 'Cumpra todas as diárias do próximo dia ativo '
                                    'para recuperar seus pertences.',
                          context.scheme.secondaryContainer,
                          context.scheme.onSecondaryContainer,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Levantar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Missão ----------

class HuntPage extends StatefulWidget {
  const HuntPage({
    super.key,
    required this.game,
    required this.act,
    this.blow = 0,
  });
  final Game game;
  final Act act;

  /// Dano das tarefas desde a última visita, mostrado como um golpe só.
  final int blow;
  @override
  State<HuntPage> createState() => _HuntPageState();
}

class _HuntPageState extends State<HuntPage> {
  BattleScene? scene;
  int picked = 0;

  @override
  void initState() {
    super.initState();
    if (widget.game.hunting) _open(widget.blow);
  }

  void _open(int blow) {
    final g = widget.game;
    final s = scene = BattleScene(
      Game.fromJson(g.toJson())..monsterHpLeft += blow,
    );
    s.loaded.then((_) {
      if (mounted) s.sync(g);
    });
  }

  void _start() {
    widget.act(() => widget.game.startHunt(picked));
    if (widget.game.hunting) setState(() => _open(0));
  }

  Future<void> _end() async {
    final g = widget.game;
    if (g.fighting &&
        !await confirm(
          context,
          'Abandonar missão?',
          'O dano já causado será perdido.',
          'Abandonar',
        )) {
      return;
    }
    if (!mounted) return;
    Navigator.pop(context);
    widget.act(g.endHunt);
  }

  @override
  Widget build(BuildContext context) => widget.game.hunting && scene != null
      ? _battle(widget.game, scene!)
      : _choose(widget.game);

  Widget _choose(Game g) => ActionPage(
    title: 'Missão',
    action: 'Aceitar missão',
    onAction: _start,
    children: [
      Text(
        'Durante a missão, suas diárias e hábitos bons ferem o monstro. '
        'Derrote-o para ganhar mais XP, ouro e talvez um item.',
        style: context.text.bodyLarge,
      ),
      Text(regionNames[g.region], style: context.text.titleMedium),
      for (final (m, name) in regionMonsters[g.region].indexed)
        Semantics(
          selected: picked == m,
          child: Panel(
            radius: 16,
            color: picked == m ? context.scheme.secondaryContainer : null,
            border: picked == m ? context.scheme.secondary : null,
            borderWidth: picked == m ? 2 : 1,
            onTap: () => setState(() => picked = m),
            child: Row(
              spacing: 12,
              children: [
                EnemyArt(g.region, m, size: 72),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.titleMedium),
                      Text('${g.monsterMaxHp} de vida'),
                    ],
                  ),
                ),
                if (picked == m)
                  Icon(Icons.check_circle, color: context.scheme.secondary),
              ],
            ),
          ),
        ),
      const Text('Para mudar de cenário, abra Personagem > Cenários.'),
    ],
  );

  Widget _battle(Game g, BattleScene s) => ActionPage(
    title: 'Missão',
    action: g.fighting ? 'Abandonar missão' : 'Concluir missão',
    onAction: _end,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(height: 220, child: GameWidget(game: s)),
      ),
      StatBar(
        Icons.pest_control,
        g.monsterName,
        g.monsterHpLeft,
        g.monsterMaxHp,
        context.colors.monster,
        context.colors.monsterSoft,
        big: true,
      ),
      if (g.fighting)
        Text(
          widget.blow > 0
              ? 'Suas tarefas causaram ${widget.blow} de dano desde a última '
                    'visita.'
              : 'Cumpra diárias e hábitos bons para ferir o monstro.',
        )
      else
        Notice(
          Icons.emoji_events,
          'Vitória! A recompensa já está com você.',
          context.scheme.secondaryContainer,
          context.scheme.onSecondaryContainer,
        ),
    ],
  );
}

// ---------- Aparência ----------

const _lookNames = {
  Look.pele: 'Pele',
  Look.rosto: 'Rosto',
  Look.cabelo: 'Cabelo',
  Look.corCabelo: 'Cor do cabelo e da barba',
  Look.barba: 'Barba',
  Look.roupa: 'Roupa',
};

class LookPage extends StatefulWidget {
  const LookPage({super.key, required this.game, required this.act});
  final Game game;
  final Act act;
  @override
  State<LookPage> createState() => _LookPageState();
}

class _LookPageState extends State<LookPage> {
  Game get g => widget.game;

  void _change(VoidCallback change) {
    widget.act(change);
    setState(() {});
  }

  Widget _option(Look part, int i) {
    final on = g.look[part] == i;
    final color = lookColors[part]?[i];
    final optional = part == Look.cabelo || part == Look.barba;
    return Semantics(
      button: true,
      selected: on,
      label: optional && i == 0
          ? 'Sem ${_lookNames[part]!.toLowerCase()}'
          : '${_lookNames[part]} ${optional ? i : i + 1}',
      excludeSemantics: true,
      onTap: () => _change(() => g.look[part] = i),
      child: Panel(
        color: on ? context.scheme.primaryContainer : null,
        border: on ? context.scheme.primary : null,
        borderWidth: on ? 2 : 1,
        padding: const EdgeInsets.all(4),
        onTap: () => _change(() => g.look[part] = i),
        child: SizedBox.square(
          dimension: color == null ? 64 : 40,
          child: color == null
              ? HeroArt.head(g, {...g.look, part: i}, size: 64)
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Personalizar')),
    body: SafeArea(
      child: Column(
        children: [
          HeroArt(g, size: 208),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (g.equipped[Slot.capacete] != null)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mostrar capacete'),
                      value: g.showHelmet,
                      onChanged: (v) => _change(() => g.showHelmet = v),
                    ),
                  for (final part in Look.values) ...[
                    Text(_lookNames[part]!, style: context.text.titleMedium),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < part.options; i++) _option(part, i),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ---------- Vocação ----------

class VocationPage extends StatefulWidget {
  const VocationPage({super.key, required this.game, required this.act});
  final Game game;
  final Act act;
  @override
  State<VocationPage> createState() => _VocationPageState();
}

class _VocationPageState extends State<VocationPage> {
  Vocation? picked;

  Widget _option(Vocation v) {
    final (name, info, icon, role) = vocationInfo[v]!;
    final on = picked == v, color = context.colors.vocation(v);
    return Semantics(
      selected: on,
      child: Panel(
        radius: 16,
        color: on ? context.colors.picked(v) : null,
        border: on ? color : null,
        borderWidth: on ? 2 : 1,
        onTap: () => setState(() => picked = v),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: context.colors.onVocation),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: Text(name, style: context.text.titleMedium),
                      ),
                      if (on) Icon(Icons.check_circle, size: 16, color: color),
                      Text(
                        on ? 'Selecionada' : role,
                        style: context.text.labelSmall!.copyWith(color: color),
                      ),
                    ],
                  ),
                  Text(info),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ActionPage(
    title: 'Escolha sua vocação',
    action: picked == null
        ? 'Escolha uma vocação'
        : 'Confirmar ${vocationInfo[picked]!.$1}',
    onAction: picked == null
        ? null
        : () {
            // Fecha antes: se o dia virou, [Act] abre um diálogo por cima.
            Navigator.pop(context);
            widget.act(() => widget.game.chooseVocation(picked!));
          },
    children: [
      const Text('Compare os estilos de jogo antes de confirmar.'),
      for (final v in Vocation.values) _option(v),
      Notice(
        Icons.warning_amber,
        'Essa escolha é permanente.',
        context.scheme.tertiaryContainer,
        context.scheme.onTertiaryContainer,
      ),
    ],
  );
}

// ---------- Aprimorar ----------

class UpgradePage extends StatefulWidget {
  const UpgradePage({
    super.key,
    required this.game,
    required this.item,
    required this.act,
  });
  final Game game;
  final Item item;
  final Act act;
  @override
  State<UpgradePage> createState() => _UpgradePageState();
}

class _UpgradePageState extends State<UpgradePage> {
  bool? ok;

  void _try() {
    bool? result;
    widget.act(() => result = widget.game.upgrade(widget.item));
    // null: o dia virou e nada foi tentado; a tela continua na oferta.
    setState(() => ok = result);
  }

  @override
  Widget build(BuildContext context) => ok == null ? _offer() : _result(ok!);

  Widget _offer() {
    final g = widget.game, i = widget.item;
    final cost = g.upgradeCost(i), odds = g.upgradeOdds(i);
    final missing = cost - g.gold;
    Widget fact(String label, String value, Color color) => Expanded(
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(label, style: context.text.labelSmall),
            Text(
              value,
              style: context.text.headlineSmall!.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
    return ActionPage(
      title: 'Aprimorar item',
      trailing: GoldPill(g.gold),
      action: missing > 0
          ? 'Faltam $missing de ouro'
          : 'Aprimorar por $cost de ouro',
      onAction: missing > 0 ? null : _try,
      children: [
        Panel(
          radius: 16,
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 12,
            children: [
              itemTile(context, i, size: 80),
              Text(
                itemNames[i.slot]![i.tier - 1],
                textAlign: TextAlign.center,
                style: context.text.headlineSmall,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  Pill('+${i.plus}', style: context.text.titleSmall),
                  Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: context.scheme.tertiary,
                  ),
                  Pill(
                    '+${i.plus + 1}',
                    color: context.colors.goldSoft,
                    onColor: context.colors.onGoldSoft,
                    border: context.colors.gold,
                    style: context.text.titleSmall,
                  ),
                ],
              ),
              Text('Poder: ${i.power} → ${i.power + 2}'),
            ],
          ),
        ),
        Row(
          spacing: 8,
          children: [
            fact('Custo', '$cost de ouro', context.scheme.tertiary),
            fact(
              'Chance de sucesso',
              '${(odds * 100).round()}%',
              context.scheme.secondary,
            ),
          ],
        ),
        if (odds < 1)
          Notice(
            Icons.warning_amber,
            'Se falhar, o item perde um nível.',
            context.scheme.errorContainer,
            context.scheme.onErrorContainer,
          ),
      ],
    );
  }

  Widget _result(bool ok) {
    final i = widget.item;
    return ActionPage(
      center: true,
      action: 'Voltar para o personagem',
      onAction: () => Navigator.pop(context),
      children: [
        Center(
          child: Pill(
            ok ? 'Aprimoramento bem-sucedido' : 'O aprimoramento falhou',
            icon: ok ? Icons.check_circle_outline : Icons.error_outline,
            color: ok
                ? context.scheme.secondaryContainer
                : context.scheme.errorContainer,
            onColor: ok
                ? context.scheme.onSecondaryContainer
                : context.scheme.onErrorContainer,
            style: context.text.labelLarge,
          ),
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: itemTile(context, i, size: 96),
          ),
        ),
        Text(
          i.name,
          textAlign: TextAlign.center,
          style: context.text.headlineLarge,
        ),
        Text(
          ok
              ? 'O poder do item subiu para ${i.power}.'
              : 'O item recuou um nível (+${i.plus + 1} → +${i.plus}) e seu '
                    'poder passou para ${i.power}.',
          textAlign: TextAlign.center,
          style: context.text.bodyLarge!.copyWith(
            color: ok
                ? context.scheme.secondary
                : context.scheme.onSurfaceVariant,
          ),
        ),
        Panel(
          color: context.colors.muted,
          child: _Line('Ouro restante', '${widget.game.gold} de ouro'),
        ),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      Text(value, style: context.text.titleMedium),
    ],
  );
}

// ---------- Modo viagem ----------

String _date(int day) {
  final d = dateOf(day);
  return '${'${d.day}'.padLeft(2, '0')}/${'${d.month}'.padLeft(2, '0')}'
      '/${d.year}';
}

class TravelPage extends StatefulWidget {
  const TravelPage({super.key, required this.game, required this.act});
  final Game game;
  final Act act;
  @override
  State<TravelPage> createState() => _TravelPageState();
}

class _TravelPageState extends State<TravelPage> {
  late int from = widget.game.day, to = from + 6;

  Future<void> _pick(bool start) async {
    DateTime local(int day) {
      final d = dateOf(day);
      return DateTime(d.year, d.month, d.day);
    }

    final first = start ? widget.game.day : from;
    final d = await showDatePicker(
      context: context,
      initialDate: local(start ? from : to),
      firstDate: local(first),
      lastDate: local(first + 365),
    );
    if (d == null || !mounted) return;
    final day = dayOf(DateTime(d.year, d.month, d.day, 12));
    setState(() {
      if (start) {
        from = day;
        if (to < from) to = from;
      } else {
        to = day;
      }
    });
  }

  Future<void> _end() async {
    if (!await confirm(
          context,
          'Encerrar viagem?',
          'As diárias do período voltam a contar, inclusive as de hoje.',
          'Encerrar',
        ) ||
        !mounted) {
      return;
    }
    Navigator.pop(context);
    widget.act(widget.game.cancelTravel);
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.game;
    return g.travelTo != null && g.travelTo! >= g.day ? _active(g) : _plan(g);
  }

  Widget _plan(Game g) {
    Widget field(String label, int day, bool start) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        Text(label, style: context.text.labelLarge),
        Panel(
          border: context.scheme.outline,
          padding: const EdgeInsets.all(14),
          onTap: () => _pick(start),
          child: Row(
            children: [
              Expanded(child: Text(_date(day), style: context.text.bodyLarge)),
              const Icon(Icons.calendar_today, size: 20),
            ],
          ),
        ),
      ],
    );
    return ActionPage(
      title: 'Modo viagem',
      action: 'Ativar modo viagem',
      onAction: () {
        Navigator.pop(context);
        widget.act(() => g.setTravel(from, to));
      },
      children: [
        Notice(
          Icons.luggage,
          'Enquanto o modo viagem estiver ativo, suas diárias ficam pausadas: '
          'você não perde vida nem sequência. Hábitos e afazeres continuam '
          'disponíveis.',
          context.scheme.primaryContainer,
          context.scheme.onPrimaryContainer,
        ),
        field('Primeiro dia', from, true),
        field('Último dia', to, false),
        Panel(
          color: context.colors.muted,
          child: _Line('Duração', plural(to - from + 1, 'dia', 'dias')),
        ),
      ],
    );
  }

  Widget _active(Game g) {
    final on = g.travelling(g.day);
    return ActionPage(
      title: 'Modo viagem',
      trailing: Pill(
        on ? 'Ativo' : 'Marcado',
        color: context.scheme.secondaryContainer,
        onColor: context.scheme.onSecondaryContainer,
      ),
      action: 'Encerrar viagem',
      onAction: _end,
      children: [
        const Center(child: Disc(Icons.luggage, size: 64)),
        Text(
          on ? 'Diárias pausadas' : 'Viagem marcada',
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
        Text(
          g.streak > 0
              ? 'Sua sequência de ${plural(g.streak, 'dia', 'dias')} fica '
                    'protegida durante a viagem.'
              : 'Você não perde vida por diárias durante a viagem.',
          textAlign: TextAlign.center,
        ),
        Panel(
          radius: 16,
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 8,
            children: [
              _Line('Primeiro dia', _date(g.travelFrom!)),
              _Line('Último dia', _date(g.travelTo!)),
              if (on)
                _Line(
                  'Restante',
                  plural(g.travelTo! - g.day + 1, 'dia', 'dias'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

bool canChooseVocation(Game g) =>
    g.vocation == null && g.level >= vocationLevel;
