import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_button.dart';
import 'screen_heading.dart';
import 'square_icon_button.dart';
import 'step_header.dart';

/// One page of a [StepFlow].
class FlowStep {
  const FlowStep({
    required this.body,
    this.number,
    this.heading,
    this.issue,
    this.note,
    this.buttonLabel = 'Continue',
  });

  /// Number shown to the user. Two pages can share one. Null for an
  /// introduction, which shows no progress.
  final int? number;
  final ScreenHeading? heading;
  final Widget body;

  /// Why the user cannot continue yet, or null when they can.
  final String? issue;

  /// Shown above the button when there is no issue.
  final String? note;

  /// Null hides the button, for pages with their own actions.
  final String? buttonLabel;
}

/// Layout shared by every multi-step form. It knows nothing about the content:
/// the owner supplies the steps and reacts to [onBack] and [onContinue].
class StepFlow extends StatelessWidget {
  const StepFlow({
    super.key,
    required this.steps,
    required this.index,
    required this.onBack,
    required this.onContinue,
    this.segmented = false,
    this.canLeave = true,
    this.skipHint,
  });

  final List<FlowStep> steps;
  final int index;
  final VoidCallback onBack;
  final VoidCallback onContinue;

  /// Separate bars instead of one continuous bar.
  final bool segmented;

  /// Whether the system back gesture may close the first page directly.
  final bool canLeave;

  /// When set, incomplete steps can be continued and this explains why. The
  /// owner must then supply the missing answers.
  final String? skipHint;

  @override
  Widget build(BuildContext context) {
    final step = steps[index];
    final total = steps.last.number!;
    final counted = steps.where((step) => step.number != null).toList();
    return PopScope(
      canPop: index == 0 && canLeave,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                  child: switch (step.number) {
                    null => Align(
                      alignment: Alignment.centerLeft,
                      child: SquareIconButton(
                        icon: Icons.chevron_left_rounded,
                        tooltip: 'Back',
                        onPressed: onBack,
                      ),
                    ),
                    final number => StepHeader(
                      label: '$number of $total',
                      indicator: segmented
                          ? SegmentedProgress(done: number, total: total)
                          : ContinuousProgress(
                              value:
                                  (counted.indexOf(step) + 1) / counted.length,
                            ),
                      onBack: onBack,
                    ),
                  },
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    // The default layout centers short pages vertically.
                    layoutBuilder: (current, previous) => Stack(
                      fit: StackFit.expand,
                      children: [...previous, ?current],
                    ),
                    child: SingleChildScrollView(
                      key: ValueKey(index),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (step.heading case final heading?) ...[
                            heading,
                            const SizedBox(height: 26),
                          ],
                          step.body,
                        ],
                      ),
                    ),
                  ),
                ),
                if (step.buttonLabel case final label?)
                  FlowFooter(
                    message: step.issue == null
                        ? step.note
                        : skipHint ?? step.issue,
                    label: label,
                    onPressed: step.issue == null || skipHint != null
                        ? onContinue
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Main action pinned to the bottom, with a short hint above it.
class FlowFooter extends StatelessWidget {
  const FlowFooter({
    super.key,
    required this.label,
    required this.onPressed,
    this.message,
    this.isError = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message case final message?) ...[
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.small.copyWith(
                color: isError ? AppColors.danger : AppColors.muted,
              ),
            ),
            const SizedBox(height: 8),
          ],
          AppButton(label: label, elevated: true, onPressed: onPressed),
        ],
      ),
    );
  }
}

/// A form in a bottom sheet, with its main action always in view. The button
/// can always be pressed and explains what is still missing.
class FormSheet extends StatefulWidget {
  const FormSheet({
    super.key,
    required this.child,
    required this.label,
    required this.onSubmit,
    required this.issue,
  });

  final Widget child;
  final String label;
  final VoidCallback onSubmit;
  final String? issue;

  @override
  State<FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<FormSheet> {
  bool _tried = false;

  void _submit() {
    FocusScope.of(context).unfocus();
    if (widget.issue == null) return widget.onSubmit();
    setState(() => _tried = true);
  }

  @override
  Widget build(BuildContext context) {
    final issue = _tried ? widget.issue : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 12),
            child: widget.child,
          ),
        ),
        FlowFooter(
          label: widget.label,
          message: issue,
          isError: issue != null,
          onPressed: _submit,
        ),
      ],
    );
  }
}
