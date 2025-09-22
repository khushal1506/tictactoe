
import 'package:flutter/material.dart';

class GameCell extends StatefulWidget {
  final String value;
  final VoidCallback onTap;
  final Map<String, bool> showBorder;
  final bool isWinningCell;

  const GameCell({
    super.key,
    required this.value,
    required this.onTap,
    required this.showBorder,
    this.isWinningCell = false,
  });

  @override
  State<GameCell> createState() => _GameCellState();
}

class _GameCellState extends State<GameCell>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _tapController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _tapScaleAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _tapController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeIn),
    );
    _tapScaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );

    if (widget.value.isNotEmpty) {
      _scaleController.forward();
    }
  }

  @override
  void didUpdateWidget(GameCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value.isNotEmpty && oldWidget.value.isEmpty) {
      _scaleController.forward();
    } else if (widget.value.isEmpty && oldWidget.value.isNotEmpty) {
      _scaleController.reset();
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  void _onTapDown() {
    if (widget.value.isEmpty) {
      _tapController.forward().then((_) {
        _tapController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onTapDown(),
      onTap: widget.value.isEmpty ? widget.onTap : null,
      child: AnimatedBuilder(
        animation: Listenable.merge([_scaleController, _tapController]),
        builder: (context, child) {
          return Transform.scale(
            scale: _tapScaleAnimation.value,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: widget.isWinningCell
                    ? (widget.value == 'X' ? Colors.blue : Colors.red).withOpacity(0.15)
                    : widget.value.isEmpty
                    ? Theme.of(context).colorScheme.surface
                    : Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(16),
                border: widget.isWinningCell
                    ? Border.all(
                  color: widget.value == 'X' ? Colors.blue : Colors.red,
                  width: 2,
                )
                    : Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  width: 1,
                ),
                boxShadow: [
                  if (widget.value.isNotEmpty || widget.isWinningCell)
                    BoxShadow(
                      color: widget.isWinningCell
                          ? (widget.value == 'X' ? Colors.blue : Colors.red).withOpacity(0.3)
                          : Colors.black.withOpacity(0.1),
                      blurRadius: widget.isWinningCell ? 12 : 8,
                      offset: const Offset(0, 4),
                      spreadRadius: widget.isWinningCell ? 2 : 0,
                    ),
                ],
              ),
              child: Center(
                child: widget.value.isNotEmpty
                    ? Transform.scale(
                  scale: _scaleAnimation.value,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isWinningCell
                            ? (widget.value == 'X' ? Colors.blue : Colors.red).withOpacity(0.2)
                            : (widget.value == 'X' ? Colors.blue : Colors.red).withOpacity(0.1),
                      ),
                      child: Center(
                        child: Text(
                          widget.value,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: widget.isWinningCell
                                ? (widget.value == 'X' ? Colors.blue : Colors.red)
                                : widget.value == 'X'
                                ? Colors.blue
                                : Colors.red,
                            shadows: widget.isWinningCell
                                ? [
                              Shadow(
                                color: (widget.value == 'X' ? Colors.blue : Colors.red).withOpacity(0.5),
                                blurRadius: 8,
                              ),
                            ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                    : Container(
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
