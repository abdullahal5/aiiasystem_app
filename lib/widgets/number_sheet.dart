import 'package:flutter/material.dart';

import '../utils/numbers.dart';
import 'app_button.dart';
import 'app_sheet.dart';
import 'app_text_field.dart';
import 'field_card.dart';

/// Lets the user type a number between [min] and [max].
Future<double?> showNumberSheet(
  BuildContext context, {
  required String title,
  required String unit,
  required String initial,
  required double min,
  required double max,
}) {
  return showAppSheet<double>(
    context,
    title: title,
    builder: (_) =>
        _NumberForm(unit: unit, initial: initial, min: min, max: max),
  );
}

class _NumberForm extends StatefulWidget {
  const _NumberForm({
    required this.unit,
    required this.initial,
    required this.min,
    required this.max,
  });

  final String unit;
  final String initial;
  final double min;
  final double max;

  @override
  State<_NumberForm> createState() => _NumberFormState();
}

class _NumberFormState extends State<_NumberForm> {
  final _formKey = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );

  double? get _value => parseNumber(_text.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  String? _validate(String? _) {
    final value = _value;
    if (value != null && value >= widget.min && value <= widget.max) {
      return null;
    }
    return 'Enter a number from ${widget.min.ceil()} to ${widget.max.floor()}';
  }

  void _save() {
    if (_formKey.currentState!.validate()) Navigator.of(context).pop(_value);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              label: widget.unit,
              hint: '0.0',
              variant: FieldVariant.strong,
              controller: _text,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.done,
              validator: _validate,
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Save', showArrow: false, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
