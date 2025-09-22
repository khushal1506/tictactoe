import 'game_state.dart';

class Room {
  final String joinCode;
  final String hostId;
  final String? guestId;
  final GameState gameState;
  final DateTime createdAt;
  final bool isActive;

  const Room({
    required this.joinCode,
    required this.hostId,
    this.guestId,
    required this.gameState,
    required this.createdAt,
    required this.isActive,
  });

  bool get isFull => guestId != null;
  bool get canStart => isFull && isActive;

  Room copyWith({
    String? joinCode,
    String? hostId,
    String? guestId,
    GameState? gameState,
    DateTime? createdAt,
    bool? isActive,
  }) {
    return Room(
      joinCode: joinCode ?? this.joinCode,
      hostId: hostId ?? this.hostId,
      guestId: guestId ?? this.guestId,
      gameState: gameState ?? this.gameState,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'joinCode': joinCode,
      'hostId': hostId,
      'guestId': guestId,
      'gameState': gameState.toJson(),
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
    };
  }

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      joinCode: json['joinCode'],
      hostId: json['hostId'],
      guestId: json['guestId'],
      gameState: GameState.fromJson(json['gameState']),
      createdAt: DateTime.parse(json['createdAt']),
      isActive: json['isActive'],
    );
  }
}