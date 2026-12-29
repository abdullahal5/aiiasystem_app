import 'package:flutter/material.dart';

import '../../models/body_side.dart';
import '../../services/photo_picker.dart';
import '../../widgets/photo_source_sheet.dart';
import '../../widgets/photo_tile.dart';

class PhotosStep extends StatelessWidget {
  const PhotosStep({
    super.key,
    required this.photos,
    required this.picker,
    required this.onChanged,
  });

  /// File path for each side that has a photo.
  final Map<BodySide, String> photos;
  final PhotoPicker picker;
  final ValueChanged<Map<BodySide, String>> onChanged;

  Future<void> _edit(BuildContext context, BodySide side) => editPhoto(
    context,
    title: side.label,
    picker: picker,
    hasPhoto: photos.containsKey(side),
    onChanged: (path) => onChanged(
      path == null ? ({...photos}..remove(side)) : {...photos, side: path},
    ),
  );

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        for (final side in BodySide.values)
          PhotoTile(
            label: side.label,
            path: photos[side],
            onTap: () => _edit(context, side),
          ),
      ],
    );
  }
}
