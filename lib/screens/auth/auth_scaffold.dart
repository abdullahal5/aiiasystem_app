import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text.dart';
import '../../widgets/app_logo.dart';

/// Tour mode: replaces a field that would not pass its check.
void fillWithSample(
  TextEditingController field,
  FormFieldValidator<String> validator,
  String sample,
) {
  if (validator(field.text) != null) field.text = sample;
}

/// Background and scrolling shared by every account screen.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.topBar});

  final Widget child;
  final Widget? topBar;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.backgroundCool,
        body: SafeArea(
          child: Column(
            children: [
              ?topBar,
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    topBar == null ? 52 : 20,
                    24,
                    24,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthIntro extends StatelessWidget {
  const AuthIntro({super.key, required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const AppLogo(),
        const SizedBox(height: 48),
        Text(title, textAlign: TextAlign.center, style: AppText.headlineBold),
        const SizedBox(height: 6),
        Text(
          description,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(child: Divider(color: AppColors.border, height: 1));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('or', style: AppText.caption),
        ),
        line,
      ],
    );
  }
}
