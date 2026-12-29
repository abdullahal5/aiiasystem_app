import 'package:flutter/material.dart';

import '../../models/compound.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_sheet.dart';
import '../../widgets/choice_pill.dart';
import '../../widgets/initials_tile.dart';
import '../../widgets/search_input.dart';

Future<Compound?> showCompoundPicker(BuildContext context) =>
    showAppSheet<Compound>(
      context,
      eyebrow: 'Compound picker',
      title: 'Select a compound',
      builder: (_) => const _CompoundPicker(),
    );

class _CompoundPicker extends StatefulWidget {
  const _CompoundPicker();

  @override
  State<_CompoundPicker> createState() => _CompoundPickerState();
}

class _CompoundPickerState extends State<_CompoundPicker> {
  final _search = TextEditingController();
  CompoundCategory _category = CompoundCategory.glp1;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _select(Compound compound) => Navigator.of(context).pop(compound);

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim();
    final results = Compound.find(query, _category);
    final canAddOwn =
        query.isNotEmpty &&
        !results.any((c) => c.name.toLowerCase() == query.toLowerCase());
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.6,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: SearchInput(
              controller: _search,
              hint: 'Search or add a compound',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 10),
          // A search covers every category.
          if (query.isEmpty) ...[
            Row(
              spacing: 6,
              children: [
                for (final category in CompoundCategory.values)
                  Expanded(
                    child: ChoicePill(
                      label: category.label,
                      selected: category == _category,
                      onTap: () => setState(() => _category = category),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          for (final compound in results) _row(compound),
          if (canAddOwn)
            _row(
              Compound(query, CompoundCategory.other),
              title: 'Add “$query”',
              detail: 'Not in our list',
            ),
          if (results.isEmpty && query.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Type a name above to add your own compound.',
                textAlign: TextAlign.center,
                style: AppText.small,
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(Compound compound, {String? title, String? detail}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => _select(compound),
      child: Row(
        children: [
          InitialsTile(compound.initials),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title ?? compound.name, style: AppText.cardTitle),
                Text(detail ?? compound.category.label, style: AppText.small),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 20,
            color: AppColors.ink,
          ),
        ],
      ),
    ),
  );
}
