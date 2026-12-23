import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/arcade_game.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_widgets.dart';
import 'game_player_screen.dart';

class ArcadeHome extends StatefulWidget {
  const ArcadeHome({super.key});

  @override
  State<ArcadeHome> createState() => _ArcadeHomeState();
}

class _ArcadeHomeState extends State<ArcadeHome> {
  int _tab = 0;
  final List<String> _roms = [];
  final Set<String> _favorites = {'Track Dash', 'Snake Bytes'};

  Future<void> _importRom() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['nes', 'gba', 'gb', 'gbc', 'sfc', 'smc', 'md', 'bin'],
        allowMultiple: true,
      );
      if (result == null || !mounted) return;
      setState(() => _roms.addAll(result.files.map((f) => f.name)));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${result.files.length} ROM file(s) added to shelf.'),
          backgroundColor: const Color(0xFF282046),
        ),
      );
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Picker error: ${e.message ?? e.code}')),
      );
    }
  }

  void _openGame(ArcadeGame game) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => GamePlayerScreen(game: game)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayed = _tab == 2
        ? games.where((g) => _favorites.contains(g.title)).toList()
        : games;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _topBar()),
            if (_tab == 0) ...[
              SliverToBoxAdapter(child: _heroBanner()),
              SliverToBoxAdapter(child: _sectionTitle('PLAYABLE RETRO GAMES', 'Tap any game to start')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _gameCard(games[i]),
                    childCount: games.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.88,
                  ),
                ),
              ),
            ] else if (_tab == 1) ...[
              SliverToBoxAdapter(child: _romShelf()),
            ] else ...[
              SliverToBoxAdapter(child: _sectionTitle('YOUR FAVORITES', '${displayed.length} games')),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _gameCard(displayed[i]),
                    childCount: displayed.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.88,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _bottomNav(),
    );
  }

  Widget _topBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(colors: [purpleColor, cyanColor]),
            ),
            child: const Icon(Icons.videogame_asset_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'RETROVERSE V3',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2),
              ),
              Text(
                '90S HANDHELD ARCADE',
                style: TextStyle(fontSize: 9, color: mutedColor, letterSpacing: 1.8),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: GestureDetector(
        onTap: () => _openGame(games[0]),
        child: Container(
          height: 175,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF39236E), Color(0xFF1A1E47), Color(0xFF101222)],
            ),
            border: Border.all(color: purpleColor.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const PillTag(text: 'FEATURED • 4 GAMES READY', color: cyanColor),
                    const SizedBox(height: 12),
                    const Text(
                      'TRACK DASH',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, height: 1),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Classic hurdles + tactile handheld pad',
                      style: TextStyle(fontSize: 11, color: mutedColor),
                    ),
                    const SizedBox(height: 14),
                    TactileButton(
                      width: 118,
                      height: 36,
                      onTap: () => _openGame(games[0]),
                      child: const Text(
                        'PLAY NOW',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.directions_run_rounded, size: 76, color: cyanColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String sub) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.6)),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 10, color: mutedColor)),
        ],
      ),
    );
  }

  Widget _gameCard(ArcadeGame game) {
    final fav = _favorites.contains(game.title);
    return GestureDetector(
      onTap: () => _openGame(game),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: panelColor,
          border: Border.all(color: game.color.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [game.color.withValues(alpha: 0.45), panelColor],
                  ),
                ),
                child: Stack(
                  children: [
                    Center(child: Icon(game.icon, size: 52, color: Colors.white)),
                    Positioned(top: 10, left: 10, child: PillTag(text: game.tag, color: Colors.white)),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: IconButton(
                        onPressed: () {
                          setState(() {
                            if (!_favorites.add(game.title)) {
                              _favorites.remove(game.title);
                            }
                          });
                        },
                        icon: Icon(
                          fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: fav ? pinkColor : Colors.white70,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text('${game.system} • ${game.genre}', style: const TextStyle(fontSize: 9, color: mutedColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _romShelf() {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('YOUR ROM SHELF', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          const SizedBox(height: 6),
          const Text(
            'Select your .nes / .gba / .gb / .sfc files. This shelf organizes ROM names; native C++ Libretro core bridging is needed to execute external ROMs.',
            style: TextStyle(fontSize: 11, color: mutedColor, height: 1.45),
          ),
          const SizedBox(height: 16),
          TactileButton(
            width: 170,
            height: 42,
            onTap: _importRom,
            child: const Text('IMPORT ROM FILES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
          ),
          const SizedBox(height: 18),
          if (_roms.isEmpty)
            const GlassPanel(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('No ROMs imported yet', style: TextStyle(color: mutedColor)),
                ),
              ),
            )
          else
            ..._roms.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassPanel(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.insert_drive_file_rounded, color: cyanColor),
                      const SizedBox(width: 10),
                      Expanded(child: Text(r, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bottomNav() {
    return NavigationBar(
      backgroundColor: const Color(0xFF0E0E1A),
      selectedIndex: _tab,
      onDestinationSelected: (i) => setState(() => _tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.sd_storage_rounded), label: 'ROM Shelf'),
        NavigationDestination(icon: Icon(Icons.favorite_rounded), label: 'Favorites'),
      ],
    );
  }
}
