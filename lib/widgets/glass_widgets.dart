import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.10),
            Colors.white.withValues(alpha: 0.03),
          ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

class PillTag extends StatelessWidget {
  final String text;
  final Color color;

  const PillTag({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 8,
          letterSpacing: 1.1,
          color: color,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class TactileButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final double? width;
  final double? height;
  final bool isCircle;

  const TactileButton({
    super.key,
    required this.child,
    required this.onTap,
    this.width,
    this.height,
    this.isCircle = false,
  });

  @override
  State<TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<TactileButton> {
  bool _down = false;

  void _press() {
    setState(() => _down = true);
    HapticFeedback.lightImpact();
  }

  void _release() {
    setState(() => _down = false);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _press(),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => _release(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        width: widget.width,
        height: widget.height,
        transform: Matrix4.translationValues(0, _down ? 2.5 : 0, 0),
        decoration: BoxDecoration(
          shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: widget.isCircle ? null : BorderRadius.circular(14),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _down
                ? const [Color(0xFF282834), Color(0xFF14141C)]
                : const [Color(0xFF3E3E4D), Color(0xFF1A1A22)],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: _down ? 0.12 : 0.28),
          ),
          boxShadow: _down
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  )
                ]
              : [
                  const BoxShadow(
                    color: Color(0xFF06060A),
                    blurRadius: 0,
                    offset: Offset(0, 4),
                  ),
                  BoxShadow(
                    color: purpleColor.withValues(alpha: 0.15),
                    blurRadius: 12,
                  ),
                ],
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}

class HandheldController extends StatelessWidget {
  final VoidCallback onUp;
  final VoidCallback onDown;
  final VoidCallback onLeft;
  final VoidCallback onRight;
  final VoidCallback onA;
  final VoidCallback onB;
  final VoidCallback onStart;
  final VoidCallback onPause;

  const HandheldController({
    super.key,
    required this.onUp,
    required this.onDown,
    required this.onLeft,
    required this.onRight,
    required this.onA,
    required this.onB,
    required this.onStart,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      decoration: BoxDecoration(
        color: consoleColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TactileButton(
                width: 44,
                height: 44,
                isCircle: true,
                onTap: onPause,
                child: const Icon(Icons.stop_rounded, color: Colors.white, size: 22),
              ),
              const Text(
                'RETROVERSE HANDHELD',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 2.2,
                  color: mutedColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TactileButton(
                width: 44,
                height: 44,
                isCircle: true,
                onTap: onStart,
                child: const Icon(Icons.play_arrow_rounded, color: cyanColor, size: 26),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _dialPad(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      top: 8,
                      child: _dBtn(Icons.arrow_drop_up_rounded, onUp),
                    ),
                    Positioned(
                      bottom: 8,
                      child: _dBtn(Icons.arrow_drop_down_rounded, onDown),
                    ),
                    Positioned(
                      left: 8,
                      child: _dBtn(Icons.arrow_left_rounded, onLeft),
                    ),
                    Positioned(
                      right: 8,
                      child: _dBtn(Icons.arrow_right_rounded, onRight),
                    ),
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),
              ),
              _dialPad(
                child: Stack(
                  children: [
                    Positioned(
                      right: 16,
                      top: 22,
                      child: _actionBtn('A', cyanColor, onA),
                    ),
                    Positioned(
                      left: 16,
                      bottom: 22,
                      child: _actionBtn('B', pinkColor, onB),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _dialPad({required Widget child}) {
    return Container(
      width: 148,
      height: 148,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF14141B),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _dBtn(IconData icon, VoidCallback onTap) {
    return TactileButton(
      width: 44,
      height: 44,
      isCircle: true,
      onTap: onTap,
      child: Icon(icon, color: Colors.white, size: 30),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) {
    return TactileButton(
      width: 56,
      height: 56,
      isCircle: true,
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
