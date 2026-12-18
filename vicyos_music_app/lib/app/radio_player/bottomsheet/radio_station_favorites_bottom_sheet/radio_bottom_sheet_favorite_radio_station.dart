import 'dart:async';

import 'package:just_audio/just_audio.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_subtitle_for_vmfp_widget.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/videos_music_favorites_playlist_widgets/appbar_title_for_vmfp_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_music_visualizer.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class RadioBottomSheetFavoriteRadioStation extends StatefulWidget {
  const RadioBottomSheetFavoriteRadioStation({super.key});

  static const double sheetRadius = 25.0;
  static const double sheetHeightFactor = 0.7;
  static const double headerTopPadding = 10.0;
  static const double headerHeight = 68.0;
  static const double tileHeight = 72.0;
  static const double closeButtonSize = 35.0;
  static const double closeSplashRadius = 20.0;
  static const double closeIconSize = 10.0;
  static const double visualizerHeight = 27.0;
  static const double visualizerWidth = 30.0;
  static const int visualizerBarCount = 6;
  static const double defaultRadioIconSize = 32.0;
  static const double customLogoSize = 45.0;
  static const double statusIconSize = 30.0;
  static const double deleteSplashRadius = 24.0;
  static const double deleteIconSize = 24.5;
  static const double loadingSize = 18.0;
  static const double titleFontSize = 17.0;
  static const double subtitleFontSize = 14.5;

  static const Color headerBackgroundColor = Color(0xff181B2C);
  static const String closeIconAsset = "assets/img/menu/close.png";
  static const String defaultRadioIconAsset = "assets/img/radio/radio_icon.png";
  static const String antennaOkAsset =
      "assets/img/radio/antenna-bars-5-streamline.png";
  static const String antennaErrorAsset =
      "assets/img/radio/antenna-bars-off-streamline-tabler.png";

  static const BorderRadius sheetBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheetRadius),
    bottom: Radius.zero,
  );
  static const EdgeInsets headerRowPadding = EdgeInsets.fromLTRB(20, 0, 8, 10);
  static const EdgeInsets closeButtonPadding = EdgeInsets.all(8.0);
  static const EdgeInsets listBottomPadding = EdgeInsets.only(bottom: 50);
  static const EdgeInsets visualizerPadding = EdgeInsets.only(
    top: 10.0,
    left: 4.0,
    bottom: 10.0,
  );
  static const EdgeInsets radioIconPadding = EdgeInsets.only(left: 6);
  static const EdgeInsets trailingPadding = EdgeInsets.only(right: 5);

  static const List<FontVariation> titleFontVariations = [
    FontVariation('wdth', 100),
    FontVariation('wght', 495),
  ];

  @override
  State<RadioBottomSheetFavoriteRadioStation> createState() =>
      _RadioBottomSheetFavoriteRadioStationState();
}

class _RadioBottomSheetFavoriteRadioStationState
    extends State<RadioBottomSheetFavoriteRadioStation> {
  List<RadioStationInfo> _favoriteStations = <RadioStationInfo>[];
  int _totalOfFavorites = 0;
  bool _isReordering = false;

  StreamSubscription<void>? _favoriteStationSub;
  StreamSubscription<void>? _updateRadioScreensSub;
  StreamSubscription<void>? _mediaNameSub;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshFavoritesData());

    _favoriteStationSub = isFavoriteRadioStationStreamController.stream.listen((
      _,
    ) {
      if (!mounted || _isReordering) return;
      unawaited(_refreshFavoritesData());
    });

    _updateRadioScreensSub = updateRadioScreensStreamController.stream.listen((
      _,
    ) {
      if (!mounted || _isReordering) return;
      unawaited(_refreshFavoritesCount());
    });

    _mediaNameSub = currentMediaNameStreamController.stream.listen((_) {
      if (!mounted || _isReordering) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _favoriteStationSub?.cancel();
    _updateRadioScreensSub?.cancel();
    _mediaNameSub?.cancel();
    super.dispose();
  }

  Future<void> _refreshFavoritesCount() async {
    final count = await AppDatabase.instance.getFavoriteRadioStationsLength();
    if (!mounted) return;
    setState(() {
      _totalOfFavorites = count;
    });
  }

  Future<void> _refreshFavoritesData() async {
    final stations = await AppDatabase.instance.getAllFavoriteRadioStations();
    final count = await AppDatabase.instance.getFavoriteRadioStationsLength();
    if (!mounted) return;
    setState(() {
      _favoriteStations = List<RadioStationInfo>.from(stations);
      _totalOfFavorites = count;
    });
  }

  bool _isCurrentStation(RadioStationInfo station) {
    return station.radioStationId == currentRadioStationID ||
        (station.radioStationName == currentRadioStationName &&
            station.radioStationLocation == currentRadioStationLocation &&
            radioPlayer.audioSources.isNotEmpty);
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;
    if (oldIndex < 0 ||
        oldIndex >= _favoriteStations.length ||
        newIndex < 0 ||
        newIndex >= _favoriteStations.length) {
      return;
    }

    _isReordering = true;
    try {
      setState(() {
        final item = _favoriteStations.removeAt(oldIndex);
        _favoriteStations.insert(newIndex, item);
      });

      await AppDatabase.instance.reorderRadioStationsByIndex(
        oldIndex: oldIndex,
        newIndex: newIndex,
      );

      await AppDatabase.instance.reorderRadioPersistState(
        oldIndex: oldIndex,
        newIndex: newIndex,
      );

      currentMediaNameNotifier();
    } finally {
      _isReordering = false;
    }
  }

  Future<void> _onRemoveFavorite(
    BuildContext context,
    AppLocalizations l10n,
    RadioStationInfo favoriteStation,
  ) async {
    final radioStationName = favoriteStation.radioStationName;
    final radioStationLocation = favoriteStation.radioStationLocation;

    await AppDatabase.instance.removeRadioStationFromFavorites(
      radioStationName: radioStationName,
      radioStationLocation: radioStationLocation,
      context: context,
    );

    if (!context.mounted) return;

    showFileDeletedMessageSnackBar(
      context,
      radioStationName,
      l10n.removed_from_favorites,
    );

    updateRadioScreensNotifier();
    isFavoriteRadioStationNotifier();
    currentMediaNameNotifier();
    await _refreshFavoritesData();
  }

  Future<void> _onTapStation(BuildContext context, int index) async {
    favoriteRadioStationHeartbeatEffect.start();

    await playRadioStation(
      radioRoute: RadioRoute.favorites,
      context: context,
      index: index,
      radioStationCountryList: _favoriteStations,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomNavbarHeight = MediaQuery.viewPaddingOf(context).bottom + 2;
    final mediaSize = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

    final titleStyle = TextStyle(
      fontFamily: "RobotoRegular",
      fontVariations: RadioBottomSheetFavoriteRadioStation.titleFontVariations,
      letterSpacing: 0.2,
      color: TColor.lightGray,
      fontSize: RadioBottomSheetFavoriteRadioStation.titleFontSize,
    );

    final subtitleStyle = TextStyle(
      fontFamily: "RobotoRegular",
      color: TColor.secondaryText,
      fontSize: RadioBottomSheetFavoriteRadioStation.subtitleFontSize,
    );

    return ClipRRect(
      borderRadius: RadioBottomSheetFavoriteRadioStation.sheetBorderRadius,
      child: Container(
        color: TColor.bg,
        height:
            mediaSize.height *
            RadioBottomSheetFavoriteRadioStation.sheetHeightFactor,
        padding: EdgeInsets.fromLTRB(0, 5, 0, bottomNavbarHeight),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(
                top: RadioBottomSheetFavoriteRadioStation.headerTopPadding,
              ),
              child: Container(
                height: RadioBottomSheetFavoriteRadioStation.headerHeight,
                decoration: const BoxDecoration(
                  color: RadioBottomSheetFavoriteRadioStation
                      .headerBackgroundColor,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding:
                          RadioBottomSheetFavoriteRadioStation.headerRowPadding,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AppbarTitleForVMFP(
                                  title: l10n.favorite_radio_station_title,
                                ),
                                AppbarSubtitleForVmfp(
                                  subtitle: l10n
                                      .favorite_radio_station_subtitle_plural(
                                        _totalOfFavorites,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: RadioBottomSheetFavoriteRadioStation
                                .closeButtonPadding,
                            child: Row(
                              children: [
                                Material(
                                  color: Colors.transparent,
                                  child: SizedBox(
                                    width: RadioBottomSheetFavoriteRadioStation
                                        .closeButtonSize,
                                    height: RadioBottomSheetFavoriteRadioStation
                                        .closeButtonSize,
                                    child: IconButton(
                                      splashRadius:
                                          RadioBottomSheetFavoriteRadioStation
                                              .closeSplashRadius,
                                      iconSize:
                                          RadioBottomSheetFavoriteRadioStation
                                              .closeIconSize,
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      icon: Image.asset(
                                        RadioBottomSheetFavoriteRadioStation
                                            .closeIconAsset,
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
            Expanded(
              child: ReorderableListView.builder(
                padding: RadioBottomSheetFavoriteRadioStation.listBottomPadding,
                itemExtent: RadioBottomSheetFavoriteRadioStation.tileHeight,
                itemCount: _favoriteStations.length,
                onReorderItem: _onReorder,
                itemBuilder: (BuildContext context, int index) {
                  final favoriteStation = _favoriteStations[index];
                  return _RadioFavoriteTile(
                    key: ValueKey(favoriteStation.radioStationId),
                    station: favoriteStation,
                    isCurrentStation: _isCurrentStation(favoriteStation),
                    titleStyle: titleStyle,
                    subtitleStyle: subtitleStyle,
                    onTap: () => unawaited(_onTapStation(context, index)),
                    onDelete: () => unawaited(
                      _onRemoveFavorite(context, l10n, favoriteStation),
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

class _RadioFavoriteTile extends StatelessWidget {
  final RadioStationInfo station;
  final bool isCurrentStation;
  final TextStyle titleStyle;
  final TextStyle subtitleStyle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _RadioFavoriteTile({
    super.key,
    required this.station,
    required this.isCurrentStation,
    required this.titleStyle,
    required this.subtitleStyle,
    required this.onTap,
    required this.onDelete,
  });

  bool _hasStationError() {
    return stationStatusError.any(
      (errorStation) =>
          errorStation.radioStationName == station.radioStationName &&
          errorStation.radioStationLocation == station.radioStationLocation,
    );
  }

  Widget _buildStationLogo() {
    final hasLogo = station.radioStationLogo != null;
    final iconSize = hasLogo
        ? RadioBottomSheetFavoriteRadioStation.customLogoSize
        : RadioBottomSheetFavoriteRadioStation.defaultRadioIconSize;

    return Padding(
      padding: RadioBottomSheetFavoriteRadioStation.radioIconPadding,
      child: Image.asset(
        hasLogo
            ? station.radioStationLogo!
            : RadioBottomSheetFavoriteRadioStation.defaultRadioIconAsset,
        width: iconSize,
        height: iconSize,
        color: hasLogo ? null : TColor.focus,
      ),
    );
  }

  Widget _buildLeading(bool showVisualizer) {
    if (showVisualizer) {
      return const RepaintBoundary(
        child: Padding(
          padding: RadioBottomSheetFavoriteRadioStation.visualizerPadding,
          child: SizedBox(
            height: RadioBottomSheetFavoriteRadioStation.visualizerHeight,
            width: RadioBottomSheetFavoriteRadioStation.visualizerWidth,
            child: RadioMusicVisualizer(
              barCount: RadioBottomSheetFavoriteRadioStation.visualizerBarCount,
            ),
          ),
        ),
      );
    }
    return _buildStationLogo();
  }

  Widget _buildStatusIcon(BuildContext context, bool hasError) {
    if (!isCurrentStation) {
      return Image.asset(
        height: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        width: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        hasError
            ? RadioBottomSheetFavoriteRadioStation.antennaErrorAsset
            : RadioBottomSheetFavoriteRadioStation.antennaOkAsset,
        color: hasError ? TColor.org : TColor.lightGray,
      );
    }

    final playerState = radioPlayer.playerState;
    final processingState = playerState.processingState;
    final playing = playerState.playing;

    if (processingState == ProcessingState.loading ||
        processingState == ProcessingState.buffering) {
      return SizedBox(
        width: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        height: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        child: Center(
          child: LoadingAnimationWidget.inkDrop(
            color: Theme.of(context).colorScheme.primary,
            size: RadioBottomSheetFavoriteRadioStation.loadingSize,
          ),
        ),
      );
    }

    if (playing != true && isRadioPaused == false) {
      return Image.asset(
        height: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        width: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        RadioBottomSheetFavoriteRadioStation.antennaOkAsset,
        color: TColor.lightGray,
      );
    }

    if (processingState != ProcessingState.completed ||
        playing == true ||
        isRadioPaused) {
      return Image.asset(
        height: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        width: RadioBottomSheetFavoriteRadioStation.statusIconSize,
        RadioBottomSheetFavoriteRadioStation.antennaOkAsset,
        color: Colors.green,
      );
    }

    return Image.asset(
      height: RadioBottomSheetFavoriteRadioStation.statusIconSize,
      width: RadioBottomSheetFavoriteRadioStation.statusIconSize,
      hasError
          ? RadioBottomSheetFavoriteRadioStation.antennaErrorAsset
          : RadioBottomSheetFavoriteRadioStation.antennaOkAsset,
      color: hasError ? TColor.org : TColor.lightGray,
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasError = _hasStationError();

    return ColoredBox(
      color: TColor.bg,
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: isCurrentStation
              ? StreamBuilder<bool>(
                  stream: radioPlayer.playerStateStream
                      .map((_) => isRadioPaused || isRadioPlaying)
                      .distinct(),
                  initialData: isRadioPaused || isRadioPlaying,
                  builder: (context, snapshot) {
                    return _buildLeading(snapshot.data == true);
                  },
                )
              : _buildStationLogo(),
          title: Text(
            station.radioStationName,
            textAlign: TextAlign.start,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: titleStyle,
          ),
          subtitle: Text(
            station.radioStationLocation,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: subtitleStyle,
          ),
          trailing: Padding(
            padding: RadioBottomSheetFavoriteRadioStation.trailingPadding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  splashRadius:
                      RadioBottomSheetFavoriteRadioStation.deleteSplashRadius,
                  iconSize: RadioBottomSheetFavoriteRadioStation.deleteIconSize,
                  icon: const Icon(Icons.delete_forever_rounded),
                  color: TColor.focusSecondary,
                  onPressed: onDelete,
                ),
                _buildStatusIcon(context, hasError),
              ],
            ),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
