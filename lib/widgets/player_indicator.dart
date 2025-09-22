
import 'package:flutter/material.dart';

class PlayerIndicator extends StatefulWidget {
  final String player;
  final String label;
  final bool isActive;

  const PlayerIndicator({
    super.key,
    required this.player,
    required this.label,
    this.isActive = false,
  });

  @override
  State<PlayerIndicator> createState() => _PlayerIndicatorState();
}

class _PlayerIndicatorState extends State<PlayerIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.isActive) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PlayerIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isActive && oldWidget.isActive) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerColor = widget.player == 'X' ? Colors.blue : Colors.red;

    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: widget.isActive
                    ? playerColor.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: widget.isActive
                    ? Border.all(color: playerColor.withOpacity(0.3))
                    : null,
              ),
              child: Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.normal,
                  color: widget.isActive
                      ? playerColor
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Transform.scale(
              scale: widget.isActive ? _scaleAnimation.value : 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      playerColor,
                      playerColor.withOpacity(0.8),
                    ],
                  ),
                  border: Border.all(
                    color: widget.isActive
                        ? Colors.white
                        : Theme.of(context).colorScheme.outline,
                    width: widget.isActive ? 3 : 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: playerColor.withOpacity(widget.isActive ? 0.4 : 0.2),
                      blurRadius: widget.isActive ? 16 : 8,
                      spreadRadius: widget.isActive ? 4 : 2,
                    ),
                    if (widget.isActive)
                      BoxShadow(
                        color: playerColor.withOpacity(_pulseAnimation.value * 0.3),
                        blurRadius: 24,
                        spreadRadius: 8,
                      ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.player,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
