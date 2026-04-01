// lib/models/models.g.dart
// GENERATED CODE - Hive TypeAdapters

part of 'models.dart';

class GameSessionAdapter extends TypeAdapter<GameSession> {
  @override
  final int typeId = 0;

  @override
  GameSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameSession(
      gameId: fields[0] as String,
      score: fields[1] as int,
      level: fields[2] as int,
      playedAt: fields[3] as DateTime,
      durationSeconds: fields[4] as int,
    );
  }

  @override
  void write(BinaryWriter writer, GameSession obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)..write(obj.gameId)
      ..writeByte(1)..write(obj.score)
      ..writeByte(2)..write(obj.level)
      ..writeByte(3)..write(obj.playedAt)
      ..writeByte(4)..write(obj.durationSeconds);
  }
}

class UserProfileAdapter extends TypeAdapter<UserProfile> {
  @override
  final int typeId = 1;

  @override
  UserProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserProfile(
      totalScore: fields[0] as int,
      gamesPlayed: fields[1] as int,
      streak: fields[2] as int,
      lastPlayedDate: fields[3] as DateTime?,
      skillLevels: (fields[4] as Map?)?.cast<String, int>(),
      skillScores: (fields[5] as Map?)?.cast<String, double>(),
      bestScores: (fields[6] as Map?)?.cast<String, int>(),
      unlockedBadges: (fields[7] as List?)?.cast<String>(),
      notificationHour: fields[8] as int,
      notificationMinute: fields[9] as int,
      notificationsEnabled: fields[10] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, UserProfile obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)..write(obj.totalScore)
      ..writeByte(1)..write(obj.gamesPlayed)
      ..writeByte(2)..write(obj.streak)
      ..writeByte(3)..write(obj.lastPlayedDate)
      ..writeByte(4)..write(obj.skillLevels)
      ..writeByte(5)..write(obj.skillScores)
      ..writeByte(6)..write(obj.bestScores)
      ..writeByte(7)..write(obj.unlockedBadges)
      ..writeByte(8)..write(obj.notificationHour)
      ..writeByte(9)..write(obj.notificationMinute)
      ..writeByte(10)..write(obj.notificationsEnabled);
  }
}
