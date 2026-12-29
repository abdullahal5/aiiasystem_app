import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../services/document_picker.dart';
import '../../../services/photo_picker.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/compact_button.dart';
import '../../../widgets/icon_tile.dart';
import '../../../widgets/option_sheet.dart';
import '../../../widgets/photo_source_sheet.dart';

enum _Source {
  camera('Take a photo'),
  gallery('Choose from photos'),
  file('Choose a file'),
  remove('Remove and start again');

  const _Source(this.label);

  final String label;
}

class DocumentsStep extends StatelessWidget {
  const DocumentsStep({
    super.key,
    required this.documents,
    required this.photos,
    required this.files,
    required this.onChanged,
  });

  final DoctorDocuments documents;
  final PhotoPicker photos;
  final DocumentPicker files;
  final ValueChanged<DoctorDocuments> onChanged;

  Future<void> _edit(BuildContext context, DoctorDocument document) async {
    final uploaded = documents.of(document).isNotEmpty;
    final source = await showOptionSheet<_Source>(
      context,
      title: uploaded ? 'Add a page' : document.label,
      options: [
        _Source.camera,
        _Source.gallery,
        _Source.file,
        if (uploaded) _Source.remove,
      ],
      labelOf: (source) => source.label,
    );
    if (source == null || !context.mounted) return;
    if (source == _Source.remove) return onChanged(documents.clear(document));
    await guardPicker(context, () async {
      final path = switch (source) {
        _Source.camera => await photos.pick(PhotoSource.camera),
        _Source.gallery => await photos.pick(PhotoSource.gallery),
        _ => await files.pickFile(),
      };
      if (path != null) onChanged(documents.add(document, path));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        for (final document in DoctorDocument.values)
          _DocumentRow(
            document: document,
            pages: documents.of(document).length,
            onTap: () => _edit(context, document),
          ),
      ],
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.document,
    required this.pages,
    required this.onTap,
  });

  final DoctorDocument document;
  final int pages;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final uploaded = pages > 0;
    return AppCard(
      onTap: onTap,
      child: Row(
        spacing: 12,
        children: [
          IconTile(
            icon: uploaded
                ? Icons.task_outlined
                : Icons.insert_drive_file_outlined,
            size: 36,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(document.label, style: AppText.itemTitle),
                Text(
                  uploaded
                      ? 'Uploaded · $pages ${pages == 1 ? 'file' : 'files'}'
                      : document.hint,
                  style: AppText.small.copyWith(
                    color: uploaded ? AppColors.success : AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (uploaded)
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink)
          else
            CompactButton(
              label: 'Upload',
              semanticLabel: 'Upload ${document.label}',
              onPressed: onTap,
            ),
        ],
      ),
    );
  }
}
