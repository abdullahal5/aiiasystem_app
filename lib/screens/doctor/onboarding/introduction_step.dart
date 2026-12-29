import 'package:flutter/material.dart';

import '../../../models/doctor/doctor_application.dart';
import '../../../services/photo_picker.dart';
import '../../../theme/app_colors.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_text_field.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/photo_source_sheet.dart';

class IntroductionStep extends StatelessWidget {
  const IntroductionStep({
    super.key,
    required this.initials,
    required this.photoPath,
    required this.introduction,
    required this.picker,
    required this.onPhotoChanged,
    required this.onIntroductionChanged,
  });

  final String initials;
  final String? photoPath;
  final String introduction;
  final PhotoPicker picker;
  final ValueChanged<String?> onPhotoChanged;
  final ValueChanged<String> onIntroductionChanged;

  void _edit(BuildContext context) => editPhoto(
    context,
    title: 'Profile photo',
    picker: picker,
    hasPhoto: photoPath != null,
    onChanged: onPhotoChanged,
  );

  @override
  Widget build(BuildContext context) {
    final label = photoPath == null ? 'Add Photo' : 'Change Photo';
    return Column(
      children: [
        Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            onTap: () => _edit(context),
            child: Stack(
              alignment: Alignment.bottomRight,
              children: [
                Avatar(initials: initials, photoPath: photoPath, size: 150),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.surface, width: 3),
                  ),
                  child: const Icon(
                    Icons.photo_camera_rounded,
                    size: 17,
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: 240,
          child: AppButton(
            label: label,
            outlined: true,
            showArrow: false,
            height: 44,
            onPressed: () => _edit(context),
          ),
        ),
        const SizedBox(height: 26),
        AppTextField(
          label: 'Short introduction',
          hint: 'Your focus, and how you work with patients',
          initialValue: introduction,
          lines: 6,
          maxLength: DoctorApplication.maxIntroduction,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: onIntroductionChanged,
        ),
      ],
    );
  }
}
