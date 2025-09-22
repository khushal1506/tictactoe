

import 'package:flutter/material.dart';
import 'waiting_room_screen.dart';
import '../services/game_service.dart';

class OnlineGameCreateJoinScreen extends StatefulWidget {
  const OnlineGameCreateJoinScreen({super.key});

  @override
  State<OnlineGameCreateJoinScreen> createState() =>
      _OnlineGameCreateJoinScreenState();
}

class _OnlineGameCreateJoinScreenState
    extends State<OnlineGameCreateJoinScreen> {
  final TextEditingController _joinCodeController = TextEditingController();
  final GameService _gameService = GameService();

  bool _isCreatingGame = false;
  bool _isJoiningGame = false;

  @override
  void dispose() {
    _joinCodeController.dispose();
    super.dispose();
  }

  Future<void> _createGame() async {
    setState(() {
      _isCreatingGame = true;
    });

    try {
      final room = await _gameService.createRoom();
      if (mounted && room != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                WaitingRoomScreen(joinCode: room.joinCode, isHost: true),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating game: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreatingGame = false;
        });
      }
    }
  }

  Future<void> _joinGame() async {
    final joinCode = _joinCodeController.text.trim().toUpperCase();
    if (joinCode.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid 6-character join code'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isJoiningGame = true;
    });

    try {
      final room = await _gameService.joinRoom(joinCode);
      if (mounted && room != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) =>
                WaitingRoomScreen(joinCode: joinCode, isHost: false),
          ),
        );
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Room not found or is full'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error joining game: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isJoiningGame = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoading = _isCreatingGame || _isJoiningGame;

    return Scaffold(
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
                          'Online Game',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w300,
                            color: const Color(0xFFF5F5DC),
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),


                              ),
                              const SizedBox(height: 32),
                              Text(
                                'Play Online!',
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w300,
                                  color: const Color(0xFFF5F5DC),
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Create a new game or join an existing one with a friend.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.7),
                                  letterSpacing: 0.3,
                                ),
                              ),
                              const SizedBox(height: 48),
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        const Color(0xFF2A5D31),
                                        const Color(0xFF1E4A26),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF2A5D31).withOpacity(0.3),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: isLoading ? null : _createGame,
                                    icon: _isCreatingGame
                                        ? SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: const Color(0xFFF5F5DC),
                                            ),
                                          )
                                        : Icon(
                                            Icons.add,
                                            color: const Color(0xFFF5F5DC),
                                          ),
                                    label: Text(
                                      _isCreatingGame
                                          ? 'Creating...'
                                          : 'Create Game',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: const Color(0xFFF5F5DC),
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Container(
                        height: 1,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              const Color(0xFFF5F5DC).withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Join Game',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w300,
                              color: const Color(0xFFF5F5DC),
                              letterSpacing: 0.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Enter the code shared by your friend',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: const Color(0xFFF5F5DC).withOpacity(0.6),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5DC).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFF5F5DC).withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: TextField(
                              controller: _joinCodeController,
                              decoration: InputDecoration(
                                labelText: 'Join Code',
                                labelStyle: TextStyle(
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.7),
                                ),
                                hintText: 'Enter 6-character code',
                                hintStyle: TextStyle(
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.5),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(20),
                                prefixIcon: Icon(
                                  Icons.key_outlined,
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.7),
                                ),
                                counterStyle: TextStyle(
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.5),
                                ),
                              ),
                              style: TextStyle(
                                color: const Color(0xFFF5F5DC),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 2,
                              ),
                              textCapitalization: TextCapitalization.characters,
                              maxLength: 6,
                              enabled: !isLoading,
                            ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: double.infinity,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5DC).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color(
                                    0xFFF5F5DC,
                                  ).withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: ElevatedButton.icon(
                                onPressed: isLoading ? null : _joinGame,
                                icon: _isJoiningGame
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: const Color(0xFFF5F5DC),
                                        ),
                                      )
                                    : Icon(
                                        Icons.arrow_forward,
                                        color: const Color(0xFFF5F5DC),
                                      ),
                                label: Text(
                                  _isJoiningGame ? 'Joining...' : 'Join Game',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFF5F5DC),
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
