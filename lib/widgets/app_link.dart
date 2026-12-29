import 'package:flutter/material.dart';

/// Inline text link with a comfortable tap area.
class AppLink extends StatelessWidget {
  const AppLink({
    super.key,
    required this.label,
    required this.style,
    required this.onTap,
  });

  final String label;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Text(label, style: style),
        ),
      ),
    );
  }
}
