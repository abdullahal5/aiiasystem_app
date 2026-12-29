import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../state/app_scope.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_text.dart';
import '../../../widgets/avatar.dart';
import '../../../models/user_profile.dart';
import '../doctor_navigation.dart';

/// The video room. It shows the call controls, but no video is sent until a
/// call service is connected, and it says so.
class VideoVisitScreen extends StatefulWidget {
  const VideoVisitScreen({super.key, required this.patientId});

  final int patientId;

  @override
  State<VideoVisitScreen> createState() => _VideoVisitScreenState();
}

class _VideoVisitScreenState extends State<VideoVisitScreen> {
  late final Timer _clock;
  int _seconds = 0;
  bool _muted = false;
  bool _cameraOff = false;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() => _seconds++),
    );
  }

  @override
  void dispose() {
    _clock.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final services = AppScope.of(context);
    final name = services.doctor.patients.byId(widget.patientId)?.name ?? '';
    final time =
        '${(_seconds ~/ 60).toString().padLeft(2, '0')}:'
        '${(_seconds % 60).toString().padLeft(2, '0')}';
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    width: 92,
                    height: 122,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: _cameraOff
                        ? const Icon(
                            Icons.videocam_off_rounded,
                            color: AppColors.onNightMuted,
                          )
                        : Avatar(
                            initials: services.session.profile?.initials ?? '',
                            photoPath:
                                services.doctor.account.application?.photoPath,
                          ),
                  ),
                ),
                const Spacer(),
                Avatar(initials: initialsOf(name), size: 120),
                const SizedBox(height: 20),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(color: AppColors.surface),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: AppText.body.copyWith(color: AppColors.onNightBody),
                ),
                const SizedBox(height: 16),
                Text(
                  'Preview only. No sound or video is sent.',
                  textAlign: TextAlign.center,
                  style: AppText.small.copyWith(color: AppColors.onNightMuted),
                ),
                const Spacer(flex: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _Control(
                      icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      label: _muted ? 'Unmute' : 'Mute',
                      active: _muted,
                      onTap: () => setState(() => _muted = !_muted),
                    ),
                    _Control(
                      icon: _cameraOff
                          ? Icons.videocam_off_rounded
                          : Icons.videocam_rounded,
                      label: _cameraOff ? 'Camera on' : 'Camera off',
                      active: _cameraOff,
                      onTap: () => setState(() => _cameraOff = !_cameraOff),
                    ),
                    _Control(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Chat',
                      onTap: () => openChat(context, widget.patientId),
                    ),
                    _Control(
                      icon: Icons.call_end_rounded,
                      label: 'Leave',
                      color: AppColors.danger,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        spacing: 8,
        children: [
          IconButton(
            onPressed: onTap,
            icon: Icon(
              icon,
              color: active ? AppColors.night : AppColors.surface,
            ),
            style: IconButton.styleFrom(
              fixedSize: const Size.square(56),
              backgroundColor:
                  color ??
                  (active
                      ? AppColors.surface
                      : AppColors.surface.withValues(alpha: 0.14)),
            ),
          ),
          Text(
            label,
            style: AppText.small.copyWith(color: AppColors.onNightBody),
          ),
        ],
      ),
    );
  }
}
