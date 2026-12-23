import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/arcade_game.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';

class GamePlayerScreen extends StatefulWidget {
  final ArcadeGame game;
  const GamePlayerScreen({super.key, required this.game});

  @override
  State<GamePlayerScreen> createState() => _GamePlayerScreenState();
}

class _GamePlayerScreenState extends State<GamePlayerScreen> {
  Timer? _timer;
  int _score = 0;
  int _highScore = 0;
  bool _running = false;
  bool _gameOver = false;

  // Shared / Hurdles state
  double _playerY = 0;
  double _velocity = 0;
  double _obstacleX = 1.15;

  // Space Blaster state
  double _shipX = 0.5;
  final List<Offset> _bullets = [];
  final List<Offset> _enemies = [];
  int _tick = 0;

  // Brick Breaker state
  double _paddleX = 0.5;
  double _ballX = 0.5;
  double _ballY = 0.7;
  double _ballDX = 0.018;
  double _ballDY = -0.022;
  final List<bool> _bricks = List.filled(18, true);

  // Snake state
  final int _cols = 14;
  final int _rows = 12;
  List<Point<int>> _snake = const [Point(6, 6), Point(5, 6), Point(4, 6)];
  Point<int> _dir = const Point(1, 0);
  Point<int> _food = const Point(10, 6);
  final Random _rng = Random();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startGame() {
    _timer?.cancel();
    setState(() {
      _score = 0;
      _gameOver = false;
      _running = true;
      _tick = 0;

      // Hurdles reset
      _playerY = 0;
      _velocity = 0;
      _obstacleX = 1.15;

      // Shooter reset
      _shipX = 0.5;
      _bullets.clear();
      _enemies.clear();

      // Bricks reset
      _paddleX = 0.5;
      _ballX = 0.5;
      _ballY = 0.72;
      _ballDX = 0.018;
      _ballDY = -0.022;
      for (var i = 0; i < _bricks.length; i++) {
        _bricks[i] = true;
      }

      // Snake reset
      _snake = [const Point(6, 6), const Point(5, 6), const Point(4, 6)];
      _dir = const Point(1, 0);
      _food = const Point(10, 6);
    });

    final ms = widget.game.type == GameType.snake ? 190 : 28;
    _timer = Timer.periodic(Duration(milliseconds: ms), (_) => _update());
  }

  void _pauseGame() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _endGame() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _gameOver = true;
      if (_score > _highScore) _highScore = _score;
    });
  }

  void _update() {
    if (!mounted || !_running) return;
    setState(() {
      switch (widget.game.type) {
        case GameType.hurdles:
          _velocity += 0.015;
          _playerY += _velocity;
          _obstacleX -= 0.028;
          if (_playerY > 0) {
            _playerY = 0;
            _velocity = 0;
          }
          if (_obstacleX < -0.15) {
            _obstacleX = 1.15;
            _score += 100;
          }
          if (_obstacleX < 0.22 && _obstacleX > 0.06 && _playerY > -0.16) {
            _endGame();
          }
          break;

        case GameType.shooter:
          _tick++;
          if (_tick % 24 == 0) {
            _enemies.add(Offset(0.1 + _rng.nextDouble() * 0.8, 0.05));
          }
          for (var i = _bullets.length - 1; i >= 0; i--) {
            _bullets[i] = Offset(_bullets[i].dx, _bullets[i].dy - 0.045);
            if (_bullets[i].dy < 0) _bullets.removeAt(i);
          }
          for (var i = _enemies.length - 1; i >= 0; i--) {
            _enemies[i] = Offset(_enemies[i].dx, _enemies[i].dy + 0.012);
            if (_enemies[i].dy > 0.92) {
              _endGame();
              return;
            }
          }
          for (var bi = _bullets.length - 1; bi >= 0; bi--) {
            for (var ei = _enemies.length - 1; ei >= 0; ei--) {
              if ((_bullets[bi] - _enemies[ei]).distance < 0.09) {
                _bullets.removeAt(bi);
                _enemies.removeAt(ei);
                _score += 150;
                break;
              }
            }
          }
          break;

        case GameType.bricks:
          _ballX += _ballDX;
          _ballY += _ballDY;
          if (_ballX <= 0.04 || _ballX >= 0.96) _ballDX = -_ballDX;
          if (_ballY <= 0.04) _ballDY = -_ballDY;
          if (_ballY >= 0.86 && _ballY <= 0.93 && (_ballX - _paddleX).abs() < 0.16) {
            _ballDY = -_ballDY.abs();
          }
          if (_ballY > 1.0) {
            _endGame();
            return;
          }
          for (var i = 0; i < _bricks.length; i++) {
            if (!_bricks[i]) continue;
            final col = i % 6;
            final row = i ~/ 6;
            final bx = 0.08 + col * 0.145 + 0.06;
            final by = 0.10 + row * 0.09 + 0.03;
            if ((_ballX - bx).abs() < 0.085 && (_ballY - by).abs() < 0.05) {
              _bricks[i] = false;
              _ballDY = -_ballDY;
              _score += 100;
              break;
            }
          }
          if (_bricks.every((b) => !b)) {
            for (var i = 0; i < _bricks.length; i++) {
              _bricks[i] = true;
            }
          }
          break;

        case GameType.snake:
          final next = Point(_snake.first.x + _dir.x, _snake.first.y + _dir.y);
          if (next.x < 0 ||
              next.x >= _cols ||
              next.y < 0 ||
              next.y >= _rows ||
              _snake.contains(next)) {
            _endGame();
            return;
          }
          _snake = [next, ..._snake];
          if (next == _food) {
            _score += 100;
            _food = Point(_rng.nextInt(_cols), _rng.nextInt(_rows));
          } else {
            _snake.removeLast();
          }
          break;
      }
    });
  }

  void _onUp() {
    if (widget.game.type == GameType.snake && _dir.y == 0) {
      _dir = const Point(0, -1);
    } else if (widget.game.type == GameType.hurdles) {
      _onAction();
    }
  }

  void _onDown() {
    if (widget.game.type == GameType.snake && _dir.y == 0) {
      _dir = const Point(0, 1);
    }
  }

  void _onLeft() {
    if (widget.game.type == GameType.snake && _dir.x == 0) {
      _dir = const Point(-1, 0);
    } else if (widget.game.type == GameType.shooter) {
      setState(() => _shipX = (_shipX - 0.1).clamp(0.08, 0.92));
    } else if (widget.game.type == GameType.bricks) {
      setState(() => _paddleX = (_paddleX - 0.12).clamp(0.14, 0.86));
    }
  }

  void _onRight() {
    if (widget.game.type == GameType.snake && _dir.x == 0) {
      _dir = const Point(1, 0);
    } else if (widget.game.type == GameType.shooter) {
      setState(() => _shipX = (_shipX + 0.1).clamp(0.08, 0.92));
    } else if (widget.game.type == GameType.bricks) {
      setState(() => _paddleX = (_paddleX + 0.12).clamp(0.14, 0.86));
    }
  }

  void _onAction() {
    if (!_running) {
      _startGame();
      return;
    }
    if (widget.game.type == GameType.hurdles && _playerY == 0) {
      _velocity = -0.21;
    } else if (widget.game.type == GameType.shooter) {
      setState(() => _bullets.add(Offset(_shipX, 0.85)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          widget.game.title.toUpperCase(),
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.6),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _retroHud(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: cyanColor.withValues(alpha: 0.45), width: 2),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1A1440), Color(0xFF0E1428), Color(0xFF090910)],
                      ),
                    ),
                    child: Stack(
                      children: [
                        _buildGameCanvas(),
                        if (!_running)
                          Container(
                            color: Colors.black.withValues(alpha: 0.55),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_gameOver)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 12),
                                      child: Text(
                                        'GAME OVER',
                                        style: TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w900,
                                          color: pinkColor,
                                          letterSpacing: 2,
                                        ),
                                      ),
                                    ),
                                  TactileButton(
                                    width: 150,
                                    height: 44,
                                    onTap: _startGame,
                                    child: Text(
                                      _gameOver ? 'PLAY AGAIN' : 'START GAME',
                                      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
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
            ),
            HandheldController(
              onUp: _onUp,
              onDown: _onDown,
              onLeft: _onLeft,
              onRight: _onRight,
              onA: _onAction,
              onB: _onAction,
              onStart: _startGame,
              onPause: _pauseGame,
            ),
          ],
        ),
      ),
    );
  }

  Widget _retroHud() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1430),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cyanColor.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'SCORE  ${_score.toString().padLeft(6, '0')}',
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          Text(
            'HI  ${_highScore.toString().padLeft(6, '0')}',
            style: const TextStyle(
              color: Color(0xFFFFD66B),
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCanvas() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        switch (widget.game.type) {
          case GameType.hurdles:
            return Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 42,
                  child: Container(height: 3, color: const Color(0xFFFFB45C)),
                ),
                Positioned(
                  left: 38,
                  bottom: 46 + (_playerY * -220),
                  child: const Icon(Icons.directions_run_rounded, size: 48, color: Color(0xFFFFD66B)),
                ),
                Positioned(
                  left: w * _obstacleX,
                  bottom: 46,
                  child: Container(
                    width: 14,
                    height: 38,
                    decoration: BoxDecoration(
                      color: pinkColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            );

          case GameType.shooter:
            return Stack(
              children: [
                ..._bullets.map(
                  (b) => Positioned(
                    left: w * b.dx - 3,
                    top: h * b.dy,
                    child: Container(width: 6, height: 14, color: cyanColor),
                  ),
                ),
                ..._enemies.map(
                  (e) => Positioned(
                    left: w * e.dx - 15,
                    top: h * e.dy,
                    child: const Icon(Icons.bug_report_rounded, color: pinkColor, size: 30),
                  ),
                ),
                Positioned(
                  left: w * _shipX - 18,
                  bottom: 18,
                  child: const Icon(Icons.rocket_rounded, color: Color(0xFFFFD66B), size: 38),
                ),
              ],
            );

          case GameType.bricks:
            return Stack(
              children: [
                ...List.generate(_bricks.length, (i) {
                  if (!_bricks[i]) return const SizedBox.shrink();
                  final col = i % 6;
                  final row = i ~/ 6;
                  return Positioned(
                    left: w * (0.06 + col * 0.148),
                    top: h * (0.09 + row * 0.085),
                    child: Container(
                      width: w * 0.128,
                      height: h * 0.055,
                      decoration: BoxDecoration(
                        color: row == 0
                            ? pinkColor
                            : row == 1
                                ? const Color(0xFFFFB45C)
                                : cyanColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                }),
                Positioned(
                  left: w * _ballX - 7,
                  top: h * _ballY - 7,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                  ),
                ),
                Positioned(
                  left: w * _paddleX - 42,
                  bottom: 22,
                  child: Container(
                    width: 84,
                    height: 12,
                    decoration: BoxDecoration(
                      color: purpleColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            );

          case GameType.snake:
            final cw = w / _cols;
            final ch = h / _rows;
            return Stack(
              children: [
                Positioned(
                  left: _food.x * cw + 2,
                  top: _food.y * ch + 2,
                  child: Container(
                    width: cw - 4,
                    height: ch - 4,
                    decoration: const BoxDecoration(color: pinkColor, shape: BoxShape.circle),
                  ),
                ),
                ..._snake.map(
                  (p) => Positioned(
                    left: p.x * cw + 1,
                    top: p.y * ch + 1,
                    child: Container(
                      width: cw - 2,
                      height: ch - 2,
                      decoration: BoxDecoration(
                        color: p == _snake.first ? cyanColor : const Color(0xFF79E2A5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ],
            );
        }
      },
    );
  }
}
