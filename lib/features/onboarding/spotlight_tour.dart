import 'package:flutter/material.dart';

import '../../app/app_copy.dart';
import '../../app/app_theme.dart';

class SpotlightStep {
  const SpotlightStep({
    required this.targetKey,
    required this.titleKey,
    required this.bodyKey,
    this.onBeforeStep,
    this.onAfterStep,
  });

  final GlobalKey targetKey;
  final String titleKey;
  final String bodyKey;
  final Future<void> Function()? onBeforeStep;
  final Future<void> Function()? onAfterStep;
}

class SpotlightTourOverlay extends StatefulWidget {
  const SpotlightTourOverlay({
    required this.steps,
    required this.copy,
    required this.onComplete,
    super.key,
  });

  final List<SpotlightStep> steps;
  final AppCopy copy;
  final VoidCallback onComplete;

  @override
  State<SpotlightTourOverlay> createState() => _SpotlightTourOverlayState();
}

class _SpotlightTourOverlayState extends State<SpotlightTourOverlay> {
  int _currentStepIndex = 0;
  bool _isTransitioning = false;

  SpotlightStep get _currentStep => widget.steps[_currentStepIndex];

  @override
  void initState() {
    super.initState();
    _initStep();
  }

  Future<void> _initStep() async {
    final step = _currentStep;
    if (step.onBeforeStep != null) {
      setState(() => _isTransitioning = true);
      await step.onBeforeStep!();
      if (mounted) {
        setState(() => _isTransitioning = false);
      }
    }
  }

  Future<void> _next() async {
    if (_isTransitioning) return;
    final step = _currentStep;
    if (step.onAfterStep != null) {
      setState(() => _isTransitioning = true);
      await step.onAfterStep!();
    }

    if (!mounted) return;
    if (_currentStepIndex < widget.steps.length - 1) {
      setState(() {
        _currentStepIndex++;
        _isTransitioning = false;
      });
      await _initStep();
    } else {
      widget.onComplete();
    }
  }

  Future<void> _back() async {
    if (_isTransitioning || _currentStepIndex == 0) return;
    final step = _currentStep;
    if (step.onAfterStep != null) {
      setState(() => _isTransitioning = true);
      await step.onAfterStep!();
    }

    if (!mounted) return;
    setState(() {
      _currentStepIndex--;
      _isTransitioning = false;
    });
    await _initStep();
  }

  Rect? _getTargetRect() {
    final key = _currentStep.targetKey;
    final context = key.currentContext;
    if (context == null) return null;
    final renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) return null;
    final offset = renderBox.localToGlobal(Offset.zero);
    return offset & renderBox.size;
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final targetRect = _getTargetRect();
    final media = MediaQuery.of(context);

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          // 1. Semi-transparent backdrop with spotlight cutout
          CustomPaint(
            size: Size.infinite,
            painter: _SpotlightPainter(targetRect: targetRect),
          ),

          // 2. Tap backdrop to dismiss/advance
          Positioned.fill(
            child: GestureDetector(
              onTap: _next,
              behavior: HitTestBehavior.translucent,
              child: const SizedBox.expand(),
            ),
          ),

          // 3. Floating Speech Bubble Tooltip Card
          if (!_isTransitioning)
            _buildTooltipCard(context, copy, targetRect, media),
        ],
      ),
    );
  }

  Widget _buildTooltipCard(
    BuildContext context,
    AppCopy copy,
    Rect? targetRect,
    MediaQueryData media,
  ) {
    final textTheme = Theme.of(context).textTheme;
    final isLast = _currentStepIndex == widget.steps.length - 1;

    // Position tooltip above or below target rect depending on vertical space
    double? top;
    double? bottom;
    if (targetRect != null) {
      if (targetRect.center.dy < media.size.height * 0.55) {
        top = targetRect.bottom + 16;
      } else {
        bottom = media.size.height - targetRect.top + 16;
      }
    } else {
      top = media.size.height * 0.3;
    }

    final stepLabel = copy
        .get('tour_step')
        .replaceAll('{current}', '${_currentStepIndex + 1}')
        .replaceAll('{total}', '${widget.steps.length}');

    return Positioned(
      top: top,
      bottom: bottom,
      left: 16,
      right: 16,
      child: Align(
        alignment: Alignment.center,
        child: Container(
          key: const Key('spotlight-tooltip-card'),
          constraints: const BoxConstraints(maxWidth: 380),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.accent, width: 2),
            boxShadow: const [
              BoxShadow(
                color: AppColors.surfaceUnder,
                offset: Offset(0, 6),
                blurRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      stepLabel,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('tour-skip'),
                    onPressed: widget.onComplete,
                    child: Text(
                      copy.get('skip'),
                      style: const TextStyle(
                        color: AppColors.mutedInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                copy.get(_currentStep.titleKey),
                style: textTheme.titleMedium?.copyWith(
                  color: AppColors.inkStrong,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                copy.get(_currentStep.bodyKey),
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.ink,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  if (_currentStepIndex > 0)
                    OutlinedButton(
                      key: const Key('tour-back'),
                      onPressed: _back,
                      child: Text(copy.get('back')),
                    )
                  else
                    const SizedBox.shrink(),
                  const Spacer(),
                  FilledButton(
                    key: const Key('tour-next'),
                    onPressed: _next,
                    child: Text(
                      copy.get(isLast ? 'tour_got_it' : 'next'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  _SpotlightPainter({required this.targetRect});

  final Rect? targetRect;

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = const Color(0xB3000000);
    final screenPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    if (targetRect == null) {
      canvas.drawPath(screenPath, backgroundPaint);
      return;
    }

    final paddedRect = targetRect!.inflate(8);
    final targetPath = Path()
      ..addRRect(RRect.fromRectAndRadius(paddedRect, const Radius.circular(16)));

    final combinedPath = Path.combine(
      PathOperation.difference,
      screenPath,
      targetPath,
    );

    canvas.drawPath(combinedPath, backgroundPaint);

    // Draw glowing gold outline around spotlight target
    final borderPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(paddedRect, const Radius.circular(16)),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect;
  }
}
