import 'package:flutter/material.dart';

class Skeleton extends StatefulWidget {
  final double height;
  final double width;
  final double cornerRadius;
  final bool switchColor;

  const Skeleton({
    super.key,
    this.height = 20,
    this.width = 200,
    this.cornerRadius = 4,
    this.switchColor = true,
  });

  @override
  State<Skeleton> createState() => _SkeletonState();
}

class _SkeletonState extends State<Skeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  Animation? gradientPosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    gradientPosition = Tween<double>(begin: -3, end: 10).animate(
      CurvedAnimation(parent: _controller!, curve: Curves.linear),
    )..addListener(() {
      setState(() {});
    });

    _controller?.repeat();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.outlineVariant;
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(widget.cornerRadius),
        gradient: LinearGradient(
          begin: Alignment(gradientPosition!.value, 0),
          end: const Alignment(-1, 0),
          colors: [
            widget.switchColor ? base.withValues(alpha: .55) : Colors.white.withValues(alpha: .2),
            widget.switchColor ? base.withValues(alpha: .95) : Colors.white.withValues(alpha: .3),
            widget.switchColor ? base.withValues(alpha: .55) : Colors.white.withValues(alpha: .5),
          ],
        ),
      ),
    );
  }
}
