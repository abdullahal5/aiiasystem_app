import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_sheet.dart';

/// Lets the user pick one of [options]. Returns null when dismissed.
Future<T?> showOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T) labelOf,
  T? selected,

  /// Option to scroll to when nothing is selected yet.
  T? initial,
}) {
  return showAppSheet<T>(
    context,
    title: title,
    builder: (_) => _OptionList<T>(
      options: options,
      labelOf: labelOf,
      selected: selected,
      startIndex: options.indexOf(selected ?? initial ?? options.first),
    ),
  );
}

class _OptionList<T> extends StatefulWidget {
  const _OptionList({
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.startIndex,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;
  final int startIndex;

  @override
  State<_OptionList<T>> createState() => _OptionListState<T>();
}

class _OptionListState<T> extends State<_OptionList<T>> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rowHeight = MediaQuery.textScalerOf(context).scale(20) + 32;
    _scroll ??= ScrollController(
      initialScrollOffset: (widget.startIndex - 2).clamp(0, 1000) * rowHeight,
    );
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: ListView.builder(
        controller: _scroll,
        shrinkWrap: true,
        itemExtent: rowHeight,
        itemCount: widget.options.length,
        itemBuilder: (context, index) {
          final option = widget.options[index];
          final isSelected = option == widget.selected;
          return Semantics(
            selected: isSelected,
            button: true,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(option),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.labelOf(option),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: isSelected ? AppText.link : AppText.fieldInput,
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
