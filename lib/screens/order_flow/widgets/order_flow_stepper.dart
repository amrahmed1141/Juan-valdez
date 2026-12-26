import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';

/// Clean horizontal progress stepper (completed ✓ · active filled · upcoming).
///
/// [currentStep] is 1-based. Steps before it render as completed, the current
/// one as active, and later ones as upcoming. Completed earlier steps are
/// tappable when [onStepTap] is provided.
class OrderFlowStepper extends StatelessWidget {
  const OrderFlowStepper({
    super.key,
    required this.currentStep,
    this.labels = defaultLabels,
    this.onStepTap,
    this.allowBackNavigation = true,
  });

  static const List<String> defaultLabels = [
    'Order',
    'Café',
    'Time',
    'Payment',
    'QR Code',
  ];

  final int currentStep;
  final List<String> labels;
  final ValueChanged<int>? onStepTap;
  final bool allowBackNavigation;

  static const double _circle = 32;
  static const Duration _dur = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < count; i++)
          Expanded(
            child: _StepColumn(
              index: i,
              count: count,
              currentStep: currentStep,
              label: labels[i],
              circleSize: _circle,
              duration: _dur,
              onTap: (allowBackNavigation &&
                      onStepTap != null &&
                      (i + 1) < currentStep)
                  ? () {
                      HapticFeedback.selectionClick();
                      onStepTap!(i + 1);
                    }
                  : null,
            ),
          ),
      ],
    );
  }
}

enum _StepState { completed, active, upcoming }

class _StepColumn extends StatelessWidget {
  const _StepColumn({
    required this.index,
    required this.count,
    required this.currentStep,
    required this.label,
    required this.circleSize,
    required this.duration,
    this.onTap,
  });

  final int index;
  final int count;
  final int currentStep;
  final String label;
  final double circleSize;
  final Duration duration;
  final VoidCallback? onTap;

  _StepState get _state {
    final step = index + 1;
    if (step < currentStep) return _StepState.completed;
    if (step == currentStep) return _StepState.active;
    return _StepState.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    final step = index + 1;

    // Left segment connects step-1 → step (filled once we reached this step).
    // Right segment connects step → step+1 (filled once we moved past it).
    final leftFilled = step <= currentStep;
    final rightFilled = step < currentStep;

    final labelColor = switch (state) {
      _StepState.active => AppColors.brandRed,
      _StepState.completed => AppColors.textPrimary,
      _StepState.upcoming => AppColors.textSecondary,
    };

    return Semantics(
      button: onTap != null,
      label: 'Step $step of $count: $label',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: circleSize + 6,
              child: Row(
                children: [
                  Expanded(
                    child: index == 0
                        ? const SizedBox.shrink()
                        : _Connector(filled: leftFilled, duration: duration),
                  ),
                  _StepCircle(
                    step: step,
                    state: state,
                    size: circleSize,
                    duration: duration,
                  ),
                  Expanded(
                    child: index == count - 1
                        ? const SizedBox.shrink()
                        : _Connector(filled: rightFilled, duration: duration),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            AnimatedDefaultTextStyle(
              duration: duration,
              curve: Curves.easeOutCubic,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: state == _StepState.active
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: labelColor,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  const _Connector({required this.filled, required this.duration});

  final bool filled;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: SizedBox(
          height: 2,
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: AppColors.progressTrack),
              AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: Alignment.centerLeft,
                child: AnimatedFractionallySizedBox(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  widthFactor: filled ? 1 : 0,
                  heightFactor: 1,
                  child: const ColoredBox(color: AppColors.brandRed),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.step,
    required this.state,
    required this.size,
    required this.duration,
  });

  final int step;
  final _StepState state;
  final double size;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final active = state == _StepState.active;
    final completed = state == _StepState.completed;

    final fill = active ? AppColors.brandRed : AppColors.white;
    final border = state == _StepState.upcoming
        ? AppColors.storyBorderInactive
        : AppColors.brandRed;

    return AnimatedScale(
      duration: duration,
      curve: Curves.easeOutBack,
      scale: active ? 1.08 : 1.0,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          border: Border.all(color: border, width: active ? 2 : 1.6),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.brandRed.withValues(alpha: 0.28),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const [],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: completed
                ? const Icon(
                    Icons.check_rounded,
                    key: ValueKey('check'),
                    size: 18,
                    color: AppColors.brandRed,
                  )
                : Text(
                    '$step',
                    key: ValueKey('num-$step'),
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color:
                          active ? AppColors.white : AppColors.textSecondary,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
