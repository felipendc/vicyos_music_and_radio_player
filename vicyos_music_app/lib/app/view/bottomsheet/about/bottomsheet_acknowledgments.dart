import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/text_components.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class AcknowledgmentsBottomSheet extends StatelessWidget {
  const AcknowledgmentsBottomSheet({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding:
          EdgeInsets.only(bottom: bottomNavbarHeight + 10, left: 10, right: 10),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(25),
          bottom: Radius.circular(25),
        ),
        child: Container(
          color: TColor.bg,
          height: 435, // 208,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10.0),
                child: Container(
                  decoration: BoxDecoration(
                    // color: Colors.grey,
                    color: Color(0xff181B2C),
                  ),
                  height: 73, // Loading enabled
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
                                  AppLocalizations.of(context)!.acknowledgments,
                                  style: TextStyle(
                                    color: TColor.primaryText28
                                        .withValues(alpha: 0.84),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                    shadows: [
                                      Shadow(
                                        color:
                                            Colors.black.withValues(alpha: 0.2),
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
                                    AppLocalizations.of(context)!
                                        .thanks_to_everyone,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: TColor.primaryText
                                          .withValues(alpha: 0.84),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      shadows: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.2),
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

              // Content
              Padding(
                padding: const EdgeInsets.only(left: 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.dark_theme_is_based_on,
                      style: TextStyle(color: TColor.primaryText),
                    ),
                    buildLink(
                      "CodeForAny - Flutter Music App UI Design",
                      "https://github.com/codeforany/flutter_music_player?tab=readme-ov-file",
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.special_thanks_to_the,
                          style: TextStyle(color: TColor.primaryText),
                        ),
                        buildLink(
                          "Flutter team ",
                          "https://docs.flutter.dev/",
                        ),
                      ],
                    ),
                    Text(
                      AppLocalizations.of(context)!
                          .for_their_amazing_work_and_support,
                      style: TextStyle(color: TColor.primaryText),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context)!
                          .the_icons_in_this_app_were_sourced_from,
                      style: TextStyle(color: TColor.primaryText),
                    ),
                    Wrap(
                      children: [
                        buildLink("SVG Repo", "https://www.svgrepo.com/"),
                        Text(", ", style: TextStyle(color: TColor.primaryText)),
                        buildLink(
                            "FLATICON by Freepik", "https://www.flaticon.com/"),
                        Text(
                          ",",
                          style: TextStyle(color: TColor.primaryText),
                        ),
                      ],
                    ),
                    Wrap(
                      children: [
                        buildLink(
                            "Google Fonts", "https://fonts.google.com/icons"),
                        Text(
                          ", ",
                          style: TextStyle(color: TColor.primaryText),
                        ),
                        buildLink(
                          "CodeForAny",
                          "https://github.com/codeforany/flutter_music_player?tab=readme-ov-file",
                        ),
                        Text("${AppLocalizations.of(context)!.and_with_comma} ",
                            style: TextStyle(color: TColor.primaryText)),
                        buildLink("Icons8", "https://icons8.com.br/"),
                        Text(
                          ".",
                          style: TextStyle(color: TColor.primaryText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      children: [
                        Text(
                          AppLocalizations.of(context)!
                              .the_volume_slider_theme_was_inspired_by,
                          style: TextStyle(color: TColor.primaryText),
                        ),
                      ],
                    ),
                    Wrap(
                      children: [
                        buildLink(
                          "Flutter Slider widgets... by Souvik Biswas",
                          "https://blog.logrocket.com/flutter-slider-widgets-deep-dive-with-examples/",
                        ),
                        Text(
                          ".",
                          style: TextStyle(color: TColor.primaryText),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppLocalizations.of(context)!
                          .spacial_thanks_to_third_party_pkg_devs,
                      style: TextStyle(color: TColor.primaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
