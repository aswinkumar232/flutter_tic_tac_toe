// lib/main.dart
// Simple Tic-Tac-Toe Flutter app (two-player on same device)
// Features:
// - 3x3 grid, current player display
// - Win/draw detection + highlight winning line
// - Restart button (reset board) and Reset Scores
// - Simple animations (tile scale + color change on win, AnimatedSwitcher for player)
// - Scoreboard (X / O / Draws) and Undo last move (only before a win)

import 'package:flutter/material.dart';

void main() => runApp(const TicTacToeApp());

class TicTacToeApp extends StatelessWidget {
  const TicTacToeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tic Tac Toe',
      theme: ThemeData(useMaterial3: true),
      home: const GamePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  // board positions: null, 'X' or 'O'
  List<String?> _board = List<String?>.filled(9, null);
  String _currentPlayer = 'X';
  String? _winner; // 'X', 'O' or 'Draw'
  List<int> _winningLine = [];
  final List<int> _moveHistory = []; // stack of played indices

  int _xScore = 0;
  int _oScore = 0;
  int _draws = 0;

  static const List<List<int>> _winningCombos = [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  void _handleTap(int idx) {
    if (_board[idx] != null || _winner != null) return; // ignore

    setState(() {
      _board[idx] = _currentPlayer;
      _moveHistory.add(idx);
      _checkGame();

      if (_winner == null) {
        _currentPlayer = _currentPlayer == 'X' ? 'O' : 'X';
      } else {
        // update scores
        if (_winner == 'Draw') {
          _draws++;
        } else if (_winner == 'X') {
          _xScore++;
        } else if (_winner == 'O') {
          _oScore++;
        }
      }
    });
  }

  void _checkGame() {
    for (final combo in _winningCombos) {
      final a = _board[combo[0]];
      final b = _board[combo[1]];
      final c = _board[combo[2]];
      if (a != null && a == b && a == c) {
        _winner = a; // 'X' or 'O'
        _winningLine = combo;
        return;
      }
    }

    if (_board.where((e) => e == null).isEmpty) {
      _winner = 'Draw';
    }
  }

  void _resetBoard({bool keepScores = true}) {
    setState(() {
      _board = List<String?>.filled(9, null);
      _currentPlayer = 'X';
      _winner = null;
      _winningLine = [];
      _moveHistory.clear();

      if (!keepScores) {
        _xScore = 0;
        _oScore = 0;
        _draws = 0;
      }
    });
  }

  void _undoLastMove() {
    if (_moveHistory.isEmpty || _winner != null) return; // no undo allowed after a win
    setState(() {
      final last = _moveHistory.removeLast();
      _board[last] = null;
      _currentPlayer = _currentPlayer == 'X' ? 'O' : 'X';
    });
  }

  Widget _buildTile(int index, double tileSize) {
    final tileValue = _board[index];
    final isWinningCell = _winningLine.contains(index);

    // base background depending on occupancy
    Color baseColor = Colors.grey.shade100;
    if (tileValue == 'X') baseColor = Colors.blue.shade50;
    if (tileValue == 'O') baseColor = Colors.red.shade50;
    if (isWinningCell) baseColor = Colors.greenAccent.shade100;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1.0, end: isWinningCell ? 1.06 : 1.0),
      duration: const Duration(milliseconds: 300),
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: child,
        );
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: tileSize,
        height: tileSize,
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isWinningCell ? Colors.green.shade700 : Colors.grey.shade400,
            width: isWinningCell ? 3 : 1,
          ),
          boxShadow: isWinningCell
              ? [BoxShadow(color: Colors.green.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 4))]
              : null,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _handleTap(index),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Text(
                tileValue ?? '',
                key: ValueKey(tileValue ?? index),
                style: TextStyle(
                  fontSize: tileSize * 0.45,
                  fontWeight: FontWeight.bold,
                  color: tileValue == 'X' ? Colors.blue.shade800 : Colors.red.shade800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final double boardSize = mq.size.width < 420 ? mq.size.width * 0.92 : 420;
    final double tileSize = (boardSize - 6 * 2 - 6 * 2) / 3; // approximate spacing

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Reset everything (scores too)',
            onPressed: () => _resetBoard(keepScores: false),
            icon: const Icon(Icons.refresh_outlined),
          )
        ],
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Scoreboard + Controls
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Scores
                Row(
                  children: [
                    _scoreBadge('X', _xScore, Colors.blue.shade700),
                    const SizedBox(width: 12),
                    _scoreBadge('Draw', _draws, Colors.grey.shade700),
                    const SizedBox(width: 12),
                    _scoreBadge('O', _oScore, Colors.red.shade700),
                  ],
                ),

                // Action Buttons
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Undo last move',
                      onPressed: _undoLastMove,
                      icon: const Icon(Icons.undo),
                    ),
                    ElevatedButton(
                      onPressed: () => _resetBoard(),
                      child: const Text('Restart'),
                    ),
                  ],
                )
              ],
            ),

            const SizedBox(height: 18),

            // Current player display
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
              child: _winner == null
                  ? Text(
                      'Current: $_currentPlayer',
                      key: ValueKey('current_$_currentPlayer'),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                    )
                  : Row(
                      key: const ValueKey('winner_row'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_winner != 'Draw')
                          Text(
                            'Winner: $_winner',
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                          )
                        else
                          const Text(
                            'Draw',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                          ),
                      ],
                    ),
            ),

            const SizedBox(height: 16),

            // Game board
            Center(
              child: Container(
                width: boardSize,
                height: boardSize,
                padding: const EdgeInsets.all(6),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1,
                  ),
                  itemCount: 9,
                  itemBuilder: (context, index) {
                    return _buildTile(index, tileSize);
                  },
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Small hint / next steps
            Text(
              _winner == null ? 'Tap a tile to play' : 'Tap Restart to play again',
              style: const TextStyle(color: Colors.grey),
            ),

            const Spacer(),

            // Footer: short credits
            const Text('Built with Flutter • Two-player local game', style: TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }

  Widget _scoreBadge(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('$value', style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          )
        ],
      ),
    );
  }
}
