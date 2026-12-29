import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/calculator_input.dart';
import '../../models/dose.dart';
import '../../models/vial.dart';
import '../../state/app_scope.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../tour/tour_samples.dart';
import '../../widgets/app_link.dart';
import '../../widgets/check_card.dart';
import '../../widgets/choice_pill.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/number_badge.dart';
import '../../widgets/number_field.dart';
import '../../widgets/screen_top_bar.dart';
import '../../widgets/segmented_toggle.dart';
import '../../widgets/step_flow.dart';
import '../../widgets/switch_card.dart';
import 'calculator_results.dart';

/// Connects the calculator to a protocol. Its dose then cannot be edited here,
/// because it was set from the clinician's schedule.
class CalculatorLink {
  const CalculatorLink({required this.name, this.usedMl});

  final String name;

  /// Volume already taken from the vial, when it is in use.
  final double? usedMl;
}

/// Pops with the confirmed [CalculatorInput], or null when closed.
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    this.initial = const CalculatorInput(),
    this.link,
    this.actionLabel = 'Use this calculation',
  });

  final CalculatorInput initial;
  final CalculatorLink? link;
  final String actionLabel;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late CalculatorInput _input = widget.initial;
  bool _confirmed = false;
  bool _showRemaining = false;

  static const _massUnits = [DoseUnit.mg, DoseUnit.mcg];

  /// Any change needs a new confirmation.
  void _update(CalculatorInput input) => setState(() {
    _input = input;
    _confirmed = false;
  });

  /// Doses left in the vial in use. Null once its values are changed.
  int? get _dosesLeft {
    final usedMl = widget.link?.usedMl;
    final result = _input.result;
    final unchanged =
        _input.powderMg == widget.initial.powderMg &&
        _input.waterMl == widget.initial.waterMl;
    if (usedMl == null || result == null || !unchanged) return null;
    return Vial.wholeDoses(_input.waterMl! - usedMl, result.volumeMl);
  }

  void _use() {
    if (_input.issue == null) {
      Navigator.of(context).pop(_input);
    } else {
      // Tour mode: shows a sample result first, then a second tap uses it.
      _update(TourSamples.calculator(_input));
    }
  }

  Widget _unitToggle(DoseUnit value, ValueChanged<DoseUnit> onChanged) =>
      SizedBox(
        width: 124,
        child: SegmentedToggle<DoseUnit>(
          options: _massUnits,
          labelOf: (unit) => unit.label,
          value: value,
          onChanged: onChanged,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final link = widget.link;
    final issue = _input.issue;
    final tour = AppScope.of(context).tourMode;
    final dosesLeft = _dosesLeft;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenTopBar(
                title: 'Precision calculator',
                subtitle: 'Reconstitution and syringe markings',
              ),
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: [
                      if (link != null)
                        _LinkBanner(
                          name: link.name,
                          onClear: () =>
                              _update(_input.withPowder(null).withWater(null)),
                        ),
                      _NumberedField(
                        number: 1,
                        label: 'Vial powder amount',
                        child: NumberField(
                          semanticLabel: 'Vial powder amount',
                          value: _input.powder,
                          onChanged: (v) => _update(_input.withPowder(v)),
                          trailing: _unitToggle(
                            _input.powderUnit,
                            (unit) => _update(_input.withPowderUnit(unit)),
                          ),
                        ),
                      ),
                      _NumberedField(
                        number: 2,
                        label: 'Bacteriostatic water added',
                        child: NumberField(
                          semanticLabel: 'Bacteriostatic water added',
                          value: _input.waterMl,
                          onChanged: (v) => _update(_input.withWater(v)),
                          suffix: 'mL',
                        ),
                      ),
                      _NumberedField(
                        number: 3,
                        label: link == null
                            ? 'Desired dose'
                            : 'Desired dose (from your protocol)',
                        child: NumberField(
                          semanticLabel: 'Desired dose',
                          value: _input.dose,
                          enabled: link == null,
                          onChanged: (v) => _update(_input.withDose(v)),
                          suffix: link == null ? null : _input.doseUnit.label,
                          trailing: link == null
                              ? _unitToggle(
                                  _input.doseUnit,
                                  (unit) => _update(_input.withDoseUnit(unit)),
                                )
                              : null,
                        ),
                      ),
                      _NumberedField(
                        number: 4,
                        label: 'Syringe size',
                        child: Row(
                          spacing: 6,
                          children: [
                            for (final size in SyringeSize.values)
                              Expanded(
                                child: ChoicePill(
                                  label: size.label,
                                  selected: size == _input.syringe,
                                  onTap: () =>
                                      _update(_input.withSyringe(size)),
                                ),
                              ),
                          ],
                        ),
                      ),
                      CalculatorResults(input: _input),
                      if (dosesLeft != null)
                        SwitchCard(
                          title: 'Remaining vial estimate',
                          description: _showRemaining
                              ? 'About $dosesLeft of '
                                    '${_input.result!.dosesPerVial} doses left'
                              : 'Show doses left after logged doses',
                          value: _showRemaining,
                          onChanged: (v) => setState(() => _showRemaining = v),
                        ),
                      const InfoBanner.calculationSupport(
                        tone: BannerTone.warning,
                      ),
                      if (issue == null)
                        CheckCard(
                          checked: _confirmed,
                          onChanged: (v) => setState(() => _confirmed = v),
                          child: Text(
                            'I have double-checked these values.',
                            style: AppText.cardBody.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              FlowFooter(
                label: widget.actionLabel,
                message: switch (issue) {
                  null when !_confirmed && !tour =>
                    'Confirm you double-checked the values',
                  String() when tour => 'Tour mode: tap to use sample values',
                  _ => null,
                },
                onPressed: tour || (issue == null && _confirmed) ? _use : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinkBanner extends StatelessWidget {
  const _LinkBanner({required this.name, required this.onClear});

  final String name;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 2, 10, 2),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.medication_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text('From: $name protocol', style: AppText.smallStrong),
          ),
          AppLink(label: 'Clear', style: AppText.smallStrong, onTap: onClear),
        ],
      ),
    );
  }
}

class _NumberedField extends StatelessWidget {
  const _NumberedField({
    required this.number,
    required this.label,
    required this.child,
  });

  final int number;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NumberBadge(number),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 7,
            children: [
              Text(
                label,
                style: AppText.smallStrong.copyWith(color: AppColors.ink),
              ),
              child,
            ],
          ),
        ),
      ],
    );
  }
}
