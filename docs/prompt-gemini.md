# Como a arte foi gerada no Gemini

Estilo: pixel art dark fantasy. O herói começa com roupa gasta de viajante e chega ao
nível 3 com armadura ornamentada, armas com energia e asas.

## Como funciona

O app empilha camadas transparentes do mesmo tamanho. Para tudo encaixar, o Gemini
**não desenha peças soltas**: cada imagem é uma edição do mesmo molde, com o corpo
idêntico, e a peça é separada depois pela cor ou pela diferença em relação ao molde.

1. Use uma conversa normal, com o modelo e o nível de raciocínio no máximo.
2. Gere o molde e só avance quando gostar dele.
3. Peça cada edição com o molde anexado.
4. Baixe o PNG de 2048x2048. Cada pixel do desenho ocupa 8x8, então a imagem se reduz
   a 256x256 sem perda. O app mostra o herói e os monstros em 128x128 pontos.

Todo pedido termina com: *"Fundo transparente de verdade. Responda só com a imagem
gerada, sem pesquisar nem explicar."*

## Cores de separação

| No desenho | Vira | Recebe a cor de |
|---|---|---|
| Cinza neutro: cabeça, pescoço e mãos | `corpo`, `rosto_N`, `mao_N` | pele |
| Verde: tecido | `roupa_0` a `roupa_3` | roupa |
| Azul puro: cabelo | `cabelo_N` | cabelo |
| Vermelho puro: barba | `barba_N` | cabelo |
| Olhos | `olhos_N` | nenhuma |
| Couro, metal e o resto | `armadura_N`, `arma_N`, `escudo_N`, `capacete_N` | nenhuma |
| Fora da silhueta do molde | `capa_*`, `asas` | nenhuma |

`roupa_0` e `armadura_0` são a roupa inicial, sem armadura equipada.

## Pedidos

**Molde.** Aventureiro de corpo inteiro, 3/4 para a direita, proporção realista. Careca e
sem rosto, pele em cinza neutro. Roupa de viajante detalhada: túnica e calça de tecido
verde com remendos, correia, cinto com bolsa, braçadeiras e botas de couro.

**Edições do molde.** "Mesmo molde idêntico, trocando só…":

- Armaduras: 1, gibão de couro acolchoado; 2, placas de aço escurecido; 3, armadura
  negro-azulada com filetes dourados, ombreiras pontudas e brilho mágico.
- Equipamento, os três na mesma imagem: 1, espada curta, escudo de madeira e capuz;
  2, espada, escudo e elmo de aço; 3, espada com raios, escudo ornamentado e elmo com pontas.
- Rostos com cabelo: 1, curto de lado; 2, bagunçado; 3, laterais raspadas; 4, cacheado.
- Cabelos: 5, black power; 6, longo e liso; 7, rabo de cavalo; 8, tranças.
- Barbas: 1, rala; 2, cheia e curta; 3, longa.
- Capas, só atrás do corpo: aventureiro (marrom), cavaleiro (vermelho-escura), sentinela
  (verde-musgo), druida (azul-petróleo com folhas) e feiticeiro (roxa com runas). Asas para
  a armadura de nível 3.

**Monstros.** Uma folha 16:9 por monstro, com três poses separadas, virado para a esquerda:
parado, levando golpe e derrotado. Rato arqueiro, homem-cogumelo, goblin saqueador, olho
gigante alado e guarda esqueleto. Ameaçadores, sem sangue.

**Itens.** Uma folha com os três troncos de armadura vazios e outra com a poção e o amuleto.
Os ícones de arma, escudo e capacete saem das próprias peças vestidas.

**Cenários.** 16:9, sem personagens, chão livre nos 25% inferiores e pouco contraste no
centro: campos ao entardecer, bosque ao luar e ruínas à noite.

**Ícone do app.** Escudo de aço negro-azulado com borda dourada e um sinal de feito em brasa.
O fundo é `#151D24`.
