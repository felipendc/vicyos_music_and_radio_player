import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/view/bottomsheet/About/text_components.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class FeaturesBottomSheet extends StatelessWidget {
  const FeaturesBottomSheet({super.key});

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
          height: 518, //208,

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
                                  AppLocalizations.of(context)!.information_and,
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
                                    AppLocalizations.of(context)!.app_features,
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

              // Content
              Expanded(
                child: ScrollbarTheme(
                  data: ScrollbarThemeData(
                    thumbColor: WidgetStateProperty.all(
                      TColor.primaryText28.withValues(alpha: 0.5),
                    ),
                    trackColor: WidgetStateProperty.all(
                      TColor.bg.withValues(alpha: 0.2),
                    ),
                    thickness: WidgetStateProperty.all(6),
                    radius: const Radius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 0.0),
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(25, 10, 15, 25),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.vicyos_inf_title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              AppLocalizations.of(context)!.vicyos_inf,
                              style: TextStyle(
                                color: Colors.white70,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const SizedBox(height: 16),
                            Wrap(
                              children: [
                                Text(
                                  AppLocalizations.of(context)!
                                      .motivation_title_p1,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: TColor.primaryText,
                                  ),
                                ),
                                Text(
                                  AppLocalizations.of(context)!
                                      .motivation_title_p2,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: TColor.primaryText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            // Bullets Free
                            bulletText(
                              AppLocalizations.of(context)!.motivation_1,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.motivation_2,
                            ),
                            const SizedBox(height: 16),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.free_features_title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 14),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_1,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_2,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_3,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_4,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_5,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_6,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_7,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_8,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_9,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_10,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_11,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_12,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_13,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_14,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_15,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_16,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_17,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_18,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_19,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_20,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_21,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_22,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_23,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_24,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.free_features_25,
                            ),

                            const SizedBox(height: 16),
                            const SizedBox(height: 16),
                            Text(
                              AppLocalizations.of(context)!.pro_features_title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: TColor.primaryText,
                              ),
                            ),
                            const SizedBox(height: 14),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_1,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_2,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_16,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_3,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_4,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_5,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_6,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_7,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_8,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_9,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_10,
                            ),
                            bulletText(
                              AppLocalizations.of(context)!.pro_features_11,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
