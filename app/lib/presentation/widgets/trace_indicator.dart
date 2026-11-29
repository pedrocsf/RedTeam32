import 'package:app/presentation/theme/app_colors.dart';
import 'package:app/presentation/theme/app_spacing.dart';
import 'package:flutter/material.dart';

enum TraceState { idle, scanning, connected }

class TraceIndicator extends StatefulWidget {
  final TraceState state;

  const TraceIndicator({super.key, required this.state});

  @override
  State<TraceIndicator> createState() => _TraceIndicatorState();
}

class _TraceIndicatorState extends State<TraceIndicator>
    with SingleTickerProviderStateMixin {
  static const Duration _travelDuration = Duration(milliseconds: 1400);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _travelDuration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(TraceIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final shouldTravel =
        widget.state == TraceState.scanning &&
        !MediaQuery.disableAnimationsOf(context);
    if (!shouldTravel) {
      _controller.reset();
      return;
    }
    if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: AppSpacing.traceHeight,
          width: double.infinity,
          child: CustomPaint(
            painter: _TracePainter(state: widget.state, progress: _controller),
          ),
        ),
      ),
    );
  }
}

class _TracePainter extends CustomPainter {
  static const double _strokeWidth = 1.6;
  static const double _nodeRadius = 4;
  static const double _edgeInset = 5;
  static const double _verticalInset = 10;
  static const double _centerGap = 8;
  static const double _firstBend = 0.26;
  static const double _secondBend = 0.66;
  static const double _dashLength = 3;
  static const double _dashGap = 6;

  final TraceState state;
  final Animation<double> progress;

  _TracePainter({required this.state, required this.progress})
    : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final top = _verticalInset;
    final bottom = size.height - _verticalInset;
    final jog = bottom - top;
    final start = Offset(_edgeInset, bottom);
    final center = Offset(size.width / 2, top);
    final end = Offset(size.width - _edgeInset, bottom);
    final isConnected = state == TraceState.connected;
    final endColor = isConnected ? AppColors.accent : AppColors.outline;

    final phonePath = Path()
      ..moveTo(start.dx + _nodeRadius, start.dy)
      ..lineTo(size.width * _firstBend, bottom)
      ..lineTo(size.width * _firstBend + jog, top)
      ..lineTo(center.dx - _nodeRadius, top);
    final devicePath = Path()
      ..moveTo(center.dx + (isConnected ? _nodeRadius : _centerGap), top)
      ..lineTo(size.width * _secondBend, top)
      ..lineTo(size.width * _secondBend + jog, bottom)
      ..lineTo(end.dx - _nodeRadius, bottom);

    canvas.drawPath(phonePath, _stroke(AppColors.accent));
    if (isConnected) {
      canvas.drawPath(devicePath, _stroke(endColor));
    } else {
      _drawDashed(canvas, devicePath, _stroke(endColor));
    }
    canvas.drawCircle(start, _nodeRadius, _stroke(AppColors.accent));
    canvas.drawCircle(center, _nodeRadius, Paint()..color = AppColors.accent);
    canvas.drawCircle(end, _nodeRadius, _stroke(endColor));

    if (state == TraceState.scanning) {
      final travelPath = Path()
        ..addPath(phonePath, Offset.zero)
        ..extendWithPath(devicePath, Offset.zero);
      final metric = travelPath.computeMetrics().first;
      final tangent = metric.getTangentForOffset(
        metric.length * progress.value,
      );
      if (tangent != null) {
        canvas.drawCircle(
          tangent.position,
          _nodeRadius,
          Paint()..color = AppColors.accent,
        );
      }
    }
  }

  Paint _stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = _strokeWidth
    ..strokeJoin = StrokeJoin.round;

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      for (
        var distance = 0.0;
        distance < metric.length;
        distance += _dashLength + _dashGap
      ) {
        canvas.drawPath(
          metric.extractPath(distance, distance + _dashLength),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_TracePainter oldDelegate) => oldDelegate.state != state;
}
