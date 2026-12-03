import 'package:flutter/material.dart';

class TouchRippleOverlay extends StatefulWidget {
  const TouchRippleOverlay({required this.child, super.key});

  final Widget child;

  @override
  State<TouchRippleOverlay> createState() => _TouchRippleOverlayState();
}

class _TouchRippleOverlayState extends State<TouchRippleOverlay> {
  final List<_TouchRipple> _ripples = [];
  int _nextId = 0;

  void _addRipple(Offset position) {
    final id = _nextId++;
    setState(() {
      _ripples.add(_TouchRipple(id: id, position: position));
      if (_ripples.length > 6) _ripples.removeAt(0);
    });
  }

  void _removeRipple(int id) {
    if (!mounted) return;
    setState(() => _ripples.removeWhere((ripple) => ripple.id == id));
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        final box = context.findRenderObject();
        final position = box is RenderBox && box.hasSize
            ? box.globalToLocal(event.position)
            : event.position;
        _addRipple(position);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          for (final ripple in _ripples)
            Positioned.fill(
              child: IgnorePointer(
                child: _RipplePainter(
                  key: ValueKey<int>(ripple.id),
                  position: ripple.position,
                  onComplete: () => _removeRipple(ripple.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TouchRipple {
  const _TouchRipple({required this.id, required this.position});

  final int id;
  final Offset position;
}

class _RipplePainter extends StatefulWidget {
  const _RipplePainter({
    required this.position,
    required this.onComplete,
    super.key,
  });

  final Offset position;
  final VoidCallback onComplete;

  @override
  State<_RipplePainter> createState() => _RipplePainterState();
}

class _RipplePainterState extends State<_RipplePainter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    )..addStatusListener(_handleStatus);
    _controller.forward();
  }

  void _handleStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) widget.onComplete();
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_handleStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomPaint(
        painter: _PinkRipplePainter(
          position: widget.position,
          progress: Curves.easeOutCubic.transform(_controller.value),
        ),
      ),
    );
  }
}

class _PinkRipplePainter extends CustomPainter {
  const _PinkRipplePainter({required this.position, required this.progress});

  final Offset position;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final maxRadius = size.longestSide * 0.58;
    final radius = maxRadius * progress;
    final opacity = (1 - progress) * 0.16;
    final fill = Paint()
      ..color = const Color(0xFFFFB6C1).withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = const Color(0xFFFFB6C1).withValues(alpha: opacity * 1.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    canvas
      ..drawCircle(position, radius, fill)
      ..drawCircle(position, radius, stroke);
  }

  @override
  bool shouldRepaint(_PinkRipplePainter oldDelegate) =>
      oldDelegate.position != position || oldDelegate.progress != progress;
}
