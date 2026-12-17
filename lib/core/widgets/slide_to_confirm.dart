import 'package:flutter/material.dart';

import '../theme/app_theme_extension.dart';

/// A pill you slide to confirm, so a pocket tap can't check someone in or out.
///
/// Screen readers get a plain button: activating it confirms straight away.
/// A tap on the track only nudges the knob to show it must be slid.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.onConfirmed,
    this.loading = false,
    this.loadingLabel,
    this.height = 60,
  });

  final String label;
  final IconData icon;
  final Color color;

  /// Null disables the control.
  final VoidCallback? onConfirmed;
  final bool loading;
  final String? loadingLabel;
  final double height;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> with SingleTickerProviderStateMixin {
  static const _threshold = 0.82;
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  double _drag = 0; // 0..1
  double _settleFrom = 0;
  double _settleTo = 0;

  bool get _enabled => widget.onConfirmed != null && !widget.loading;

  @override
  void initState() {
    super.initState();
    _settle.addListener(() {
      final t = Curves.easeOutCubic.transform(_settle.value);
      setState(() => _drag = _settleFrom + (_settleTo - _settleFrom) * t);
    });
  }

  @override
  void didUpdateWidget(SlideToConfirm old) {
    super.didUpdateWidget(old);
    if (!_enabled && _drag != 0 && !_settle.isAnimating) _animateTo(0);
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _animateTo(double target, {VoidCallback? then}) {
    _settleFrom = _drag;
    _settleTo = target;
    _settle.forward(from: 0).whenComplete(() => then?.call());
  }

  void _nudge() {
    if (!_enabled || _settle.isAnimating) return;
    _animateTo(0.18, then: () {
      if (mounted) _animateTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final enabled = _enabled;
    final trackColor = enabled || widget.loading ? widget.color : colors.muted;
    final onColor = ThemeData.estimateBrightnessForColor(widget.color) == Brightness.dark
        ? Colors.white
        : const Color(0xFF0F172A);
    final fg = enabled || widget.loading ? onColor : colors.textSecondary;
    final knobSize = widget.height - 10;
    final text = widget.loading ? (widget.loadingLabel ?? widget.label) : widget.label;

    return Semantics(
      button: true,
      enabled: enabled,
      label: text,
      onTap: enabled ? widget.onConfirmed : null,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final travel = (constraints.maxWidth - knobSize - 10).clamp(1.0, double.infinity);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _nudge,
            onHorizontalDragUpdate: enabled
                ? (d) {
                    _settle.stop();
                    setState(() => _drag = (_drag + d.delta.dx / travel).clamp(0.0, 1.0));
                  }
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    if (_drag >= _threshold) {
                      _animateTo(1, then: () {
                        if (_drag >= _threshold) widget.onConfirmed?.call();
                        if (mounted) _animateTo(0);
                      });
                    } else {
                      _animateTo(0);
                    }
                  }
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: widget.height,
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.only(left: knobSize + 18, right: 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: Opacity(
                              opacity: (1 - _drag * 1.4).clamp(0.0, 1.0),
                              child: Text(
                                text,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: fg, fontSize: 16, fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                          if (enabled)
                            Opacity(
                              opacity: (1 - _drag * 2).clamp(0.0, 1.0),
                              child: Icon(Icons.keyboard_double_arrow_right_rounded, color: fg.withValues(alpha: 0.7)),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 5 + _drag * travel,
                    child: Container(
                      width: knobSize,
                      height: knobSize,
                      decoration: BoxDecoration(
                        color: enabled || widget.loading ? Colors.white : colors.surface,
                        shape: BoxShape.circle,
                        boxShadow: enabled
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 8, offset: const Offset(0, 2))]
                            : null,
                      ),
                      alignment: Alignment.center,
                      child: widget.loading
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: widget.color),
                            )
                          : Icon(widget.icon, color: enabled ? widget.color : colors.textSecondary, size: 24),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
