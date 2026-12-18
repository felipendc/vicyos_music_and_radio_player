import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

const List<String> _speedRates = [
  "1.0",
  "0.99",
  "0.98",
  "0.97",
  "0.96",
  "0.95",
  "0.94",
  "0.93",
  "0.92",
  "0.91",
  "0.90",
  "0.89",
  "0.88",
  "0.87",
  "0.86",
  "0.85",
  "0.84",
  "0.83",
  "0.82",
  "0.81",
  "0.80",
  "0.79",
  "0.78",
  "0.77",
  "0.76",
  "0.75",
];

final List<double> _speedRatesToDouble = List<double>.unmodifiable(
  _speedRates.map(double.parse),
);

final int _defaultSpeedIndex = _speedRates.indexOf("1.0");

class RadioSpeedRateBottomSheet extends StatefulWidget {
  const RadioSpeedRateBottomSheet({super.key});

  @override
  State<RadioSpeedRateBottomSheet> createState() =>
      _RadioSpeedRateBottomSheetState();
}

class _RadioSpeedRateBottomSheetState extends State<RadioSpeedRateBottomSheet> {
  late final ScrollController _scrollController;

  static const double _tileHeight = 56.0;
  static const double _dividerHeight = 1.0;
  static const double _scrollPadding = 90.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      final double maxScroll = _scrollController.position.maxScrollExtent;
      final double targetOffset =
          (_defaultSpeedIndex * (_tileHeight + _dividerHeight) - _scrollPadding)
              .clamp(0.0, maxScroll);

      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildLeadingIcon(int index) {
    if (index > _defaultSpeedIndex) {
      return Image.asset(
        "assets/img/speed_rate/turtle_64.png",
        width: 32,
        height: 32,
        color: TColor.focus,
      );
    }
    if (index < _defaultSpeedIndex) {
      return Image.asset(
        "assets/img/speed_rate/rocket_launch.png",
        width: 29,
        height: 29,
        color: TColor.focus,
      );
    }
    return Image.asset(
      "assets/img/speed_rate/speed-fast.png",
      width: 34,
      height: 34,
      color: TColor.focus,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double bottomNavbarHeight = MediaQuery.of(context).padding.bottom + 2;
    final l10n = AppLocalizations.of(context)!;

    final TextStyle itemStyle = TextStyle(
      fontFamily: "RobotoRegular",
      fontVariations: const [
        FontVariation('wdth', 100),
        FontVariation('wght', 500),
      ],
      letterSpacing: 0.2,
      color: TColor.primaryText80,
      fontSize: 18,
    );

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(25),
        bottom: Radius.circular(0),
      ),
      child: Container(
        color: TColor.bg,
        height: 400,
        padding: EdgeInsets.fromLTRB(0, 5, 0, bottomNavbarHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 11),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.playback_speed,
                        style: TextStyle(
                          color: TColor.primaryText28.withValues(alpha: 0.84),
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              offset: const Offset(1, 1),
                              blurRadius: 3,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 30,
                        width: 270,
                        child: Text(
                          l10n.choose_a_speed,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: TColor.primaryText.withValues(alpha: 0.84),
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                offset: const Offset(1, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 35,
                      height: 35,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                        iconSize: 18,
                        onPressed: () => Navigator.pop(context, ""),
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
            const SizedBox(height: 8),
            Expanded(
              child: StreamBuilder<void>(
                stream: rebuildSpeedRateBottomSheetStreamController.stream,
                builder: (context, snapshot) {
                  final double currentSpeed = radioPlayer.speed;

                  return Material(
                    color: TColor.bg,
                    child: ListView.separated(
                      controller: _scrollController,
                      itemCount: _speedRates.length,
                      itemBuilder: (BuildContext context, int index) {
                        final String label = _speedRates[index];
                        final double speedValue = _speedRatesToDouble[index];
                        final bool isSelected = currentSpeed == speedValue;

                        return SizedBox(
                          height: _tileHeight,
                          child: ListTile(
                            contentPadding: const EdgeInsets.only(
                              left: 20,
                              right: 16,
                            ),
                            leading: _buildLeadingIcon(index),
                            title: Text(
                              index == _defaultSpeedIndex
                                  ? "${label}x  -  ${l10n.default_playback_speed}"
                                  : "${label}x",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: itemStyle,
                            ),
                            onTap: () {
                              radioPlayer.setSpeed(speedValue);
                              rebuildSpeedRateBottomSheetNotifier();
                            },
                            trailing: isSelected
                                ? Padding(
                                    padding: const EdgeInsets.only(right: 10.0),
                                    child: Icon(
                                      Icons.check,
                                      color: TColor.green,
                                    ),
                                  )
                                : null,
                          ),
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const Divider(
                          color: Colors.white12,
                          indent: 70,
                          endIndent: 25,
                          height: _dividerHeight,
                        );
                      },
                    ),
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
