import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/game_state.dart';
import '../models/room.dart';

class GameService {
  static final GameService _instance = GameService._internal();
  factory GameService() => _instance;
  GameService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  String? _currentPlayerId;
  String? _currentRoomCode;

  String get currentPlayerId {
    _currentPlayerId ??= _uuid.v4();
    return _currentPlayerId!;
  }

  String? get currentRoomCode => _currentRoomCode;

  String _generateJoinCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random();
    return List.generate(6, (index) => chars[random.nextInt(chars.length)]).join();
  }

  Future<Room?> createRoom() async {
    if (_currentRoomCode != null) {
      await leaveRoom(_currentRoomCode!);
    }

    String joinCode;
    bool codeExists = true;
    int retries = 0;
    do {
      joinCode = _generateJoinCode();
      final docSnapshot = await _firestore.collection('rooms').doc(joinCode).get();
      codeExists = docSnapshot.exists;
      retries++;
      if (retries > 10) { // Safety break to prevent infinite loops
        throw Exception("Failed to generate a unique room code.");
      }
    } while (codeExists);


    final room = Room(
      joinCode: joinCode,
      hostId: currentPlayerId,
      gameState: GameState.initial(),
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _firestore.collection('rooms').doc(joinCode).set(room.toJson());
    _currentRoomCode = joinCode;
    return room;
  }

  Future<Room?> joinRoom(String joinCode) async {
    // Leave the current room if already in one.
    if (_currentRoomCode != null) {
      await leaveRoom(_currentRoomCode!);
    }

    final roomDoc = _firestore.collection('rooms').doc(joinCode.toUpperCase());
    final docSnapshot = await roomDoc.get();

    if (!docSnapshot.exists) {
      return null; // Room does not exist.
    }

    final room = Room.fromJson(docSnapshot.data()!);
    if (!room.isActive) {
      return null; // Room is not active.
    }

    // Check if the room is full with a different player.
    if (room.isFull && room.hostId != currentPlayerId && room.guestId != currentPlayerId) {
      return null; // Room is full with other players.
    }

    Room updatedRoom;
    if (room.hostId == currentPlayerId || room.guestId == currentPlayerId) {
      // Player is rejoining, no change to room state.
      updatedRoom = room;
    } else {
      // New guest joining.
      updatedRoom = room.copyWith(guestId: currentPlayerId);
      await roomDoc.update({'guestId': currentPlayerId});
    }

    _currentRoomCode = joinCode;
    return updatedRoom;
  }

  Stream<Room?> getRoomStream(String joinCode) {
    return _firestore.collection('rooms').doc(joinCode).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return Room.fromJson(snapshot.data()!);
    });
  }

  Future<bool> makeMove(String joinCode, int cellIndex) async {
    final roomDoc = _firestore.collection('rooms').doc(joinCode);
    return _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomDoc);
      if (!roomSnapshot.exists) return false;
      final room = Room.fromJson(roomSnapshot.data()!);

      if (!room.canStart) return false;

      final gameState = room.gameState;
      final isHostTurn = gameState.currentPlayer == 'X';
      final isCurrentPlayerHost = currentPlayerId == room.hostId;

      if (isHostTurn != isCurrentPlayerHost ||
          gameState.board[cellIndex].isNotEmpty ||
          gameState.gameStatus.isNotEmpty) {
        return false;
      }

      final newBoard = List<String>.from(gameState.board);
      newBoard[cellIndex] = gameState.currentPlayer;

      final winResult = _checkWinner(newBoard);
      final isDraw = !newBoard.contains('') && winResult == null;

      String newGameStatus = '';
      String? winner;
      List<int>? winningPattern;

      if (winResult != null) {
        winner = winResult['player'];
        winningPattern = winResult['pattern'];
        newGameStatus = 'Player $winner Wins!';
      } else if (isDraw) {
        newGameStatus = 'It\'s a Draw!';
      }

      final newGameState = gameState.copyWith(
        board: newBoard,
        currentPlayer: gameState.currentPlayer == 'X' ? 'O' : 'X',
        gameStatus: newGameStatus,
        winner: winner,
        winningPattern: winningPattern,
        moveCount: gameState.moveCount + 1,
      );

      final updatedRoom = room.copyWith(gameState: newGameState);
      transaction.update(roomDoc, updatedRoom.toJson());
      return true;
    }).catchError((error) {
      return false;
    });
  }

  Map<String, dynamic>? _checkWinner(List<String> board) {
    const List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // columns
      [0, 4, 8], [2, 4, 6], // diagonals
    ];

    for (var pattern in winPatterns) {
      if (board[pattern[0]].isNotEmpty &&
          board[pattern[0]] == board[pattern[1]] &&
          board[pattern[1]] == board[pattern[2]]) {
        return {
          'player': board[pattern[0]],
          'pattern': pattern,
        };
      }
    }
    return null;
  }

  Future<void> restartGame(String joinCode) async {
    final roomDoc = _firestore.collection('rooms').doc(joinCode);
    final docSnapshot = await roomDoc.get();
    if (!docSnapshot.exists) return;

    final newGameState = GameState.initial();
    await roomDoc.update({'gameState': newGameState.toJson()});
  }

  Future<void> leaveRoom(String joinCode) async {
    final roomDoc = _firestore.collection('rooms').doc(joinCode);
    final docSnapshot = await roomDoc.get();
    if (!docSnapshot.exists) return;

    final room = Room.fromJson(docSnapshot.data()!);

    if (currentPlayerId == room.hostId) {
      if (room.guestId != null) {
        // Transfer host to guest
        await roomDoc.update({
          'hostId': room.guestId,
          'guestId': null,
          'gameState': GameState.initial().toJson(),
        });
      } else {
        // Host leaves, delete room
        await roomDoc.delete();
      }
    } else if (currentPlayerId == room.guestId) {
      // Guest is leaving
      await roomDoc.update({
        'guestId': null,
        'gameState': GameState.initial().toJson(),
      });
    }

    _currentRoomCode = null;
  }

  String getPlayerSymbol(Room room) {
    if (room.hostId == currentPlayerId) {
      return 'X';
    } else if (room.guestId == currentPlayerId) {
      return 'O';
    }
    return '';
  }

  bool isCurrentPlayerTurn(Room room) {
    if (!room.canStart) return false;
    final gameState = room.gameState;
    final isHostTurn = gameState.currentPlayer == 'X';
    final isCurrentPlayerHost = currentPlayerId == room.hostId;
    return isHostTurn == isCurrentPlayerHost;
  }
}
