import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum MessageTone {
  success(
    Icons.check_circle_rounded,
    AppColors.success,
    AppColors.successSurface,
  ),
  info(Icons.info_rounded, AppColors.primary, AppColors.mint),
  warning(
    Icons.warning_amber_rounded,
    AppColors.warning,
    AppColors.warningSurface,
  ),
  error(Icons.error_rounded, AppColors.danger, AppColors.dangerSurface);

  const MessageTone(this.icon, this.color, this.surface);

  final IconData icon;
  final Color color;
  final Color surface;
}

/// The only way the app shows short messages. A card slides in from the top,
/// clear of bottom bars and buttons, and leaves by itself or with a swipe up.
void showAppMessage(
  BuildContext context,
  String message, {
  MessageTone tone = MessageTone.success,
  VoidCallback? onUndo,
}) {
  final overlay = Overlay.of(context, rootOverlay: true);
  _current?.remove();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) => _MessageCard(
      message: message,
      tone: tone,
      onUndo: onUndo,
      onClosed: () {
        if (_current != entry) return;
        entry.remove();
        _current = null;
      },
    ),
  );
  _current = entry;
  overlay.insert(entry);
}

/// For actions that need something the app does not have yet.
void showNotReady(BuildContext context, String feature) => showAppMessage(
  context,
  '$feature is not available yet.',
  tone: MessageTone.info,
);

OverlayEntry? _current;

class _MessageCard extends StatefulWidget {
  const _MessageCard({
    required this.message,
    required this.tone,
    required this.onUndo,
    required this.onClosed,
  });

  final String message;
  final MessageTone tone;
  final VoidCallback? onUndo;
  final VoidCallback onClosed;

  @override
  State<_MessageCard> createState() => _MessageCardState();
}

class _MessageCardState extends State<_MessageCard>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 180),
  );
  late final _curve = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeOutBack,
    reverseCurve: Curves.easeIn,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _motion.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // An action must not disappear while a screen reader user looks for it.
    final keep =
        widget.onUndo != null && MediaQuery.accessibleNavigationOf(context);
    if (!keep) {
      _timer ??= Timer(
        Duration(seconds: widget.onUndo == null ? 3 : 5),
        _close,
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _curve.dispose();
    _motion.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    _timer?.cancel();
    await _motion.reverse();
    if (mounted) widget.onClosed();
  }

  void _undo() {
    widget.onUndo!();
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final tone = widget.tone;
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: FadeTransition(
          opacity: _motion,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.6),
              end: Offset.zero,
            ).animate(_curve),
            child: Dismissible(
              key: const ValueKey('app-message'),
              direction: DismissDirection.up,
              onDismissed: (_) => widget.onClosed(),
              child: Semantics(
                liveRegion: true,
                container: true,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 480),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: tone.color.withValues(alpha: 0.18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ink.withValues(alpha: 0.14),
                        blurRadius: 28,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: tone.surface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(tone.icon, size: 21, color: tone.color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              widget.message,
                              style: AppText.itemTitle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (widget.onUndo != null)
                            TextButton(
                              onPressed: _undo,
                              style: TextButton.styleFrom(
                                backgroundColor: AppColors.mintSurface,
                                foregroundColor: AppColors.primary,
                                textStyle: AppText.smallStrong,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text('Undo'),
                            )
                          else
                            IconButton(
                              onPressed: _close,
                              tooltip: 'Dismiss',
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
