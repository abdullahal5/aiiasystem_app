import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/photo_picker.dart';
import 'app_message.dart';
import 'option_sheet.dart';

enum _PhotoAction {
  camera('Take a photo'),
  gallery('Choose from library'),
  remove('Remove photo');

  const _PhotoAction(this.label);

  final String label;
}

/// Asks for a new photo and reports it, or null when it was removed.
Future<void> editPhoto(
  BuildContext context, {
  required String title,
  required PhotoPicker picker,
  required bool hasPhoto,
  required ValueChanged<String?> onChanged,
}) async {
  final action = await showOptionSheet<_PhotoAction>(
    context,
    title: title,
    options: [
      _PhotoAction.camera,
      _PhotoAction.gallery,
      if (hasPhoto) _PhotoAction.remove,
    ],
    labelOf: (action) => action.label,
  );
  if (action == null) return;
  if (action == _PhotoAction.remove) return onChanged(null);
  if (!context.mounted) return;
  await guardPicker(context, () async {
    final path = await picker.pick(
      action == _PhotoAction.camera ? PhotoSource.camera : PhotoSource.gallery,
    );
    if (path != null) onChanged(path);
  });
}

/// Explains what to do when the system refuses to open a picker.
Future<void> guardPicker(
  BuildContext context,
  Future<void> Function() pick,
) async {
  try {
    await pick();
  } on PlatformException {
    if (!context.mounted) return;
    showAppMessage(
      context,
      'Could not open it. Check the app’s permissions in Settings.',
      tone: MessageTone.error,
    );
  }
}
