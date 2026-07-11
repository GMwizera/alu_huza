import 'package:flutter/material.dart';
import 'package:huza/theme.dart';

class HeroGradientCard extends StatelessWidget {
  const HeroGradientCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 26, 24, 26),
    this.borderRadius = 32,
    this.showBlobs = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool showBlobs;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.primaryGradient,
                ),
              ),
            ),
          ),
          if (showBlobs) ...[
            Positioned(
              right: -30,
              top: -30,
              child: _blob(size: 140, color: Colors.white.withValues(alpha: 0.10)),
            ),
            Positioned(
              right: 40,
              bottom: -40,
              child: _blob(size: 100, color: Colors.white.withValues(alpha: 0.08)),
            ),
          ],
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }

  Widget _blob({required double size, required Color color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
