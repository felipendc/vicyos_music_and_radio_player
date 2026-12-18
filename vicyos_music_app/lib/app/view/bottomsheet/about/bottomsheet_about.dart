import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/bottomsheet_acknowledgments.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/bottomsheet_features.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/bottomsheet_open_source_licenses.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/text_components.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class AboutAppBottomSheet extends StatelessWidget {
  const AboutAppBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.sizeOf(context);

    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(
        bottom: bottomNavbarHeight + 10,
        left: 10,
        right: 10,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
          bottom: Radius.circular(25),
        ),
        child: Container(
          color: TColor.bg,
          height: bottomNavbarHeight + 575, // Adjust the height as needed

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.grey,
                    color: Color(0xff181B2C),
                  ),
                  height: 66, // Loading enabled
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context)!.about,
                                  style: TextStyle(
                                    color: TColor.primaryText28.withValues(
                                      alpha: 0.84,
                                    ),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.2,
                                        ),
                                        offset: Offset(1, 1),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  height: 30,
                                  width: 270,
                                  // color: Colors.grey,
                                  child: Text(
                                    AppLocalizations.of(context)!.vicyos_music,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: TColor.primaryText.withValues(
                                        alpha: 0.84,
                                      ),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      shadows: [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: 0.2,
                                          ),
                                          spreadRadius: 5,
                                          blurRadius: 8,
                                          offset: Offset(2, 4),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Material(
                                    color: Colors.transparent,
                                    child: SizedBox(
                                      width: 35,
                                      height: 35,
                                      child: IconButton(
                                        splashRadius: 20,
                                        iconSize: 10,
                                        onPressed: () async {
                                          Navigator.pop(context, "");
                                        },
                                        icon: Image.asset(
                                          "assets/img/menu/close.png",
                                          color: TColor.lightGray,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 5),
              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      RotatingAuraAvatarAboutDev(media: media),
                      SizedBox(height: 5),
                      Text(
                        "VicyosLife",
                        style: TextStyle(
                          color: TColor.primaryText.withValues(alpha: 0.84),
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          shadows: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              spreadRadius: 5,
                              blurRadius: 8,
                              offset: Offset(2, 4),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context)!.developer,
                        style: TextStyle(
                          color: TColor.primaryText28.withValues(alpha: 0.84),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              offset: Offset(1, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 6),
                      Divider(
                        thickness: 1,
                        color: Colors.white12,
                        indent: deviceTypeIsTablet() ? 250 : 160,
                        endIndent: deviceTypeIsTablet() ? 250 : 160,
                        height: 1,
                      ),
                      SizedBox(height: 20),
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet<void>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return const FeaturesBottomSheet();
                            },
                          );
                        },
                        child: Text(
                          AppLocalizations.of(
                            context,
                          )!.information_and_features,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet<void>(
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            context: context,
                            builder: (BuildContext context) {
                              return const AcknowledgmentsBottomSheet();
                            },
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.acknowledgments,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          openLink("https://github.com/felipendc");
                        },
                        child: Text(
                          AppLocalizations.of(context)!.support,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 25),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            slideRightLeftTransition(CustomLicensePage()),
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.open_source_licenses,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          openLink(
                            "https://vicyosmusicpro.blogspot.com/2026/04/privacy-policy.html",
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.privacy_policy,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      GestureDetector(
                        onTap: () {
                          openLink(
                            "https://vicyosmusicpro.blogspot.com/2026/04/terms-of-service.html",
                          );
                        },
                        child: Text(
                          AppLocalizations.of(context)!.terms_of_service,
                          style: TextStyle(
                            color: TColor.primaryText28.withValues(alpha: 0.84),
                            fontSize: 15,
                            fontWeight: FontWeight.w400,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: Offset(1, 1),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      FutureBuilder(
                        future: PackageInfo.fromPlatform(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Text(AppLocalizations.of(context)!.loading);
                          }

                          if (snapshot.hasError) {
                            return Text(
                              AppLocalizations.of(
                                context,
                              )!.unable_to_load_version,
                            );
                          }

                          final info = snapshot.data!;
                          return Text(
                            "${AppLocalizations.of(context)!.version} ${info.version}",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10),
              GestureDetector(
                onLongPress: () {
                  isRadioStationsInternalTesting =
                      !isRadioStationsInternalTesting;
                  radioStationsInternalTestingNotifier();
                },
                child: StreamBuilder(
                  stream: radioStationsInternalTestingStreamController.stream,
                  builder: (context, asyncSnapshot) {
                    return Text(
                      '© ${DateTime.now().year} VicyosLife',
                      style: TextStyle(
                        color: isRadioStationsInternalTesting
                            ? Colors.redAccent
                            : TColor.primaryText.withValues(alpha: 0.84),
                        fontSize: 14,
                      ),
                    );
                  },
                ),
              ),

              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
