import 'dart:ui';

import 'package:flutter/material.dart';

/// A frosted, translucent card matching the PeraGo dark "glassmorphism"
/// mockups: blurred backdrop, subtle gradient, hairline border with a
/// brighter top edge.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.onTap,
    this.borderRadius,
    this.blurSigma = 16,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(12);
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final topColor = isDark ? const Color(0xFF161D19) : scheme.surfaceContainerHighest;
    final bottomColor = isDark ? const Color(0xFF0E1511) : scheme.surface;
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                topColor.withValues(alpha: isDark ? 0.7 : 0.9),
                bottomColor.withValues(alpha: isDark ? 0.82 : 0.95),
              ],
            ),
            borderRadius: radius,
            border: Border.all(color: borderColor),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

/// The pale-green translucent bubble used for Tarsi's insight messages.
class MascotBubble extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;

  const MascotBubble({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: primary.withValues(alpha: 0.1),
        border: Border.all(color: primary.withValues(alpha: 0.2)),
      ),
      child: child,
    );
  }
}

class MascotAvatar extends StatelessWidget {
  final double size;
  const MascotAvatar({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: scheme.surfaceContainerHigh,
        border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
      ),
      child: Icon(Icons.pets_rounded, color: scheme.primary, size: size * 0.5),
    );
  }
}

/// Pill-shaped primary call-to-action button with the Trust Blue ->
/// Success Green gradient used for "Save", "Add Account", "Start Lesson".
class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool expand;

  const GradientButton({super.key, required this.label, this.icon, this.onPressed, this.expand = false});

  @override
  Widget build(BuildContext context) {
    final child = Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: const LinearGradient(colors: [Color(0xFF0566D9), Color(0xFF10B981)]),
        boxShadow: [BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.25), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
          Text(label, style: const TextStyle(fontFamily: 'Inter', fontWeight: FontWeight.w600, fontSize: 16, color: Colors.white)),
        ],
      ),
    );
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onPressed,
        child: child,
      ),
    );
  }
}

/// A glass pill segmented control, matching the Month/Quarter/Year/Custom
/// and Expense/Income/Transfer toggles in the mockups.
class GlassSegmented<T> extends StatelessWidget {
  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  const GlassSegmented({super.key, required this.values, required this.labels, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GlassCard(
      padding: const EdgeInsets.all(4),
      borderRadius: BorderRadius.circular(14),
      blurSigma: 20,
      child: Row(
        children: List.generate(values.length, (i) {
          final isSel = values[i] == selected;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(values[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSel ? scheme.surfaceBright : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: isSel ? scheme.onSurface : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Circular icon badge with a translucent tint, used for category/account
/// icons throughout the glass UI.
class GlassIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;

  const GlassIconBadge({super.key, required this.icon, required this.color, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.18)),
      child: Icon(icon, color: color, size: size * 0.5),
    );
  }
}
