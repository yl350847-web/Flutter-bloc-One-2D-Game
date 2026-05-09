import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/assets/game_assets.dart';

class SciFiPanel extends StatelessWidget {
  const SciFiPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 22,
    this.opacity = 0.78,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xA6121D2B),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: const Color(0x553A607B)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Opacity(
                  opacity: opacity,
                  child: Image.asset(
                    GameAssets.panelGlass,
                    fit: BoxFit.fill,
                    filterQuality: FilterQuality.none,
                  ),
                ),
              ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SciFiButtonFrame extends StatelessWidget {
  const SciFiButtonFrame({
    super.key,
    required this.child,
    this.highlighted = false,
  });

  final Widget child;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: highlighted
                ? const Color(0x3369D2E7)
                : const Color(0x22000000),
            blurRadius: highlighted ? 20 : 10,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                  highlighted
                      ? const Color(0xCC77E0F0)
                      : const Color(0x998FA2B5),
                  BlendMode.modulate,
                ),
                child: Image.asset(
                  GameAssets.buttonRectangle,
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
