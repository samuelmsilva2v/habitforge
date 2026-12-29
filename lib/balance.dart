// Todos os números ajustáveis do jogo. Índice = Difficulty (fácil, média, difícil).
const dailyXp = [8, 12, 18];
const habitXp = [4, 6, 9];
const todoXp = [10, 16, 25];
const dailyGold = [2, 3, 5];
const habitGold = [1, 1, 2];
const todoGold = [6, 9, 14];
const dailyDamage = [10, 15, 22];
const habitDamage = [5, 7, 10];

/// Rendimento da 1ª à 4ª repetição de um hábito no dia; da 5ª em diante é zero.
const habitYield = [1.0, 0.75, 0.5, 0.25];

const dayStartHour = 4;
const pointsPerLevel = 3;

/// XP total do nível L = xpCurve * (L - 1)².
const xpCurve = 30;

const baseHp = 50;
const hpPerLevel = 5;

/// Fração da vida base perdida ao falhar todas as diárias de um dia.
const fullMissDamage = 0.40;
const badHabitDamage = 0.06;
const fullDayHeal = 0.15;

const vocationLevel = 5;
const regionLevels = [1, 5, 10];
const regionPower = [1.0, 1.3, 1.7];
const monsterHp = 70;
const monsterXp = 15;
const monsterGold = 10;
const dropChance = 0.25;

const deathXpLoss = 0.10;
const blessedXpLoss = 0.05;
const equippedDropChance = 0.10;

const potionPrice = 25;
const potionHeal = 0.30;
const shopItemPrice = 60;
const upgradePrice = 15;
const respecPrice = 50;
int blessingPrice(int level) => 150 + 10 * level;

/// Chance de sucesso para chegar a +1 … +7.
const upgradeChance = [1.0, 1.0, 1.0, 0.70, 0.55, 0.40, 0.30];

/// Ganho decrescente dos atributos: 0 pontos = 0, 20 pontos = 0,5, limite 1.
double curve(int points) => points / (points + 20);
