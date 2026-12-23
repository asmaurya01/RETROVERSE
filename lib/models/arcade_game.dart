import 'package:flutter/material.dart';

enum GameType { hurdles, shooter, bricks, snake }

class ArcadeGame {
  final String title;
  final String genre;
  final String system;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String tag;
  final GameType type;

  const ArcadeGame({
    required this.title,
    required this.genre,
    required this.system,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.tag,
    required this.type,
  });
}

const List<ArcadeGame> games = [
  ArcadeGame(
    title: 'Track Dash',
    genre: 'Sports',
    system: 'NES STYLE',
    subtitle: 'Run & jump hurdles like 90s arcade classics',
    icon: Icons.directions_run_rounded,
    color: Color(0xFF9B63FF),
    tag: 'PLAYABLE',
    type: GameType.hurdles,
  ),
  ArcadeGame(
    title: 'Space Blaster',
    genre: 'Shooter',
    system: 'GBA STYLE',
    subtitle: 'Defend the neon galaxy from pixel invaders',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF54D9F4),
    tag: 'PLAYABLE',
    type: GameType.shooter,
  ),
  ArcadeGame(
    title: 'Brick Breaker',
    genre: 'Arcade',
    system: 'GBC STYLE',
    subtitle: 'Smash through glowing retro walls',
    icon: Icons.grid_view_rounded,
    color: Color(0xFFFFB45C),
    tag: 'PLAYABLE',
    type: GameType.bricks,
  ),
  ArcadeGame(
    title: 'Snake Bytes',
    genre: 'Classic',
    system: '90S RETRO',
    subtitle: 'Eat pixel berries and beat your high score',
    icon: Icons.polyline_rounded,
    color: Color(0xFF79E2A5),
    tag: 'PLAYABLE',
    type: GameType.snake,
  ),
];
