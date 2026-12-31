# Habitforge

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
