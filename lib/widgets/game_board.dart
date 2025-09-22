
import 'package:flutter/material.dart';
import 'game_cell.dart';
import 'winning_line_painter.dart';

class GameBoard extends StatefulWidget {
  final List<String> board;
  final Function(int) onCellTapped;
  final List<int>? winningPattern;

  const GameBoard({
    super.key,
    required this.board,
    required this.onCellTapped,
    this.winningPattern,
  });

  @override
  State<GameBoard> createState() => _GameBoardState();
}

class _GameBoardState extends State<GameBoard>
    with SingleTickerProviderStateMixin {
  late AnimationController _winningLineController;
  late Animation<double> _winningLineAnimation;

  @override
  void initState() {
    super.initState();
    _winningLineController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _winningLineAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _winningLineController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(GameBoard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.winningPattern != null && oldWidget.winningPattern == null) {
      _winningLineController.forward();
    } else if (widget.winningPattern == null && oldWidget.winningPattern != null) {
      _winningLineController.reset();
    }
  }

  @override
  void dispose() {
    _winningLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          constraints: BoxConstraints(
            maxWidth: constraints.maxWidth,
            maxHeight: constraints.maxWidth,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Theme.of(context).colorScheme.surface,
                Theme.of(context).colorScheme.surface.withOpacity(0.8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 8),
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                blurRadius: 40,
                offset: const Offset(0, 16),
                spreadRadius: -8,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 1.0,
                      crossAxisSpacing: 4.0,
                      mainAxisSpacing: 4.0,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return GameCell(
                        value: widget.board[index],
                        onTap: () => widget.onCellTapped(index),
                        showBorder: _shouldShowBorder(index),
                        isWinningCell: widget.winningPattern?.contains(index) ?? false,
                      );
                    },
                  ),
                ),
                if (widget.winningPattern != null)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _winningLineAnimation,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: WinningLinePainter(
                            winningPattern: widget.winningPattern,
                            animation: _winningLineAnimation,
                            lineColor: _getWinningLineColor(),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Map<String, bool> _shouldShowBorder(int index) {
    return {
      'right': false, // No borders needed with spacing
      'bottom': false,
    };
  }

  Color _getWinningLineColor() {
    if (widget.winningPattern == null || widget.winningPattern!.isEmpty) {
      return Colors.green;
    }
    final winningSymbol = widget.board[widget.winningPattern![0]];
    return winningSymbol == 'X' ? Colors.blue : Colors.red;
  }
}


