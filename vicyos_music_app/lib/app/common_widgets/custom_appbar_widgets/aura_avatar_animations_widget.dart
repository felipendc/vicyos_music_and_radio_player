import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';

class RotatingAuraAvatar extends StatefulWidget {
  final Size media;

  const RotatingAuraAvatar({super.key, required this.media});

  @override
  State<RotatingAuraAvatar> createState() => _RotatingAuraAvatarState();
}

class _RotatingAuraAvatarState extends State<RotatingAuraAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: deviceTypeIsTablet() ? 130 * 0.44 : widget.media.width * 0.14,
      height: deviceTypeIsTablet() ? 130 * 0.44 : widget.media.width * 0.14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          /// Rotating aura
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: controller.value * 2 * pi,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Colors.transparent,
                        // Colors.blue,
                        Colors.purple,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          /// Fixed image
          ClipOval(
            child: Image.asset(
              "assets/img/pics/1.png",
              width: deviceTypeIsTablet()
                  ? 130 * 0.402
                  : widget.media.width * 0.13,
              height: deviceTypeIsTablet()
                  ? 130 * 0.402
                  : widget.media.width * 0.13,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

// ---------- Bottom Sheet About -----------

class RotatingAuraAvatarAboutDev extends StatefulWidget {
  final Size media;

  const RotatingAuraAvatarAboutDev({super.key, required this.media});

  @override
  State<RotatingAuraAvatarAboutDev> createState() =>
      _RotatingAuraAvatarAboutDevState();
}

class _RotatingAuraAvatarAboutDevState extends State<RotatingAuraAvatarAboutDev>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      // color: Colors.green,
      width: deviceTypeIsTablet()
          ? widget.media.width * 0.115
          : widget.media.width * 0.34,
      height: deviceTypeIsTablet()
          ? widget.media.width * 0.115
          : widget.media.width * 0.34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          /// Rotating aura
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              return Transform.rotate(
                angle: controller.value * 2 * pi,
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [
                        Colors.transparent,
                        // Colors.blue,
                        Colors.purple,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          /// Fixed image
          ClipOval(
            child: Image.asset(
              "assets/img/pics/1.png",
              width: deviceTypeIsTablet()
                  ? 130 * 0.96
                  : widget.media.width * 0.322,
              height: deviceTypeIsTablet()
                  ? 130 * 0.96
                  : widget.media.width * 0.322,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
