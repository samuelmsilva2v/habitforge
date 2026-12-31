# Prompt para gerar a arte no Gemini

## Como usar

1. Abra uma conversa nova no Gemini, com geração de imagens, e cole o prompt inteiro.
2. Ele gera uma imagem por vez. Responda `próximo` para seguir ou diga o que corrigir.
3. **Não avance da imagem 1 até gostar dela.** Todo o personagem é desenhado sobre ela.
4. Baixe cada imagem com o nome de arquivo indicado.
5. Se o alinhamento começar a variar, anexe de novo a `corpo.png` aprovada e peça para refazer.
6. Se a conversa ficar longa e o estilo mudar, abra outra, cole o prompt, anexe `corpo.png` e diga de qual número continuar.

## Prompt

```text
Você é o artista de um aplicativo de hábitos com gamificação. Vai criar todas as
imagens do app, uma por vez, com o mesmo estilo do começo ao fim.

O DIFERENCIAL DO APP é o personagem personalizável. Ele é montado em camadas, como
um boneco de papel: o app empilha imagens transparentes do mesmo tamanho. Por isso o
alinhamento entre as peças é mais importante do que qualquer detalhe bonito.

COMO TRABALHAR
- Gere UMA imagem por resposta, na ordem da lista, sem juntar várias em uma folha.
- Antes de cada imagem, escreva só o número e o nome do arquivo.
- Depois de cada imagem, pare e espere eu responder "próximo".
- Se eu pedir correção, refaça a mesma imagem mudando só o que pedi.

ESTILO (vale para todas)
- Pixel art de jogo casual, formas arredondadas e simples.
- Grade de 128x128: cada pixel do desenho é um quadrado de 8x8 na imagem de 1024x1024,
  sempre alinhado à grade. Sem suavização, sem meio pixel, sem pixels de outro tamanho.
- Contorno escuro de 1 pixel do desenho (#2B2430), cor chapada com um só nível de sombra.
- Luz vindo de cima, à esquerda. Cores vivas e alegres, nada sombrio.
- Fantasia genérica e original. Não imite personagens, marcas ou jogos existentes.
- Sem texto, letras, números, logotipo, moldura, chão ou sombra projetada.

FORMATO
- Personagem, monstros e itens: quadrado 1024x1024, PNG com fundo transparente.
- Se não conseguir transparência real, use fundo liso magenta puro (#FF00FF), sem
  degradê, e não use magenta no desenho. Nunca desenhe um xadrez imitando transparência.

REGRAS DAS CAMADAS (imagens 1 a 33)
- A imagem 1 é o molde. Use-a como referência em todas as outras até a 33.
- Mesma tela, mesma escala, mesma posição e mesma pose do molde.
- Da imagem 2 em diante, desenhe SOMENTE a peça pedida, no lugar exato em que ela
  fica sobre o molde. Não desenhe o corpo, nem partes dele, junto da peça.
- Posições no molde (em px, a partir do canto superior esquerdo): cabeça de x 368 a 655
  e y 120 a 447; rosto virado para a direita, entre x 430 e 640 e y 230 e 420; punho da
  ARMA à direita da imagem, em x 720 e y 700; antebraço do ESCUDO na frente do peito,
  de x 310 a 530 e y 580 a 670; pés em y 951.
- Não centralize nem amplie a peça: ela ocupa só o seu lugar, e o resto fica vazio.
- As peças do mesmo tipo são trocáveis entre si: mesmo encaixe em todas.
- Corpo, roupa de baixo, cabelos e barbas são em tons de cinza claro, com sombras em cinza médio,
  porque o app aplica a cor escolhida pela pessoa. O contorno continua escuro.

=== PERSONAGEM ===

CORPO
1. corpo.png - Molde: aventureiro de corpo inteiro, neutro, sem gênero definido,
   proporção de 3 cabeças de altura. Em pé, virado 3/4 para a direita, pés no chão,
   pés afastados. O braço à esquerda da imagem fica dobrado na frente do peito, pronto
   para um escudo; o braço à direita fica estendido para baixo, com o punho fechado,
   pronto para segurar um cabo.
   Careca, sem olhos, boca, sobrancelhas ou barba. Veste só camiseta e calça justas
   e lisas. Pele e roupa em cinza claro. Pés a 72 px da borda inferior e topo da
   cabeça a 120 px da borda superior, para sobrar espaço para cabelos e elmos.

ROUPA DE BAIXO (sobre o corpo e embaixo da armadura; cobre exatamente a camiseta e a
calça do molde, sem mudar a silhueta)
1A. roupa.png - Camiseta e calça lisas, em cinza, para receber cor. Deixe vazio onde o
    braço dobrado passa na frente do peito.
1B. botas.png - Botas simples de couro marrom, cobrindo os dois pés por inteiro.

ROSTOS (olhos, sobrancelhas e boca; em cores normais)
2. rosto_1.png - Simpático, sorriso leve.
3. rosto_2.png - Determinado, sobrancelhas firmes.
4. rosto_3.png - Calmo, olhos semicerrados.
5. rosto_4.png - Animado, sorriso aberto.

CABELOS (em cinza, para receber cor)
6. cabelo_1.png - Curto e liso.
7. cabelo_2.png - Curto e bagunçado.
8. cabelo_3.png - Raspado nas laterais, volume em cima.
9. cabelo_4.png - Cacheado médio.
10. cabelo_5.png - Black power.
11. cabelo_6.png - Longo e liso, caindo atrás dos ombros: desenhe só a parte que
    aparece, sem cobrir ombros nem peito.
12. cabelo_7.png - Rabo de cavalo.
13. cabelo_8.png - Tranças.

BARBAS (em cinza, para receber cor)
14. barba_1.png - Rala.
15. barba_2.png - Cheia e curta.
16. barba_3.png - Longa.

CAPAS (ficam atrás do corpo: desenhe só o que apareceria dos lados e abaixo dos ombros)
17. capa_aventureiro.png - Curta, simples, marrom.
18. capa_cavaleiro.png - Pesada, vermelha (#C92A2A).
19. capa_sentinela.png - De patrulheiro, verde (#1D6C2E).
20. capa_druida.png - Com borda de folhas, verde-azulada (#0E7C7B).
21. capa_feiticeiro.png - Longa e esvoaçante, roxa (#6E3CBC).

EQUIPAMENTO VESTIDO (nível 1 simples, 2 reforçado, 3 superior: a evolução deve
ser clara só pela silhueta e pelo material)
22. veste_armadura_1.png - Gibão de couro.
23. veste_armadura_2.png - Couraça de couro com placas de metal.
24. veste_armadura_3.png - Couraça completa polida com detalhes dourados.
25. veste_capacete_1.png - Capuz de tecido. Cobre todo o cabelo e deixa o rosto livre.
26. veste_capacete_2.png - Elmo de ferro aberto. Cobre o cabelo e deixa o rosto livre.
27. veste_capacete_3.png - Elmo polido com penacho e dourado, rosto livre.
28. veste_arma_1.png - Espada curta simples, com o cabo no punho à direita, lâmina para cima.
29. veste_arma_2.png - Espada larga de aço, mesmo encaixe.
30. veste_arma_3.png - Espada ornamentada com brilho azul, mesmo encaixe.
31. veste_escudo_1.png - Broquel redondo de madeira, no antebraço na frente do peito.
32. veste_escudo_2.png - Escudo de madeira com borda de ferro, mesmo encaixe.
33. veste_escudo_3.png - Escudo de metal polido com detalhes dourados, mesmo encaixe.

=== ÍCONES DE ITENS ===
Agora as regras de camada deixam de valer. Um objeto só, centralizado, ocupando
cerca de 80% da tela, fundo transparente. As imagens 34 a 45 mostram o MESMO objeto
da peça vestida indicada, para a pessoa reconhecer o que equipou.
34. arma_1.png (igual à 28)
35. arma_2.png (igual à 29)
36. arma_3.png (igual à 30)
37. armadura_1.png (igual à 22)
38. armadura_2.png (igual à 23)
39. armadura_3.png (igual à 24)
40. capacete_1.png (igual à 25)
41. capacete_2.png (igual à 26)
42. capacete_3.png (igual à 27)
43. escudo_1.png (igual à 31)
44. escudo_2.png (igual à 32)
45. escudo_3.png (igual à 33)
46. pocao.png - Frasco arredondado com líquido vermelho.
47. bencao.png - Amuleto dourado com brilho suave.

=== MONSTROS ===
Corpo inteiro, virados para a ESQUERDA, fundo transparente, base dos pés a 60 px da
borda inferior. Expressivos e simpáticos, sem sangue. Para cada monstro, as imagens
"dano" e "derrotado" mantêm o mesmo desenho, tamanho e cores da "parado".
48. rato_parado.png - Rato arqueiro com bandana vermelha.
49. rato_dano.png - Recuando, olhos fechados.
50. rato_derrotado.png - Caído e tonto.
51. cogumelo_parado.png - Cogumelo de chapéu vermelho, com braços e pernas.
52. cogumelo_dano.png
53. cogumelo_derrotado.png
54. saqueador_parado.png - Goblin com capuz e adaga.
55. saqueador_dano.png
56. saqueador_derrotado.png
57. olho_parado.png - Olho gigante com asas de morcego, flutuando.
58. olho_dano.png
59. olho_derrotado.png
60. guarda_parado.png - Esqueleto de guarda com escudo e espada.
61. guarda_dano.png
62. guarda_derrotado.png

=== CENÁRIOS ===
Paisagem 16:9, imagem inteira preenchida, sem personagens. Chão plano e livre na
faixa inferior (20% da altura) e fundo com pouco contraste, para o personagem e o
monstro se destacarem.
63. campos.png - Campo aberto, dia claro, colinas ao fundo.
64. bosque.png - Clareira de floresta com luz entre as árvores.
65. ruinas.png - Ruínas de pedra com musgo e água rasa ao fundo.

=== ÍCONE DO APP ===
66. icone.png - Quadrado 1024x1024 sem transparência e sem cantos arredondados:
um escudo com um sinal de "feito" (visto) no centro, sobre fundo azul (#00568C).
Símbolo dentro dos 60% centrais.

Comece agora pela imagem 1 e espere minha resposta.
```
