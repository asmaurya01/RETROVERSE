import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Color(0xFF080811),
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  runApp(const RetroverseApp());
}

const _bg = Color(0xFF080811);
const _panel = Color(0xFF171727);
const _purple = Color(0xFF9B63FF);
const _cyan = Color(0xFF58DDF7);
const _muted = Color(0xFF9999B5);

class RetroverseApp extends StatelessWidget {
  const RetroverseApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'RETROVERSE',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _bg,
      colorScheme: ColorScheme.fromSeed(seedColor: _purple, brightness: Brightness.dark),
      useMaterial3: true,
      fontFamily: 'Roboto',
    ),
    home: const ArcadeHome(),
  );
}

class ArcadeGame {
  final String title, genre, system, subtitle;
  final IconData icon;
  final Color color;
  final String tag;
  const ArcadeGame(this.title, this.genre, this.system, this.subtitle, this.icon, this.color, this.tag);
}

const games = <ArcadeGame>[
  ArcadeGame('Pixel Dash', 'Platform', 'ORIGINAL', 'Jump into the neon night', Icons.directions_run_rounded, Color(0xFF9B63FF), 'PLAYABLE'),
  ArcadeGame('Space Blaster', 'Shooter', 'ORIGINAL', 'Defend the pixel galaxy', Icons.rocket_launch_rounded, Color(0xFF54D9F4), 'ARCADE'),
  ArcadeGame('Neon Racer', 'Racing', 'ORIGINAL', 'Chase the midnight grid', Icons.sports_motorsports_rounded, Color(0xFFFF7DAD), 'ARCADE'),
  ArcadeGame('Brick Breaker', 'Arcade', 'ORIGINAL', 'Break through the wall', Icons.grid_view_rounded, Color(0xFFFFB45C), 'ARCADE'),
  ArcadeGame('Dungeon Byte', 'Adventure', 'ORIGINAL', 'Explore the 8-bit realm', Icons.shield_moon_rounded, Color(0xFF79E2A5), 'ARCADE'),
  ArcadeGame('Turbo Tennis', 'Sports', 'ORIGINAL', 'A tiny court, big rallies', Icons.sports_tennis_rounded, Color(0xFFFFE27A), 'ARCADE'),
];

Widget _pill(String text, Color color) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  decoration: BoxDecoration(
    color: color.withOpacity(.12),
    borderRadius: BorderRadius.circular(30),
    border: Border.all(color: color.withOpacity(.4)),
  ),
  child: Text(text, style: TextStyle(fontSize: 8, letterSpacing: 1.1, color: color, fontWeight: FontWeight.bold)),
);

class ArcadeHome extends StatefulWidget {
  const ArcadeHome({super.key});
  @override
  State<ArcadeHome> createState() => _ArcadeHomeState();
}

class _ArcadeHomeState extends State<ArcadeHome> {
  int _tab = 0;
  String _query = '';
  final List<String> _roms = [];
  final Set<String> _favorites = {'Pixel Dash'};

  Future<void> _importRom() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['nes', 'gba', 'gb', 'gbc', 'sfc', 'smc', 'md', 'gen', 'bin'],
        allowMultiple: true,
        withData: false,
      );
      if (result == null || !mounted) return;
      setState(() => _roms.addAll(result.files.map((f) => f.name)));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${result.files.length} file(s) added to your ROM shelf. A compatible emulator core is still required to run them.'),
        backgroundColor: const Color(0xFF27223D),
      ));
    } on PlatformException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('File picker error: ${e.message ?? e.code}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLibrary = _tab == 1;
    final isRoms = _tab == 2;
    final shown = games.where((g) {
      final matches = ('${g.title} ${g.genre}').toLowerCase().contains(_query.toLowerCase());
      if (_tab == 3) return matches && _favorites.contains(g.title);
      return matches;
    }).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _topBar()),
            if (_tab == 0) ...[
              SliverToBoxAdapter(child: _hero()),
              SliverToBoxAdapter(child: _sectionHeader('YOUR ARCADE', 'Freshly loaded')),
              SliverToBoxAdapter(child: _featuredTile()),
              SliverToBoxAdapter(child: _sectionHeader('PICK UP & PLAY', 'All-time pixels')),
              SliverToBoxAdapter(child: _gameStrip()),
            ] else if (isRoms) ...[
              SliverToBoxAdapter(child: _romShelf()),
            ] else ...[
              SliverToBoxAdapter(child: _sectionHeader(isLibrary ? 'GAME LIBRARY' : 'YOUR FAVORITES', '${shown.length} titles')),
              SliverToBoxAdapter(child: _searchBox()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 120),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => GameCard(
                      game: shown[i],
                      favorite: _favorites.contains(shown[i].title),
                      onFavorite: () => setState(() {
                        if (!_favorites.add(shown[i].title)) _favorites.remove(shown[i].title);
                      }),
                      onTap: () => _openGame(shown[i]),
                    ),
                    childCount: shown.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14, childAspectRatio: .82,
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

  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
    child: Row(children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [Color(0xFF9E63FF), Color(0xFF3E9FFB)]),
          boxShadow: [BoxShadow(color: _purple.withOpacity(.35), blurRadius: 18, spreadRadius: 1)],
        ),
        child: const Icon(Icons.videogame_asset_rounded, color: Colors.white, size: 25),
      ),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('RETROVERSE', style: TextStyle(fontSize: 17, letterSpacing: 2.4, fontWeight: FontWeight.w900)),
        Text('THE ARCADE UNIVERSE', style: TextStyle(fontSize: 8, color: _muted, letterSpacing: 2.1)),
      ]),
      const Spacer(),
      GlassIconButton(icon: Icons.search_rounded, onTap: () {
        setState(() => _tab = 1);
      }),
      const SizedBox(width: 10),
      GlassIconButton(icon: Icons.tune_rounded, onTap: () => _showAbout()),
    ]),
  );

  Widget _hero() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: Container(
      height: 218,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Colors.white.withOpacity(.15)),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF30205A), Color(0xFF151A3B), Color(0xFF10101D)]),
        boxShadow: [BoxShadow(color: _purple.withOpacity(.16), blurRadius: 28, spreadRadius: 1)],
      ),
      child: Stack(children: [
        Positioned(right: -22, top: -25, child: _orb(175, _purple.withOpacity(.25))),
        Positioned(right: 30, bottom: -55, child: _orb(150, _cyan.withOpacity(.13))),
        Positioned.fill(child: CustomPaint(painter: GridPainter())),
        Positioned(left: 22, top: 20, child: _pill('FEATURED • ORIGINAL ARCADE', _cyan)),
        Positioned(left: 22, top: 63, child: const Text('PIXEL\nDASH', style: TextStyle(fontSize: 38, height: .98, fontWeight: FontWeight.w900, letterSpacing: 1.2))),
        Positioned(left: 23, bottom: 25, child: const Text('RUN • JUMP • SURVIVE', style: TextStyle(color: Color(0xFFB8B4D4), fontSize: 9, letterSpacing: 2.2))),
        Positioned(right: 23, top: 48, child: _pixelHero()),
        Positioned(right: 18, bottom: 18, child: GlassActionButton(label: 'PLAY NOW', icon: Icons.play_arrow_rounded, onTap: () => _openGame(games[0]))),
      ]),
    ),
  );

  Widget _pixelHero() => SizedBox(
    width: 138, height: 125,
    child: CustomPaint(painter: HeroPixelPainter()),
  );

  Widget _orb(double size, Color color) => Container(
    width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color,
      boxShadow: [BoxShadow(color: color, blurRadius: 50, spreadRadius: 15)]),
  );

  Widget _sectionHeader(String title, String subtitle) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
    child: Row(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ]),
      const Spacer(),
      if (title == 'PICK UP & PLAY') const Text('SWIPE  →', style: TextStyle(color: _muted, fontSize: 8, letterSpacing: 1.2)),
    ]),
  );

  Widget _featuredTile() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18),
    child: GestureDetector(
      onTap: () => _openGame(games[0]),
      child: GlassPanel(
        radius: 20,
        padding: const EdgeInsets.all(13),
        child: Row(children: [
          Container(width: 76, height: 68, decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), gradient: const LinearGradient(colors: [Color(0xFF673BC4), Color(0xFF1B9EB9)])), child: const Icon(Icons.bolt_rounded, size: 38)),
          const SizedBox(width: 13),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('PIXEL DASH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            SizedBox(height: 5),
            Text('A tiny arcade challenge made for quick sessions.', style: TextStyle(color: _muted, fontSize: 10, height: 1.35)),
          ])),
          const Icon(Icons.play_circle_fill_rounded, color: _cyan, size: 30),
        ]),
      ),
    ),
  );

  Widget _gameStrip() => SizedBox(
    height: 164,
    child: ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      scrollDirection: Axis.horizontal,
      itemCount: games.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (context, i) => SizedBox(width: 132, child: GameCard(
        game: games[i], favorite: _favorites.contains(games[i].title),
        onFavorite: () => setState(() {
          if (!_favorites.add(games[i].title)) _favorites.remove(games[i].title);
        }),
        onTap: () => _openGame(games[i]),
      )),
    ),
  );

  Widget _searchBox() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
    child: TextField(
      onChanged: (v) => setState(() => _query = v),
      decoration: InputDecoration(
        hintText: 'Search games or genres...',
        hintStyle: const TextStyle(color: _muted, fontSize: 12),
        prefixIcon: const Icon(Icons.search, color: _muted, size: 19),
        filled: true, fillColor: Colors.white.withOpacity(.045),
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(.09))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.white.withOpacity(.09))),
      ),
    ),
  );

  Widget _romShelf() => Padding(
    padding: const EdgeInsets.fromLTRB(18, 8, 18, 130),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('YOUR ROM SHELF', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 1.8)),
      const SizedBox(height: 6),
      const Text('Import your legally obtained game files. A compatible Libretro core is needed before ROMs can run.', style: TextStyle(color: _muted, fontSize: 11, height: 1.5)),
      const SizedBox(height: 18),
      GlassActionButton(label: 'IMPORT ROM FILES', icon: Icons.add_rounded, onTap: _importRom),
      const SizedBox(height: 20),
      if (_roms.isEmpty)
        GlassPanel(padding: const EdgeInsets.all(24), child: const Center(child: Column(children: [
          Icon(Icons.folder_open_rounded, size: 35, color: _muted),
          SizedBox(height: 10),
          Text('Your shelf is empty', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 4),
          Text('NES • GBA • GB • SNES • SEGA', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 1)),
        ])))
      else
        ..._roms.map((name) => Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: GlassPanel(padding: const EdgeInsets.all(13), child: Row(children: [
            const Icon(Icons.insert_drive_file_rounded, color: _cyan),
            const SizedBox(width: 10),
            Expanded(child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const Text('IMPORTED', style: TextStyle(fontSize: 8, color: _cyan, letterSpacing: 1)),
          ])),
        )),
      const SizedBox(height: 18),
      GlassPanel(padding: const EdgeInsets.all(14), child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, color: Color(0xFFFFC36B), size: 18),
        SizedBox(width: 10),
        Expanded(child: Text('ROM import stores file names in this prototype only. Actual console emulation, save states and audio require a native emulator core integration. No copyrighted ROMs or cores are bundled.', style: TextStyle(color: _muted, fontSize: 10, height: 1.45))),
      ])),
    ]),
  );

  Widget _bottomNav() => Container(
    decoration: BoxDecoration(
      color: const Color(0xF20C0C18),
      border: Border(top: BorderSide(color: Colors.white.withOpacity(.08))),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.35), blurRadius: 20)],
    ),
    child: SafeArea(top: false, child: Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        _navItem(Icons.home_rounded, 'HOME', 0),
        _navItem(Icons.grid_view_rounded, 'LIBRARY', 1),
        _navItem(Icons.sd_storage_rounded, 'ROM SHELF', 2),
        _navItem(Icons.favorite_rounded, 'FAVORITES', 3),
      ]),
    )),
  );

  Widget _navItem(IconData icon, String label, int index) {
    final active = _tab == index;
    return GestureDetector(
      onTap: () => setState(() { _tab = index; _query = ''; }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: active ? _purple.withOpacity(.18) : Colors.transparent,
          border: Border.all(color: active ? _purple.withOpacity(.42) : Colors.transparent),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 19, color: active ? _cyan : _muted),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 7, letterSpacing: .8, color: active ? Colors.white : _muted, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  void _openGame(ArcadeGame game) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ArcadePlayer(game: game)));
  }

  void _showAbout() {
    showDialog(context: context, builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF19182A),
      title: const Text('RETROVERSE'),
      content: const Text('Glass arcade prototype • Built-in original mini-game demo • ROM shelf import UI. Native emulator core integration is a separate development phase.'),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('GOT IT'))],
    ));
  }
}

class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  const GlassPanel({super.key, required this.child, this.padding = const EdgeInsets.all(12), this.radius = 18});
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Colors.white.withOpacity(.105), Colors.white.withOpacity(.025)]),
      border: Border.all(color: Colors.white.withOpacity(.13), width: 1),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.28), blurRadius: 16, offset: const Offset(0, 9)),
        BoxShadow(color: _purple.withOpacity(.045), blurRadius: 18, spreadRadius: 1)],
    ),
    child: child,
  );
}

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const GlassIconButton({super.key, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => _DepthButton(
    onTap: onTap, width: 42, height: 42,
    child: Icon(icon, color: Colors.white.withOpacity(.9), size: 19),
  );
}

class GlassActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const GlassActionButton({super.key, required this.label, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => _DepthButton(
    onTap: onTap, height: 43,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
      ]),
    ),
  );
}

class _DepthButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double? width, height;
  const _DepthButton({required this.child, required this.onTap, this.width, this.height});
  @override
  State<_DepthButton> createState() => _DepthButtonState();
}
class _DepthButtonState extends State<_DepthButton> {
  bool down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => down = true),
    onTapCancel: () => setState(() => down = false),
    onTapUp: (_) { setState(() => down = false); widget.onTap(); },
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 85),
      width: widget.width, height: widget.height,
      transform: Matrix4.translationValues(0.0, down ? 3.0 : 0.0, 0.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: down ? [const Color(0xFF28233E), const Color(0xFF12121E)] : [const Color(0xFF3A3158), const Color(0xFF171725)]),
        border: Border.all(color: Colors.white.withOpacity(.24)),
        boxShadow: down ? [BoxShadow(color: Colors.black.withOpacity(.5), blurRadius: 4, offset: const Offset(0, 2))]
          : [const BoxShadow(color: Color(0xFF05050A), blurRadius: 0, offset: Offset(0, 5)),
             BoxShadow(color: _purple.withOpacity(.2), blurRadius: 15, spreadRadius: -3),
             BoxShadow(color: Colors.white.withOpacity(.10), blurRadius: 1, offset: const Offset(0, -1))],
      ),
      child: Center(child: widget.child),
    ),
  );
}

class GameCard extends StatelessWidget {
  final ArcadeGame game;
  final bool favorite;
  final VoidCallback onFavorite, onTap;
  const GameCard({super.key, required this.game, required this.favorite, required this.onFavorite, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(19), color: const Color(0xFF171727),
        border: Border.all(color: Colors.white.withOpacity(.11)),
        boxShadow: [BoxShadow(color: game.color.withOpacity(.10), blurRadius: 18, spreadRadius: 1)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Stack(children: [
          Positioned.fill(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(18)), child: Container(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [game.color.withOpacity(.55), const Color(0xFF171727)])),
            child: CustomPaint(painter: CardPixelPainter(game.color), child: Center(child: Icon(game.icon, size: 48, color: Colors.white.withOpacity(.88)))),
          ))),
          Positioned(left: 9, top: 9, child: _pill(game.tag, Colors.white)),
          Positioned(right: 7, top: 7, child: GestureDetector(onTap: onFavorite, child: Container(
            padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black.withOpacity(.35), shape: BoxShape.circle),
            child: Icon(favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: favorite ? const Color(0xFFFF77A8) : Colors.white, size: 14),
          ))),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(10, 9, 10, 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(game.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text('${game.genre.toUpperCase()}  •  ${game.system}', style: const TextStyle(color: _muted, fontSize: 7, letterSpacing: .7)),
        ])),
      ]),
    ),
  );
}

class ArcadePlayer extends StatefulWidget {
  final ArcadeGame game;
  const ArcadePlayer({super.key, required this.game});
  @override
  State<ArcadePlayer> createState() => _ArcadePlayerState();
}
class _ArcadePlayerState extends State<ArcadePlayer> {
  Timer? timer;
  double playerY = 0;
  double velocity = 0;
  double obstacleX = 1.2;
  int score = 0;
  bool running = false;
  bool gameOver = false;

  @override
  void dispose() { timer?.cancel(); super.dispose(); }

  void start() {
    timer?.cancel();
    setState(() { playerY = 0; velocity = 0; obstacleX = 1.2; score = 0; gameOver = false; running = true; });
    timer = Timer.periodic(const Duration(milliseconds: 24), (_) {
      if (!mounted || !running) return;
      setState(() {
        velocity += .012;
        playerY += velocity;
        obstacleX -= .025;
        if (playerY > 0) { playerY = 0; velocity = 0; }
        if (obstacleX < -.2) { obstacleX = 1.2; score += 1; }
        if (obstacleX < -.02 && obstacleX > -.15 && playerY > -.12) {
          running = false; gameOver = true; timer?.cancel();
        }
      });
    });
  }

  void jump() {
    if (!running) { start(); return; }
    if (playerY == 0) velocity = -.19;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: _bg, title: Text(widget.game.title.toUpperCase(), style: const TextStyle(letterSpacing: 1.5, fontSize: 13, fontWeight: FontWeight.w900)), actions: [
      IconButton(onPressed: () => setState(() { running = false; timer?.cancel(); }), icon: const Icon(Icons.pause_rounded)),
    ]),
    body: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6), child: Row(children: [
        _pill('ORIGINAL ARCADE DEMO', _cyan), const Spacer(),
        Text('SCORE  ${score.toString().padLeft(4, '0')}', style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
      ])),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(16),
        child: ClipRRect(borderRadius: BorderRadius.circular(24), child: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF20184B), Color(0xFF10182E), Color(0xFF10101C)])),
          child: GestureDetector(
            onTap: jump,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: GridPainter())),
              Positioned(left: 18, top: 18, child: Text('HI  ${score.toString().padLeft(6, '0')}', style: const TextStyle(color: _cyan, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.4))),
              Positioned(left: 0, right: 0, bottom: 54, child: Container(height: 2, color: _cyan.withOpacity(.8))),
              Positioned(left: 38, bottom: 58 + (playerY * 170), child: const Icon(Icons.directions_run_rounded, size: 42, color: Color(0xFFFFD66B))),
              Positioned(right: MediaQuery.of(context).size.width * (1 - obstacleX).clamp(0.02, .9).toDouble(), bottom: 58, child: const Icon(Icons.bolt_rounded, size: 35, color: Color(0xFFFF78AA))),
              if (!running) Center(child: GlassActionButton(label: gameOver ? 'PLAY AGAIN' : 'START GAME', icon: Icons.play_arrow_rounded, onTap: start)),
              if (running) const Positioned(right: 18, bottom: 18, child: Text('TAP TO JUMP', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 2))),
              if (gameOver) Positioned(top: 70, left: 0, right: 0, child: Center(child: Text('GAME OVER', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, shadows: [Shadow(color: _purple, blurRadius: 18)])))),
            ]),
          ),
        )),
      )),
      Padding(padding: const EdgeInsets.fromLTRB(18, 4, 18, 20), child: Column(children: [
        const Text('GLASS ARCADE CONTROLLER', style: TextStyle(color: _muted, fontSize: 9, letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          _dpad(),
          Column(children: [
            _controllerButton('A', _cyan, jump),
            const SizedBox(height: 12),
            _controllerButton('B', const Color(0xFFFF80B4), jump),
          ]),
        ]),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _smallController('SELECT', () {}),
          const SizedBox(width: 18),
          _smallController('START', start),
        ]),
      ])),
    ])),
  );

  Widget _dpad() => SizedBox(width: 150, height: 150, child: Stack(alignment: Alignment.center, children: [
    Container(width: 142, height: 142, decoration: BoxDecoration(shape: BoxShape.circle, gradient: const LinearGradient(colors: [Color(0xFF303044), Color(0xFF11111D)]), border: Border.all(color: Colors.white.withOpacity(.18)), boxShadow: [const BoxShadow(color: Colors.black, blurRadius: 12, offset: Offset(0, 7)), BoxShadow(color: _cyan.withOpacity(.08), blurRadius: 18)])),
    Positioned(top: 9, child: _arrow(Icons.keyboard_arrow_up_rounded, () {})),
    Positioned(bottom: 9, child: _arrow(Icons.keyboard_arrow_down_rounded, () {})),
    Positioned(left: 9, child: _arrow(Icons.keyboard_arrow_left_rounded, () {})),
    Positioned(right: 9, child: _arrow(Icons.keyboard_arrow_right_rounded, () {})),
    Container(width: 35, height: 35, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(.06), border: Border.all(color: Colors.white.withOpacity(.12)))),
  ]));

  Widget _arrow(IconData icon, VoidCallback onTap) => _DepthButton(width: 38, height: 38, onTap: onTap, child: Icon(icon, size: 22, color: Colors.white));

  Widget _controllerButton(String label, Color color, VoidCallback action) => _DepthButton(
    width: 62, height: 62, onTap: action,
    child: Container(width: 48, height: 48, decoration: BoxDecoration(shape: BoxShape.circle,
      gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color.withOpacity(.48), const Color(0xFF171727)]),
      border: Border.all(color: color.withOpacity(.65), width: 1.2),
      boxShadow: [BoxShadow(color: color.withOpacity(.28), blurRadius: 15)]),
      child: Center(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18))),
    ),
  );

  Widget _smallController(String label, VoidCallback action) => _DepthButton(
    height: 30, onTap: action,
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(label, style: const TextStyle(fontSize: 8, letterSpacing: 1.3, fontWeight: FontWeight.bold, color: _muted))),
  );
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = const Color(0xFF9B63FF).withOpacity(.12)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 26) canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    for (double y = 0; y < size.height; y += 26) canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HeroPixelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    final cell = 9.0;
    final rows = [
      '....1111....','...122221...','...122221...','....3333....',
      '...444444...','..44544544..','..44544544..','....5555....',
      '...666666...','..66.66.66..','..66.66.66..','....77.7....',
      '...777.777..','..888...888.','..888...888.','...........'
    ];
    final colors = <String, Color>{'1': const Color(0xFFFFD66B), '2': const Color(0xFF5DE3F4), '3': const Color(0xFF4C3B9C), '4': const Color(0xFFFFC1A0), '5': const Color(0xFF2E2C58), '6': const Color(0xFFFF78AA), '7': const Color(0xFF5DE3F4), '8': const Color(0xFF28233E)};
    for (var y = 0; y < rows.length; y++) {
      for (var x = 0; x < rows[y].length; x++) {
        final c = colors[rows[y][x]];
        if (c != null) { p.color = c; canvas.drawRect(Rect.fromLTWH(10 + x * cell, 5 + y * cell, cell - 1, cell - 1), p); }
      }
    }
    p.color = _cyan.withOpacity(.22);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 62, p..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CardPixelPainter extends CustomPainter {
  final Color color;
  CardPixelPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(.09);
    for (int i = 0; i < 8; i++) {
      canvas.drawRect(Rect.fromLTWH((i * 31.0) % size.width, (i * 17.0) % size.height, 13, 13), p);
    }
    p.color = color.withOpacity(.2);
    canvas.drawCircle(Offset(size.width * .72, size.height * .25), 40, p);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
