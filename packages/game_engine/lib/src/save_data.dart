typedef JsonMap = Map<String, dynamic>;

class SaveData {
  final String gameId;
  final int version;
  final DateTime savedAt;
  final JsonMap data;

  const SaveData({
    required this.gameId,
    required this.version,
    required this.savedAt,
    required this.data,
  });

  SaveData copyWith({
    String? gameId,
    int? version,
    DateTime? savedAt,
    JsonMap? data,
  }) {
    return SaveData(
      gameId: gameId ?? this.gameId,
      version: version ?? this.version,
      savedAt: savedAt ?? this.savedAt,
      data: data ?? this.data,
    );
  }

  JsonMap toJson() => {
    'gameId': gameId,
    'version': version,
    'savedAt': savedAt.toIso8601String(),
    'data': data,
  };

  factory SaveData.fromJson(JsonMap json) => SaveData(
    gameId: json['gameId'] as String,
    version: json['version'] as int,
    savedAt: DateTime.parse(json['savedAt'] as String),
    data: json['data'] as JsonMap,
  );
}
