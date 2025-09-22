class GameState {
  final List<String> board;
  final String currentPlayer;
  final String gameStatus;
  final String? winner;
  final List<int>? winningPattern;
  final int moveCount;

  const GameState({
    required this.board,
    required this.currentPlayer,
    required this.gameStatus,
    this.winner,
    this.winningPattern,
    required this.moveCount,
  });

  GameState copyWith({
    List<String>? board,
    String? currentPlayer,
    String? gameStatus,
    String? winner,
    List<int>? winningPattern,
    int? moveCount,
  }) {
    return GameState(
      board: board ?? this.board,
      currentPlayer: currentPlayer ?? this.currentPlayer,
      gameStatus: gameStatus ?? this.gameStatus,
      winner: winner ?? this.winner,
      winningPattern: winningPattern ?? this.winningPattern,
      moveCount: moveCount ?? this.moveCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'board': board,
      'currentPlayer': currentPlayer,
      'gameStatus': gameStatus,
      'winner': winner,
      'winningPattern': winningPattern,
      'moveCount': moveCount,
    };
  }

  factory GameState.fromJson(Map<String, dynamic> json) {
    return GameState(
      board: List<String>.from(json['board']),
      currentPlayer: json['currentPlayer'],
      gameStatus: json['gameStatus'],
      winner: json['winner'],
      winningPattern: json['winningPattern'] != null
          ? List<int>.from(json['winningPattern'])
          : null,
      moveCount: json['moveCount'],
    );
  }

  static GameState initial() {
    return const GameState(
      board: ['', '', '', '', '', '', '', '', ''],
      currentPlayer: 'X',
      gameStatus: '',
      moveCount: 0,
    );
  }
}