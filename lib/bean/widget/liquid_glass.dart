import 'dart:ui';

import 'package:flutter/material.dart';

/// Shared metrics for the simulated Liquid Glass surfaces.
class LiquidGlassTokens {
  static const double blurSigma = 28;
  static const double playerBlurSigma = 18;
  static const BorderRadius capsule = BorderRadius.all(Radius.circular(32));
  static const BorderRadius bar = BorderRadius.all(Radius.circular(24));
  static const BorderRadius card = BorderRadius.all(Radius.circular(20));
  static const Duration hoverDuration = Duration(milliseconds: 180);
}

enum LiquidGlassTone {
  /// Follows the current [ColorScheme] for page chrome.
  adaptive,

  /// Dark translucent chrome for overlays sitting on video.
  player,
}

/// A single frosted layer. Do not nest another [LiquidGlass] inside [child];
/// stacked [BackdropFilter]s are expensive and muddy the material.
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = LiquidGlassTokens.capsule,
    this.padding,
    this.tone = LiquidGlassTone.adaptive,
    this.enableBlur = true,
    this.blurSigma,
    this.showShadow = true,
    this.clipBehavior = Clip.antiAlias,
  });

  const LiquidGlass.player({
    super.key,
    required this.child,
    this.borderRadius = LiquidGlassTokens.capsule,
    this.padding,
    this.blurSigma,
    this.showShadow = true,
    this.clipBehavior = Clip.antiAlias,
  })  : tone = LiquidGlassTone.player,
        // BackdropFilter over video output can abort Impeller on some
        // Android devices. See player_adjustment_hud.dart and
        // flutter/flutter#185506.
        enableBlur = false;

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final LiquidGlassTone tone;
  final bool enableBlur;
  final double? blurSigma;
  final bool showShadow;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colors = Theme.of(context).colorScheme;
    final isPlayer = tone == LiquidGlassTone.player;
    final isDark = isPlayer || brightness == Brightness.dark;

    final fill = isPlayer
        ? Colors.black.withValues(alpha: 0.42)
        : (isDark
            ? colors.surface.withValues(alpha: 0.52)
            : Colors.white.withValues(alpha: 0.62));
    final border = isPlayer
        ? Colors.white.withValues(alpha: 0.22)
        : (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.72));
    final highlight = isPlayer
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: isDark ? 0.08 : 0.38);
    final shadow = isPlayer
        ? Colors.black.withValues(alpha: 0.38)
        : Colors.black.withValues(alpha: isDark ? 0.32 : 0.10);
    final sigma = blurSigma ??
        (isPlayer
            ? LiquidGlassTokens.playerBlurSigma
            : LiquidGlassTokens.blurSigma);

    Widget content = padding == null ? child : Padding(padding: padding!, child: child);

    content = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(highlight, fill),
            fill,
          ],
        ),
        border: Border.all(color: border, width: 0.8),
      ),
      child: content,
    );

    if (enableBlur) {
      content = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: content,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: shadow,
                  blurRadius: isPlayer ? 28 : 24,
                  offset: const Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        clipBehavior: clipBehavior,
        child: Material(
          type: MaterialType.transparency,
          child: content,
        ),
      ),
    );
  }
}

/// Subtle desktop hover scale used by poster grids.
class PosterHover extends StatefulWidget {
  const PosterHover({
    super.key,
    required this.child,
    this.scale = 1.035,
  });

  final Widget child;
  final double scale;

  @override
  State<PosterHover> createState() => _PosterHoverState();
}

class _PosterHoverState extends State<PosterHover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? widget.scale : 1,
        duration: LiquidGlassTokens.hoverDuration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
