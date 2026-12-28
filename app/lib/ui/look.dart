import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Red lacquer on white.
abstract final class Look {
  static const red = Color(0xFF8F1D28);
  static const ink = Color(0xFF241A1B);
  static const muted = Color(0xFF75686A);
  static const line = Color(0xFFECE4E4);
  static const blush = Color(0xFFF7DFDE); // quiet text on red
  static const mark = Color(0xFFF6C9A8); // to-do marks on red

  static const side = 28.0;
  static const digits = [FontFeature.tabularFigures()];

  static const title = TextStyle(letterSpacing: 0, fontFamily: 'Mincho', fontWeight: FontWeight.w600, fontSize: 31, height: 1.35, color: ink);
  static const body = TextStyle(letterSpacing: 0, fontFamily: 'Zen', fontSize: 16.5, height: 1.85, color: ink);
  static const row = TextStyle(letterSpacing: 0, fontFamily: 'Zen', fontSize: 15.5, height: 1.6, color: ink);
  static const small = TextStyle(letterSpacing: 0, fontFamily: 'Zen', fontSize: 14, height: 1.55, color: muted);
  static const time = TextStyle(letterSpacing: 0, fontFamily: 'Zen', fontSize: 14, height: 1.75, color: red, fontWeight: FontWeight.w500, fontFeatures: digits);

  /// The page runs behind the system bars.
  static SystemUiOverlayStyle bars({required bool onRed}) {
    final icons = onRed ? Brightness.light : Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: icons,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: icons,
      systemNavigationBarContrastEnforced: false,
    );
  }

  /// Room for a time such as 1:09, or 1:02:09 in a meeting of an hour or more.
  static double timeWidth(BuildContext c, double seconds) => 8 + MediaQuery.textScalerOf(c).scale(seconds < 3600 ? 48 : 60);

  static final theme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Zen',
    scaffoldBackgroundColor: Colors.white,
    colorScheme: const ColorScheme.light(primary: red, onPrimary: Colors.white, surface: Colors.white, onSurface: ink, error: red),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: red, selectionColor: Color(0x338F1D28), selectionHandleColor: red),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );
}

/// Anything you can tap. It dims and settles slightly under the finger.
class Press extends StatefulWidget {
  const Press({super.key, required this.onTap, required this.child, this.onHold, this.label, this.on});
  final VoidCallback? onTap, onHold;
  final Widget child;
  final String? label;
  final bool? on; // for things that are ticked or not

  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  void _set(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    checked: widget.on,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    onLongPress: widget.onHold,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap,
      onLongPress: widget.onHold,
      child: AnimatedOpacity(
        opacity: _down ? .55 : 1,
        duration: Duration(milliseconds: _down ? 60 : 220),
        child: widget.child,
      ),
    ),
  );
}

class WideButton extends StatelessWidget {
  const WideButton(this.text, {super.key, required this.onTap, this.filled = true});
  final String text;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 66),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? Look.red : Colors.white,
        borderRadius: BorderRadius.circular(26),
        border: filled ? null : Border.all(color: Look.red, width: 1.5),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(letterSpacing: 0, fontSize: 17.5, fontWeight: FontWeight.w700, color: filled ? Colors.white : Look.red),
      ),
    ),
  );
}

class IconPress extends StatelessWidget {
  const IconPress(this.icon, this.label, {super.key, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    label: label,
    child: SizedBox.square(dimension: 48, child: Icon(icon, size: 23, color: Look.ink)),
  );
}

class ThinBar extends StatelessWidget {
  const ThinBar(this.share, {super.key});
  final double share;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(end: share.clamp(0, 1)),
    duration: const Duration(milliseconds: 300),
    builder: (_, v, _) => Semantics(
      value: '${(v * 100).round()}%',
      child: Container(
        height: 4,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(color: Look.line, borderRadius: BorderRadius.circular(2)),
        child: FractionallySizedBox(
          widthFactor: v,
          child: Container(
            decoration: BoxDecoration(color: Look.red, borderRadius: BorderRadius.circular(2)),
          ),
        ),
      ),
    ),
  );
}
