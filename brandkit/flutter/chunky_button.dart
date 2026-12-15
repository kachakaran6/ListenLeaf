// 3D "chunky" button. Copy to lib/core/widgets/chunky_button.dart
// Press = face travels down onto its solid edge. Subtle: 150ms ease-out.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/design_tokens.dart';
import '../theme/theme.dart';

enum ChunkyTone { primary, neutral }

class ChunkyButton extends StatefulWidget {
  const ChunkyButton({super.key, required this.label, this.icon, this.onPressed,
      this.tone = ChunkyTone.primary, this.expanded = true, this.haptic = false, this.semanticLabel});
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ChunkyTone tone;
  final bool expanded, haptic;
  final String? semanticLabel;
  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  static const double depth = 6;
  bool _down = false;
  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final t = ListenLeafTheme.of(context);
    final scheme = Theme.of(context).colorScheme;
    final primary = widget.tone == ChunkyTone.primary;
    final face = primary ? t.accent : scheme.surface;
    final edge = primary ? t.accentDeep : t.muted.withAlpha(110);
    final fg = primary ? t.onAccent : scheme.onSurface;
    final dim = _enabled ? 1.0 : 0.45;

    final content = Row(
      mainAxisSize: widget.expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[Icon(widget.icon, color: fg, size: 24), const SizedBox(width: 8)],
        Flexible(child: Text(widget.label, overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge!.copyWith(color: fg, fontSize: 17))),
      ],
    );

    return Semantics(
      button: true, enabled: _enabled, label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: Opacity(
        opacity: dim,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: _enabled ? (_) => setState(() => _down = true) : null,
          onTapCancel: () => setState(() => _down = false),
          onTapUp: _enabled ? (_) => setState(() => _down = false) : null,
          onTap: _enabled ? () {
            if (widget.haptic) HapticFeedback.lightImpact();
            widget.onPressed!();
          } : null,
          child: Padding(
            padding: const EdgeInsets.only(bottom: depth),
            child: AnimatedContainer(
              duration: LL.dFast, curve: LL.ease,
              transform: Matrix4.translationValues(0, _down ? depth : 0, 0),
              constraints: const BoxConstraints(minHeight: 56, minWidth: LL.minTap),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(LL.rButton),
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                    colors: [Color.lerp(face, Colors.white, primary ? .14 : 0)!, face]),
                border: primary ? null : Border.all(color: t.muted.withAlpha(70)),
                boxShadow: [BoxShadow(color: edge, offset: Offset(0, _down ? 0 : depth))],
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
