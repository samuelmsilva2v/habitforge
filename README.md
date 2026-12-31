# Habitforge
[🇺🇸 Read in English](#habitforge-1)

App Android de hábitos com progressão de RPG: tarefas reais dão XP, ouro e equipamento, e falhar custa caro.
A mecânica é inspirada no Habitica.

Funciona sem internet, sem login e sem servidor. O progresso fica salvo só no aparelho.

![Quatro telas do app: Herói no tema claro, Missão com a batalha, Personalizar herói e Herói no tema escuro](docs/telas.png)

## Como funciona

- **Tarefas:** diárias (falhar tira vida), hábitos bons ou ruins e afazeres, em três dificuldades. Repetir o mesmo hábito no dia rende cada vez menos.
- **Missão (opcional):** você escolhe um monstro e aceita a missão em uma tela própria. Só então diárias e hábitos bons o ferem; afazeres, só com a Sentinela. Sem missão, as tarefas rendem apenas XP e ouro. São três cenários, liberados nos níveis 1, 5 e 10; durante a missão, falhar dói mais nas duas últimas.
- **Aparência:** pele, rosto, cabelo, barba e cores à sua escolha, sem custo. A capa muda com a vocação, e o herói veste o que você equipar.
- **Personagem:** três pontos por nível em Força, Vigor, Disciplina e Sorte. No nível 5 vem a vocação permanente: Cavaleiro, Sentinela, Druida ou Feiticeiro.
- **Equipamento:** quatro espaços, com aprimoramento até +7. A partir do +4 pode falhar, e o item perde um nível.
- **Morte:** custa XP e, a partir do nível 5, os pertences da mochila e às vezes um item equipado. Eles só voltam se você cumprir todas as diárias do próximo dia ativo.
- **Virada do dia:** às 4h, com a chance de confirmar o que foi feito ontem. O modo viagem pausa as diárias.
- **Tema:** claro ou escuro, conforme o Android.

Ainda não existem lembretes nem backup: desinstalar o app ou limpar os dados dele pode apagar o progresso.

## Rodar

Precisa do Flutter 3.50 ou mais novo e de um emulador ou celular Android com depuração USB.

```
flutter pub get
flutter test
flutter run
```

## Instalar no celular

```
flutter build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

O APK é assinado com a chave de teste da máquina que o gerou. Para atualizar sem perder o progresso, gere sempre na mesma máquina e instale por cima.

## Código

- `lib/balance.dart`: números ajustáveis do jogo
- `lib/game.dart`: regras, sem dependência de Flutter
- `lib/store.dart`: gravação em SQLite
- `lib/main.dart`: início, navegação e virada do dia
- `lib/tabs.dart`: as quatro abas (Herói, Tarefas, Personagem e Loja)
- `lib/pages.dart`: aparência, missão, vocação, aprimoramento, viagem, morte e confirmação de ontem
- `lib/ui.dart`: cores, temas e componentes comuns
- `lib/scene.dart`: desenho do herói em camadas e cena de combate (Flame)

## Créditos

A arte foi gerada com o Gemini e as fontes são OFL. Detalhes em [assets/CREDITOS.md](assets/CREDITOS.md).

---

# Habitforge
[🇧🇷 Leia em Português](#habitforge)

Android habit app with RPG progression: real-life tasks earn XP, gold and gear, and failing is costly.
The mechanics are inspired by Habitica.

Works with no internet, no login and no server. Progress is saved only on the device.

![Four app screens: Hero in the light theme, Mission with the battle, Customize hero and Hero in the dark theme](docs/telas.png)

## How it works

- **Tasks:** dailies (failing costs health), good or bad habits and to-dos, in three difficulties. Repeating the same habit on the same day yields less and less.
- **Mission (optional):** you choose a monster and accept the mission on its own screen. Only then do dailies and good habits hurt it; to-dos do so only with the Sentinel. Without a mission, tasks yield only XP and gold. There are three settings, unlocked at levels 1, 5 and 10; during a mission, failing hurts more in the last two.
- **Appearance:** skin, face, hair, beard and colors of your choice, at no cost. The cape changes with the vocation, and the hero wears whatever you equip.
- **Character:** three points per level in Strength, Vigor, Discipline and Luck. Level 5 brings the permanent vocation: Knight, Sentinel, Druid or Sorcerer.
- **Gear:** four slots, with upgrades up to +7. From +4 on an upgrade can fail, and the item loses a level.
- **Death:** costs XP and, from level 5 on, the belongings in your backpack and sometimes an equipped item. You only get them back if you complete every daily on the next active day.
- **Day rollover:** at 4 a.m., with a chance to confirm what was done yesterday. Travel mode pauses the dailies.
- **Theme:** light or dark, following Android.

There are no reminders or backups yet: uninstalling the app or clearing its data can erase your progress.

## Running

Requires Flutter 3.50 or newer and an emulator or an Android phone with USB debugging.

```
flutter pub get
flutter test
flutter run
```

## Installing on a phone

```
flutter build apk --release --target-platform android-arm64
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

The APK is signed with the debug key of the machine that built it. To update without losing progress, always build on the same machine and install over the existing app.

## Code

- `lib/balance.dart`: the game's tunable numbers
- `lib/game.dart`: rules, with no Flutter dependency
- `lib/store.dart`: SQLite persistence
- `lib/main.dart`: startup, navigation and day rollover
- `lib/tabs.dart`: the four tabs (Hero, Tasks, Character and Shop)
- `lib/pages.dart`: appearance, mission, vocation, upgrades, travel, death and yesterday's confirmation
- `lib/ui.dart`: colors, themes and shared components
- `lib/scene.dart`: layered hero drawing and combat scene (Flame)

## Credits

The art was generated with Gemini and the fonts are OFL. Details in [assets/CREDITOS.md](assets/CREDITOS.md) (in Portuguese).
