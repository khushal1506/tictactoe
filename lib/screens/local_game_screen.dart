
import 'package:flutter/material.dart';
import '../widgets/game_board.dart';
import '../widgets/player_indicator.dart';
import '../widgets/result_banner.dart';

class LocalGameScreen extends StatefulWidget {
  const LocalGameScreen({super.key});

  @override
  State<LocalGameScreen> createState() => _LocalGameScreenState();
}

class _LocalGameScreenState extends State<LocalGameScreen> {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  String gameStatus = '';
  List<int>? winningPattern;

  void _onCellTapped(int index) {
    if (board[index].isEmpty && gameStatus.isEmpty) {
      setState(() {
        board[index] = currentPlayer;
        final winResult = _checkWinner();
        if (winResult != null) {
          winningPattern = winResult;
          gameStatus = 'Player $currentPlayer Wins!';
        } else if (!board.contains('')) {
          gameStatus = 'It\'s a Draw!';
        } else {
          currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
        }
      });
    }
  }

  List<int>? _checkWinner() {
    const List<List<int>> winPatterns = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // Rows
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // Columns
      [0, 4, 8], [2, 4, 6], // Diagonals
    ];

    for (var pattern in winPatterns) {
      if (board[pattern[0]] == board[pattern[1]] &&
          board[pattern[1]] == board[pattern[2]] &&
          board[pattern[0]].isNotEmpty) {
        return pattern;
      }
    }
    return null;
  }

  void _restartGame() {
    setState(() {
      board = List.filled(9, '');
      currentPlayer = 'X';
      gameStatus = '';
      winningPattern = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Main game content
          Container(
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
                  // Header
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
                            onPressed: () => Navigator.of(context).pop(),
                            icon: Icon(
                              Icons.arrow_back_ios,
                              color: const Color(0xFFF5F5DC),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: Text(
                              'Local Game',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w300,
                                color: const Color(0xFFF5F5DC),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 48), // Balance the back button
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          // Player indicators
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5DC).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFF5F5DC).withOpacity(0.1),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                PlayerIndicator(
                                  player: 'X',
                                  label: 'Player X',
                                  isActive: currentPlayer == 'X' && gameStatus.isEmpty,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF2A5D31),
                                        const Color(0xFF1E4A26),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    'VS',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: const Color(0xFFF5F5DC),
                                    ),
                                  ),
                                ),
                                PlayerIndicator(
                                  player: 'O',
                                  label: 'Player O',
                                  isActive: currentPlayer == 'O' && gameStatus.isEmpty,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Game Board
                          Expanded(
                            flex: 3,
                            child: Center(
                              child: AspectRatio(
                                aspectRatio: 1.0,
                                child: GameBoard(
                                  board: board,
                                  onCellTapped: _onCellTapped,
                                  winningPattern: winningPattern,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Game status
                          SizedBox(
                            height: 80,
                            child: Center(
                              child: gameStatus.isEmpty
                                  ? Container(
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2A5D31).withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: const Color(0xFF2A5D31).withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.touch_app_outlined,
                                      color: const Color(0xFFF5F5DC).withOpacity(0.8),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      'Tap a cell to make your move',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFFF5F5DC).withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                                  : const SizedBox.shrink(),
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
          if (gameStatus.isNotEmpty)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: ResultBanner(
                    result: gameStatus,
                    winner: gameStatus.contains('Player X') ? 'X' :
                    gameStatus.contains('Player O') ? 'O' : null,
                    onPlayAgain: _restartGame,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
