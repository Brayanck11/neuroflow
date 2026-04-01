// lib/models/models.dart
import 'package:hive/hive.dart';

part 'models.g.dart';

// ─── Categorías cognitivas ───────────────────────────────────────────────────
enum CognitiveCategory {
  memoria,
  velocidad,
  calculo,
  lenguaje,
  atencion,
  logica,
  flexibilidad,
}

extension CognitiveCategoryExt on CognitiveCategory {
  String get label {
    switch (this) {
      case CognitiveCategory.memoria: return 'Memoria';
      case CognitiveCategory.velocidad: return 'Velocidad';
      case CognitiveCategory.calculo: return 'Cálculo';
      case CognitiveCategory.lenguaje: return 'Lenguaje';
      case CognitiveCategory.atencion: return 'Atención';
      case CognitiveCategory.logica: return 'Lógica';
      case CognitiveCategory.flexibilidad: return 'Flexibilidad';
    }
  }

  String get emoji {
    switch (this) {
      case CognitiveCategory.memoria: return '🧠';
      case CognitiveCategory.velocidad: return '⚡';
      case CognitiveCategory.calculo: return '🔢';
      case CognitiveCategory.lenguaje: return '📝';
      case CognitiveCategory.atencion: return '👁️';
      case CognitiveCategory.logica: return '🧩';
      case CognitiveCategory.flexibilidad: return '🔀';
    }
  }
}

// ─── Definición de juego ─────────────────────────────────────────────────────
class GameDefinition {
  final String id;
  final String title;
  final String description;
  final CognitiveCategory category;
  final String emoji;

  const GameDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.emoji,
  });
}

const List<GameDefinition> allGames = [
  // Memoria
  GameDefinition(id: 'seq_numbers', title: 'Secuencia Numérica', description: 'Memoriza y repite la secuencia de números.', category: CognitiveCategory.memoria, emoji: '🔢'),
  GameDefinition(id: 'visual_memory', title: 'Memoria Visual', description: 'Memoriza el patrón de celdas iluminadas.', category: CognitiveCategory.memoria, emoji: '🎯'),
  GameDefinition(id: 'card_pairs', title: 'Pares de Cartas', description: 'Encuentra los pares de cartas iguales.', category: CognitiveCategory.memoria, emoji: '🃏'),
  GameDefinition(id: 'color_memory', title: 'Memoria de Colores', description: 'Repite la secuencia de colores (tipo Simon).', category: CognitiveCategory.memoria, emoji: '🌈'),
  // Velocidad
  GameDefinition(id: 'reaction', title: 'Tiempo de Reacción', description: 'Toca el círculo cuando cambie de color.', category: CognitiveCategory.velocidad, emoji: '⚡'),
  GameDefinition(id: 'tap_target', title: 'Toca el Objetivo', description: 'Toca los círculos que aparecen y desaparecen.', category: CognitiveCategory.velocidad, emoji: '🎯'),
  // Cálculo
  GameDefinition(id: 'mental_math', title: 'Cálculo Mental', description: 'Resuelve operaciones matemáticas rápido.', category: CognitiveCategory.calculo, emoji: '➕'),
  GameDefinition(id: 'true_false', title: 'Verdadero o Falso', description: '¿Es correcta esta operación? Decide rápido.', category: CognitiveCategory.calculo, emoji: '✅'),
  // Lenguaje
  GameDefinition(id: 'word_scramble', title: 'Palabras Revueltas', description: 'Descifra la palabra desordenada.', category: CognitiveCategory.lenguaje, emoji: '🔤'),
  GameDefinition(id: 'categories', title: 'Categorías', description: '¿Esta palabra pertenece a la categoría?', category: CognitiveCategory.lenguaje, emoji: '📂'),
  // Atención
  GameDefinition(id: 'stroop', title: 'Stroop', description: 'Indica el color de la tinta, no el texto.', category: CognitiveCategory.atencion, emoji: '🎨'),
  GameDefinition(id: 'odd_one_out', title: 'Encuentra el Intruso', description: 'Halla el símbolo diferente en la fila.', category: CognitiveCategory.atencion, emoji: '🔍'),
  // Lógica
  GameDefinition(id: 'next_sequence', title: 'Siguiente en la Secuencia', description: '¿Qué número sigue en la serie?', category: CognitiveCategory.logica, emoji: '🔗'),
  GameDefinition(id: 'hanoi', title: 'Torres de Hanói', description: 'Mueve los discos siguiendo las reglas.', category: CognitiveCategory.logica, emoji: '🗼'),
  // Flexibilidad
  GameDefinition(id: 'dual_sort', title: 'Clasificación Dual', description: 'Las reglas cambian cada ronda. ¡Adáptate!', category: CognitiveCategory.flexibilidad, emoji: '🔀'),
];

// ─── Sesión de juego (guardada en Hive) ──────────────────────────────────────
@HiveType(typeId: 0)
class GameSession extends HiveObject {
  @HiveField(0) final String gameId;
  @HiveField(1) final int score;
  @HiveField(2) final int level;
  @HiveField(3) final DateTime playedAt;
  @HiveField(4) final int durationSeconds;

  GameSession({
    required this.gameId,
    required this.score,
    required this.level,
    required this.playedAt,
    required this.durationSeconds,
  });
}

// ─── Perfil del usuario ───────────────────────────────────────────────────────
@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0) int totalScore;
  @HiveField(1) int gamesPlayed;
  @HiveField(2) int streak;
  @HiveField(3) DateTime? lastPlayedDate;
  @HiveField(4) Map<String, int> skillLevels;       // gameId → nivel ELO
  @HiveField(5) Map<String, double> skillScores;    // category → 0-100
  @HiveField(6) Map<String, int> bestScores;        // gameId → best score
  @HiveField(7) List<String> unlockedBadges;
  @HiveField(8) int notificationHour;
  @HiveField(9) int notificationMinute;
  @HiveField(10) bool notificationsEnabled;

  UserProfile({
    this.totalScore = 0,
    this.gamesPlayed = 0,
    this.streak = 0,
    this.lastPlayedDate,
    Map<String, int>? skillLevels,
    Map<String, double>? skillScores,
    Map<String, int>? bestScores,
    List<String>? unlockedBadges,
    this.notificationHour = 8,
    this.notificationMinute = 0,
    this.notificationsEnabled = true,
  })  : skillLevels = skillLevels ?? {},
        skillScores = skillScores ?? {},
        bestScores = bestScores ?? {},
        unlockedBadges = unlockedBadges ?? [];
}

// ─── Reto diario ─────────────────────────────────────────────────────────────
class DailyChallenge {
  final String gameId;
  final String title;
  final String description;
  final int targetValue;
  final String rewardBadge;
  final int bonusPoints;
  bool completed;

  DailyChallenge({
    required this.gameId,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.rewardBadge,
    required this.bonusPoints,
    this.completed = false,
  });
}

// ─── Insignias ────────────────────────────────────────────────────────────────
class Badge {
  final String id;
  final String emoji;
  final String title;
  final String description;

  const Badge({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
  });
}

const List<Badge> allBadges = [
  Badge(id: 'first_game', emoji: '🌟', title: 'Primer Paso', description: 'Jugaste tu primera partida'),
  Badge(id: 'streak_3', emoji: '🔥', title: 'En Racha', description: '3 días seguidos jugando'),
  Badge(id: 'streak_7', emoji: '🔥🔥', title: 'Semana Perfecta', description: '7 días seguidos jugando'),
  Badge(id: 'streak_30', emoji: '💎', title: 'Mes Élite', description: '30 días seguidos jugando'),
  Badge(id: 'score_1000', emoji: '🏅', title: 'Millar', description: 'Acumulaste 1,000 puntos'),
  Badge(id: 'score_10000', emoji: '🏆', title: 'Diez Mil', description: 'Acumulaste 10,000 puntos'),
  Badge(id: 'level_20', emoji: '⭐', title: 'Veterano', description: 'Alcanzaste el nivel 20'),
  Badge(id: 'reaction_300', emoji: '⚡', title: 'Rayo', description: 'Reaccionaste en menos de 300ms'),
  Badge(id: 'all_games', emoji: '🎮', title: 'Explorador', description: 'Jugaste todos los juegos'),
  Badge(id: 'perfect_memory', emoji: '🧠', title: 'Memoria Perfecta', description: 'Secuencia de 10 sin errores'),
];
