import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Row of boxes for a numeric code. One hidden field holds the text, so paste,
/// delete and SMS or email autofill work as usual.
class CodeInput extends StatefulWidget {
  const CodeInput({
    super.key,
    required this.controller,
    this.length = 4,
    this.hasError = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final int length;
  final bool hasError;
  final VoidCallback? onSubmitted;

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 64,
      child: Stack(
        children: [
          ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.controller, _focus]),
              builder: (_, _) => Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 16,
                children: [for (var i = 0; i < widget.length; i++) _box(i)],
              ),
            ),
          ),
          Positioned.fill(
            child: Semantics(
              label: 'Verification code',
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                autofocus: true,
                expands: true,
                maxLines: null,
                showCursor: false,
                enableInteractiveSelection: false,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                style: const TextStyle(color: Colors.transparent),
                decoration: const InputDecoration(border: InputBorder.none),
                onSubmitted: (_) => widget.onSubmitted?.call(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(int index) {
    final text = widget.controller.text;
    final isActive = _focus.hasFocus && index == text.length;
    final color = widget.hasError
        ? AppColors.danger
        : isActive
        ? AppColors.primary
        : AppColors.border;
    return Flexible(
      child: Container(
        width: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: color,
            width: isActive || widget.hasError ? 1.5 : 1,
          ),
        ),
        child: Text(
          index < text.length ? text[index] : '',
          textScaler: TextScaler.noScaling,
          style: AppText.fieldValue.copyWith(fontSize: 22),
        ),
      ),
    );
  }
}
