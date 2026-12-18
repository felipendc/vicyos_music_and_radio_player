import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/navigation_animation/song_files_screen_navigation_animation.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/status_bar_theme/status_bar_theme_color_matching.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class CustomLicensePage extends StatelessWidget {
  const CustomLicensePage({super.key});

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);

    return SafeArea(
      child: Scaffold(
        backgroundColor: TColor.bg,
        body: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                // color: Colors.grey,
                color: Color(0xff181B2C),
              ),
              // height: deviceTypeIsTablet() ? 140 : 135,
              // Loading enabled
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 8, 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.third_party_packages,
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
                                  // color: Colors.grey,
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    )!.open_source_licenses,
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
                          ),
                          Row(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 15.0),
                                  child: SizedBox(
                                    width: 35,
                                    height: 35,
                                    child: IconButton(
                                      splashRadius: 20,
                                      iconSize: 10,
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: Image.asset(
                                        "assets/img/menu/arrow_back_ios.png",
                                        color: TColor.lightGray,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // About App
                              Padding(
                                padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
                                child: RotatingAuraAvatar(media: media),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // List of packages with license count
            Expanded(
              child: FutureBuilder<Map<String, int>>(
                future: _loadLicenseCounts(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white70),
                    );
                  }

                  final counts = snapshot.data!;
                  final packages = counts.keys.toList()..sort();

                  return ListView.builder(
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final pkg = packages[index];
                      final licenseCount = counts[pkg]!;

                      return ListTile(
                        leading: Padding(
                          padding: const EdgeInsets.only(left: 5),
                          child: SizedBox(
                            height: 36,
                            child: Image.asset(
                              "assets/img/license/license_56.png",
                              color: TColor.focus,
                            ),
                          ),
                        ),
                        title: Text(
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          pkg,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: TColor.lightGray,
                          ),
                        ),
                        subtitle: Text(
                          AppLocalizations.of(
                            context,
                          )!.license_plural(licenseCount),
                          style: const TextStyle(
                            fontFamily: "RobotoRegular",
                            color: Colors.white70,
                          ),
                        ),
                        trailing: Padding(
                          padding: const EdgeInsets.only(left: 10, right: 20),
                          child: SizedBox(
                            height: 18,
                            width: 18,
                            child: Image.asset(
                              "assets/img/menu/arrow_forward_ios.png",
                              color: TColor.lightGray,
                            ),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            slideRightLeftTransition(
                              LicenseDetailScreenForPackage(
                                packageName: pkg,
                                licenseCount: licenseCount,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Count of how many times each package appears in the LicenseRegistry
  Future<Map<String, int>> _loadLicenseCounts() async {
    final Map<String, int> counts = {};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        counts[package] =
            (counts[package] ?? 0) + 1; // Cada entrada conta como 1 licença
      }
    }
    return counts;
  }
}

// Detail screen showing all licenses with line breaks
class LicenseDetailScreenForPackage extends StatelessWidget {
  final String packageName;
  final int licenseCount;

  const LicenseDetailScreenForPackage({
    super.key,
    required this.packageName,
    required this.licenseCount,
  });

  Future<List<LicenseEntry>> _loadEntries() async {
    final List<LicenseEntry> entries = [];
    await for (final entry in LicenseRegistry.licenses) {
      if (entry.packages.contains(packageName)) {
        entries.add(entry);
      }
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    systemStatusAndNavigationBarMainTheme();
    // Set the preferred orientations to portrait mode when this screen is built
    setScreenOrientation();

    var media = MediaQuery.sizeOf(context);
    return SafeArea(
      child: Scaffold(
        backgroundColor: TColor.bg,
        body: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                // color: Colors.grey,
                color: Color(0xff181B2C),
              ),
              // height: deviceTypeIsTablet() ? 140 : 135,
              // Loading enabled
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 8, 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.package_license_plural(licenseCount),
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
                                  // color: Colors.grey,
                                  child: Text(
                                    packageName,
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
                          ),
                          Row(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 15.0),
                                  child: SizedBox(
                                    width: 35,
                                    height: 35,
                                    child: IconButton(
                                      splashRadius: 20,
                                      iconSize: 10,
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: Image.asset(
                                        "assets/img/menu/arrow_back_ios.png",
                                        color: TColor.lightGray,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              // About App
                              Padding(
                                padding: const EdgeInsets.fromLTRB(9, 0, 8, 0),
                                child: RotatingAuraAvatar(media: media),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<LicenseEntry>>(
                future: _loadEntries(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(color: Colors.white70),
                    );
                  }

                  final entries = snapshot.data!;
                  return ListView.separated(
                    padding: const EdgeInsets.all(20),
                    separatorBuilder: (_, _) => const Divider(
                      color: Colors.white30,
                      height: 40,
                      thickness: 1,
                    ),
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Packages: ${entry.packages.join(', ')}',
                            style: TextStyle(
                              color: TColor.lightGray,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...entry.paragraphs.map(
                            (p) => Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 6.0,
                              ),
                              child: Text(
                                p.text,
                                style: TextStyle(
                                  fontFamily: "RobotoRegular",
                                  fontSize: 14,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
