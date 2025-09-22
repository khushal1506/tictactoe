import 'package:flutter/material.dart';
import '../widgets/game_board.dart';
import '../widgets/player_indicator.dart';
import '../services/game_service.dart';
import '../models/room.dart';
import 'dart:async';

class OnlineGameScreen extends StatefulWidget {
  final String joinCode;

  const OnlineGameScreen({
    super.key,
    required this.joinCode,
  });

  @override
  State<OnlineGameScreen> createState() => _OnlineGameScreenState();
}

class _OnlineGameScreenState extends State<OnlineGameScreen>
    with WidgetsBindingObserver {
  final GameService _gameService = GameService();
  StreamSubscription<Room?>? _roomSubscription;
  Room? _currentRoom;
  bool _hasShownDisconnectMessage = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeGame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
    }
  }

  void _initializeGame() {
    _roomSubscription = _gameService.getRoomStream(widget.joinCode)?.listen(
          (room) {
        if (!mounted) return;

        if (room == null) {
          if (!_hasShownDisconnectMessage) {
            _hasShownDisconnectMessage = true;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Game ended - room no longer exists.'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              Navigator.of(context).popUntil((route) => route.isFirst);
            }
          });
          return;
        }

        if (_currentRoom?.canStart == true && !room.canStart) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Opponent left the game'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }

        setState(() {
          _currentRoom = room;
        });
      },
      onError: (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connection error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  Future<void> _onCellTapped(int index) async {
    final room = _currentRoom;
    if (room == null || !room.canStart) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Waiting for opponent to join...'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    /// **FIXED**: Passed the `room` object to the service method.
    final isMyTurn = _gameService.isCurrentPlayerTurn(room);
    if (!isMyTurn || room.gameState.gameStatus.isNotEmpty) {
      if (!isMyTurn && room.gameState.gameStatus.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Wait for your turn!'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    final success = await _gameService.makeMove(widget.joinCode, index);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid move!'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _restartGame() async {
    if (_currentRoom == null || !_currentRoom!.canStart) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cannot restart - waiting for opponent'),
          duration: Duration(seconds: 2),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final shouldRestart = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart Game'),
        content: const Text('Are you sure you want to restart the game?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Restart'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    );

    if (shouldRestart == true) {
      await _gameService.restartGame(widget.joinCode);
    }
  }

  Future<void> _leaveGame() async {
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Game'),
        content: const Text('Are you sure you want to leave the game?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    );

    if (shouldLeave == true) {
      await _gameService.leaveRoom(widget.joinCode);
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _roomSubscription?.cancel();
    super.dispose();
  }

  String _getGameStatusText() {
    final room = _currentRoom;
    if (room == null) return 'Loading...';

    /// **FIXED**: Passed the `room` object to the service method.
    final playerSymbol = _gameService.getPlayerSymbol(room);

    if (!room.canStart) {
      return 'Waiting for opponent to join...';
    }

    if (room.gameState.gameStatus.isNotEmpty) {
      if (room.gameState.winner == playerSymbol) {
        return 'You Won! 🎉';
      } else if (room.gameState.winner != null) {
        return 'You Lose 😔';
      } else {
        return room.gameState.gameStatus;
      }
    }

    final isMyTurn = _gameService.isCurrentPlayerTurn(room);
    if (isMyTurn) {
      return 'Your turn - Tap a cell!';
    } else {
      return 'Opponent\'s turn...';
    }
  }

  Color _getStatusColor() {
    final room = _currentRoom;
    if (room == null) return Colors.grey;

    /// **FIXED**: Passed the `room` object to the service method.
    final playerSymbol = _gameService.getPlayerSymbol(room);

    if (!room.canStart) {
      return const Color(0xFFEAB308);
    }

    if (room.gameState.gameStatus.isNotEmpty) {
      if (room.gameState.winner == playerSymbol) {
        return const Color(0xFF2A5D31);
      } else if (room.gameState.winner != null) {
        return const Color(0xFFEF4444);
      } else {
        return Colors.blue;
      }
    }

    /// **FIXED**: Passed the `room` object to the service method.
    final isMyTurn = _gameService.isCurrentPlayerTurn(room);
    if (isMyTurn) {
      return const Color(0xFF2A5D31);
    } else {
      return const Color(0xFFEAB308);
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _currentRoom;

    final playerSymbol = room == null ? '' : _gameService.getPlayerSymbol(room);

    return WillPopScope(
      onWillPop: () async {
        await _leaveGame();
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0A0A0A),
                const Color(0xFF1A1A1A),
                const Color(0xFF2A2A2A),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5DC).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFF5F5DC).withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                        child: IconButton(
                          onPressed: _leaveGame,
                          icon: Icon(
                            Icons.arrow_back_ios,
                            color: const Color(0xFFF5F5DC),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Column(
                            children: [
                              Text(
                                'Online Game',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w300,
                                  color: const Color(0xFFF5F5DC),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                'Room: ${widget.joinCode}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: const Color(0xFFF5F5DC).withOpacity(0.6),
                                  letterSpacing: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F5DC).withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFF5F5DC).withOpacity(0.1),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: room?.canStart == true
                                              ? const Color(0xFF2A5D31)
                                              : const Color(0xFFEAB308),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        room?.canStart == true
                                            ? 'Connected'
                                            : 'Waiting...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xFFF5F5DC).withOpacity(0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        'You: ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFFF5F5DC).withOpacity(0.7),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: playerSymbol == 'X'
                                              ? const Color(0xFF3B82F6).withOpacity(0.2)
                                              : const Color(0xFFEF4444).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          playerSymbol,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: playerSymbol == 'X'
                                                ? const Color(0xFF3B82F6)
                                                : const Color(0xFFEF4444),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (room != null) ...[
                                    const SizedBox(height: 8),
                                    PlayerIndicator(
                                      player: room.gameState.currentPlayer,
                                      label: 'Turn',
                                      isActive: _gameService.isCurrentPlayerTurn(room),
                                    ),
                                  ],
                                ],
                              ),
                              Column(
                                children: [
                                  Text(
                                    'Moves',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: const Color(0xFFF5F5DC).withOpacity(0.7),
                                    ),
                                  ),
                                  Text(
                                    '${room?.gameState.moveCount ?? 0}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 20,
                                      color: const Color(0xFFF5F5DC),
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF2A5D31),
                                      const Color(0xFF1E4A26),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: _restartGame,
                                  icon: Icon(
                                    Icons.refresh,
                                    size: 18,
                                    color: const Color(0xFFF5F5DC),
                                  ),
                                  label: Text(
                                    'New',
                                    style: TextStyle(
                                      color: const Color(0xFFF5F5DC),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Expanded(
                          flex: 3,
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1.0,
                              child: room != null
                                  ? AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: GameBoard(
                                  key: ValueKey(room.gameState.moveCount),
                                  board: room.gameState.board,
                                  onCellTapped: _onCellTapped,
                                  winningPattern: room.gameState.winningPattern,
                                ),
                              )
                                  : Center(
                                child: SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      const Color(0xFF2A5D31),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 80,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: _getStatusColor().withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _getStatusColor().withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (room != null &&
                                      _gameService.isCurrentPlayerTurn(room) &&
                                      room.gameState.gameStatus.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            _getStatusColor(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Flexible(
                                    child: Text(
                                      _getGameStatusText(),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFF5F5DC),
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
