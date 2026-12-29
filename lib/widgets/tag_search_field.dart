import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_card.dart';
import 'search_input.dart';

/// Search box that suggests matches and also accepts the user's own text.
class TagSearchField extends StatefulWidget {
  const TagSearchField({
    super.key,
    required this.hint,
    required this.suggestions,
    required this.isAdded,
    required this.onAdd,
  });

  final String hint;
  final List<String> suggestions;
  final bool Function(String) isAdded;
  final ValueChanged<String> onAdd;

  @override
  State<TagSearchField> createState() => _TagSearchFieldState();
}

class _TagSearchFieldState extends State<TagSearchField> {
  final _text = TextEditingController();

  static const _maxMatches = 4;

  String get _query => _text.text.trim();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add(String value) {
    if (value.isEmpty) return;
    widget.onAdd(value);
    setState(_text.clear);
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final matches = query.isEmpty
        ? const <String>[]
        : widget.suggestions
              .where((s) => s.toLowerCase().contains(query))
              .where((s) => !widget.isAdded(s))
              .take(_maxMatches)
              .toList();
    final canAddOwn =
        query.isNotEmpty &&
        !widget.isAdded(_query) &&
        !matches.any((m) => m.toLowerCase() == query);

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SearchInput(
            controller: _text,
            hint: widget.hint,
            onChanged: (_) => setState(() {}),
            onSubmitted: _add,
          ),
          for (final match in matches)
            _SuggestionRow(label: match, onTap: () => _add(match)),
          if (canAddOwn)
            _SuggestionRow(label: 'Add “$_query”', onTap: () => _add(_query)),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            const Icon(Icons.add_rounded, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: AppText.fieldInput)),
          ],
        ),
      ),
    );
  }
}
