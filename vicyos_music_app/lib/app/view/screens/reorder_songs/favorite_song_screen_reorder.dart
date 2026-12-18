import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_player_preview_widget.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/view/bottomsheet/about/bottomsheet_about.dart';
import 'package:vicyos_music/app/view/screens/multi_selection_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class FavoriteMediaScreenReorder extends StatefulWidget {
  const FavoriteMediaScreenReorder({super.key});

  static const double tileHeight = 67.0;
  static const double titleBoxHeight = 30.0;
  static const double titleFontSize = 20.0;
  static const double subtitleFontSize = 15.0;
  static const double itemTitleFontSize = 18.0;
  static const double itemSubtitleFontSize = 15.0;
  static const double backButtonSize = 35.0;
  static const double backSplashRadius = 20.0;
  static const double backIconSize = 10.0;
  static const double reorderSplashRadius = 24.0;
  static const double reorderIconSize = 25.0;
  static const double leadingBoxSize = 36.0;
  static const int visualizerBarCount = 6;
  static const List<int> visualizerDurations = <int>[900, 700, 600, 800, 500];

  static const Color headerBackgroundColor = Color(0xff181B2C);
  static const String backIconAsset = "assets/img/menu/arrow_back_ios.png";
  static const String videoIconAsset = "assets/img/media_icons/movie_56dp.png";

  static const EdgeInsets headerVerticalPadding = EdgeInsets.symmetric(
    vertical: 12,
  );
  static const EdgeInsets headerRowPadding = EdgeInsets.fromLTRB(20, 0, 8, 10);
  static const EdgeInsets avatarPadding = EdgeInsets.fromLTRB(9, 0, 8, 0);
  static const EdgeInsets listBottomPadding = EdgeInsets.only(bottom: 112);
  static const EdgeInsets visualizerPadding = EdgeInsets.only(
    top: 5.0,
    left: 3.0,
    bottom: 5.0,
  );

  @override
  State<FavoriteMediaScreenReorder> createState() =>
      _FavoriteMediaScreenReorderState();
}

class _FavoriteMediaScreenReorderState
    extends State<FavoriteMediaScreenReorder> {
  int _selectedIndex = -1;
  List<MediaInfo> _cachedFavorites = <MediaInfo>[];
  late final List<Color> _visualizerColors;

  bool _isReordering = false;

  StreamSubscription<void>? _rebuildSubscription;

  @override
  void initState() {
    super.initState();
    _visualizerColors = <Color>[
      TColor.focus,
      TColor.secondaryEnd,
      TColor.focusStart,
      Colors.blue[900]!,
    ];

    setScreenOrientation();
    unawaited(_reloadFavorites());

    _rebuildSubscription = rebuildFavoriteScreenStreamController.stream.listen((
      _,
    ) {
      if (!mounted || _isReordering) return;
      unawaited(_reloadFavorites());
    });
  }

  Future<void> _reloadFavorites() async {
    final favorites = await AppDatabase.instance.getFavorites();
    if (!mounted) return;
    setState(() {
      _cachedFavorites = List<MediaInfo>.from(favorites);
    });
  }

  @override
  void dispose() {
    _rebuildSubscription?.cancel();
    currentMediaPreview = "";
    if (flutterSoundPlayer.isPlaying || flutterSoundPlayer.isPaused) {
      unawaited(flutterSoundPlayer.stopPlayer());
    }
    super.dispose();
  }

  int _recalculateSelectedIndex(int oldIndex, int newIndex) {
    if (_selectedIndex < 0) return _selectedIndex;
    if (_selectedIndex == oldIndex) return newIndex;
    if (oldIndex < _selectedIndex && newIndex >= _selectedIndex) {
      return _selectedIndex - 1;
    }
    if (oldIndex > _selectedIndex && newIndex <= _selectedIndex) {
      return _selectedIndex + 1;
    }
    return _selectedIndex;
  }

  Future<void> _onReorderItem(int oldIndex, int newIndex) async {
    if (oldIndex < 0 ||
        oldIndex >= _cachedFavorites.length ||
        newIndex < 0 ||
        newIndex >= _cachedFavorites.length) {
      return;
    }

    _isReordering = true;
    try {
      setState(() {
        final item = _cachedFavorites.removeAt(oldIndex);
        _cachedFavorites.insert(newIndex, item);
        _selectedIndex = _recalculateSelectedIndex(oldIndex, newIndex);
      });

      await AppDatabase.instance.updateFavoritesOrder(_cachedFavorites);
      rebuildFavoriteScreenNotifier();
    } finally {
      _isReordering = false;
    }
  }

  Future<void> _onTapPreviewItem(
    BuildContext context,
    MediaInfo media,
    int mediaIndex,
  ) async {
    if (radioPlayer.playing) {
      radioPlayOrPause(
        context: context,
        radioStationCountryList: currentRadioStationCountryList,
      );
    }

    if (audioPlayerWasPlaying) {
      await audioPlayer.pause();
    }

    // Use flutterSoundPlayer for fast multi-selection track preview playback
    if (currentMediaPreview != media.path) {
      currentMediaPreview = media.path;
      setState(() {
        _selectedIndex = mediaIndex;
      });
      flutterSoundPlayerOnMediaChangeNotifier();

      await flutterSoundPlayer.startPlayer(
        fromURI: media.path,
        whenFinished: () {
          currentMediaPreview = "";
          if (mounted) {
            setState(() {});
          }
        },
      );
    } else {
      if (flutterSoundPlayer.isPlaying) {
        await flutterSoundPlayer.pausePlayer();
      } else {
        await flutterSoundPlayer.resumePlayer();
      }
      if (mounted) {
        setState(() {
          _selectedIndex = mediaIndex;
        });
      }
    }
  }

  void _openAboutBottomSheet(BuildContext context) {
    final isSmartphone = deviceTypeIsSmartphone();
    if (isSmartphone) {
      hideMiniPlayerNotifier(true);
    }

    showModalBottomSheet<void>(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (_) => const AboutAppBottomSheet(),
    ).whenComplete(() {
      if (isSmartphone) {
        hideMiniPlayerNotifier(false);
      }
    });
  }

  Widget _buildLeading(MediaInfo media) {
    final showVisualizer =
        media.path == currentMediaPreview && currentMediaPreview.isNotEmpty;

    return SizedBox(
      width: FavoriteMediaScreenReorder.leadingBoxSize,
      height: FavoriteMediaScreenReorder.leadingBoxSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Visibility(
            visible: !showVisualizer,
            maintainState: true,
            maintainSize: true,
            maintainAnimation: true,
            child: media.mediaType == "video"
                ? Image.asset(
                    FavoriteMediaScreenReorder.videoIconAsset,
                    width: 36,
                    height: 36,
                    color: TColor.focus,
                    gaplessPlayback: true,
                  )
                : Icon(Icons.music_note_rounded, color: TColor.focus, size: 36),
          ),
          Visibility(
            visible: showVisualizer,
            maintainState: true,
            maintainSize: true,
            maintainAnimation: true,
            child: Padding(
              padding: FavoriteMediaScreenReorder.visualizerPadding,
              child: SizedBox(
                height: 27,
                width: 30,
                child: VisualizerFlutterSoundPlayerPreview(
                  key: ValueKey('viz_${media.path}'),
                  barCount: FavoriteMediaScreenReorder.visualizerBarCount,
                  colors: _visualizerColors,
                  duration: FavoriteMediaScreenReorder.visualizerDurations,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;

    final headerTitleStyle = TextStyle(
      color: TColor.primaryText.withValues(alpha: 0.84),
      fontSize: FavoriteMediaScreenReorder.titleFontSize,
      fontWeight: FontWeight.w600,
      shadows: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          spreadRadius: 5,
          blurRadius: 8,
          offset: const Offset(2, 4),
        ),
      ],
    );

    final headerSubtitleStyle = TextStyle(
      color: TColor.primaryText28.withValues(alpha: 0.84),
      fontSize: FavoriteMediaScreenReorder.subtitleFontSize,
      fontWeight: FontWeight.w400,
      shadows: [
        Shadow(
          color: Colors.black.withValues(alpha: 0.2),
          offset: const Offset(1, 1),
          blurRadius: 3,
        ),
      ],
    );

    final itemTitleStyle = TextStyle(
      fontWeight: FontWeight.w500,
      color: TColor.lightGray,
      fontSize: FavoriteMediaScreenReorder.itemTitleFontSize,
    );

    final itemSubtitleStyle = TextStyle(
      color: TColor.secondaryText,
      fontSize: FavoriteMediaScreenReorder.itemSubtitleFontSize,
    );

    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Container(
              color: FavoriteMediaScreenReorder.headerBackgroundColor,
              padding: FavoriteMediaScreenReorder.headerVerticalPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: FavoriteMediaScreenReorder.headerRowPadding,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height:
                                    FavoriteMediaScreenReorder.titleBoxHeight,
                                child: Text(
                                  l10n.favorites,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: headerTitleStyle,
                                ),
                              ),
                              Text(
                                l10n.reorder_songs,
                                style: headerSubtitleStyle,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Material(
                              color: Colors.transparent,
                              child: SizedBox(
                                width:
                                    FavoriteMediaScreenReorder.backButtonSize,
                                height:
                                    FavoriteMediaScreenReorder.backButtonSize,
                                child: IconButton(
                                  splashRadius: FavoriteMediaScreenReorder
                                      .backSplashRadius,
                                  iconSize:
                                      FavoriteMediaScreenReorder.backIconSize,
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
                                  icon: Image.asset(
                                    FavoriteMediaScreenReorder.backIconAsset,
                                    color: TColor.lightGray,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: FavoriteMediaScreenReorder.avatarPadding,
                              child: GestureDetector(
                                onTap: () => _openAboutBottomSheet(context),
                                child: RotatingAuraAvatar(media: mediaSize),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ReorderableListView.builder(
                padding: FavoriteMediaScreenReorder.listBottomPadding,
                itemCount: _cachedFavorites.length,
                onReorderItem: _onReorderItem,
                itemBuilder: (context, index) {
                  if (index < 0 || index >= _cachedFavorites.length) {
                    return const SizedBox.shrink();
                  }

                  final media = _cachedFavorites[index];

                  return Container(
                    key: ValueKey(media.path),
                    color: TColor.bg,
                    height: FavoriteMediaScreenReorder.tileHeight,
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: _buildLeading(media),
                        title: Text(
                          media.name,
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: itemTitleStyle,
                        ),
                        subtitle: Text(
                          "${media.size} • ${media.extension.toUpperCase()} • ${media.duration}",
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: itemSubtitleStyle,
                        ),
                        trailing: IconButton(
                          splashRadius:
                              FavoriteMediaScreenReorder.reorderSplashRadius,
                          iconSize: FavoriteMediaScreenReorder.reorderIconSize,
                          icon: Icon(
                            Icons.reorder_sharp,
                            color: TColor.secondaryText,
                          ),
                          onPressed: null,
                        ),
                        onTap: () => _onTapPreviewItem(context, media, index),
                      ),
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
