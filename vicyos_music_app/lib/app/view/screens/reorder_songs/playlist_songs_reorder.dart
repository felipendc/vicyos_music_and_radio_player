import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/custom_appbar_widgets/aura_avatar_animations_widget.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_player_preview_widget.dart';
import 'package:vicyos_music/app/models/playlists.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/screen_orientation/screen_orientation.dart';
import 'package:vicyos_music/app/view/bottomsheet/about/bottomsheet_about.dart';
import 'package:vicyos_music/app/view/screens/multi_selection_screen.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlaylistMediaReorder extends StatefulWidget {
  final List<Playlists> playlistModel;
  final int playlistModelIndex;

  const PlaylistMediaReorder({
    super.key,
    required this.playlistModel,
    required this.playlistModelIndex,
  });

  static const double tileHeight = 67.0;
  static const double titleBoxHeight = 30.0;
  static const double titleBoxWidth = 180.0;
  static const double titleFontSize = 20.0;
  static const double subtitleFontSize = 15.0;
  static const double itemTitleFontSize = 18.0;
  static const double itemSubtitleFontSize = 15.0;
  static const double backButtonSize = 35.0;
  static const double menuButtonSize = 45.0;
  static const double backSplashRadius = 20.0;
  static const double backIconSize = 10.0;
  static const double reorderSplashRadius = 24.0;
  static const double reorderIconSize = 25.0;

  static const Color headerBackgroundColor = Color(0xff181B2C);
  static const String backIconAsset = "assets/img/menu/arrow_back_ios.png";
  static const String menuOpenIconAsset = "assets/img/menu/menu_open.png";
  static const String videoIconAsset = "assets/img/media_icons/movie_56dp.png";

  static const EdgeInsets headerTopPadding = EdgeInsets.only(top: 13.0);
  static const EdgeInsets headerRowPadding = EdgeInsets.fromLTRB(20, 0, 8, 10);
  static const EdgeInsets avatarPadding = EdgeInsets.fromLTRB(9, 0, 8, 0);
  static const EdgeInsets listBottomPadding = EdgeInsets.only(bottom: 112);

  @override
  State<PlaylistMediaReorder> createState() => _PlaylistMediaReorderState();
}

class _PlaylistMediaReorderState extends State<PlaylistMediaReorder> {
  List<Playlists> _playlists = <Playlists>[];
  bool _isReordering = false;

  StreamSubscription<void>? _rebuildListSubscription;
  StreamSubscription<void>? _rebuildPlaylistSubscription;
  StreamSubscription<void>? _mediaNameSubscription;

  @override
  void initState() {
    super.initState();
    setScreenOrientation();
    _playlists = List<Playlists>.from(widget.playlistModel);
    unawaited(_loadPlaylists());

    _rebuildListSubscription = rebuildMediaListScreenStreamController.stream
        .listen((_) {
          if (!mounted || _isReordering) return;
          unawaited(_loadPlaylists());
        });

    _rebuildPlaylistSubscription = rebuildPlaylistScreenStreamController.stream
        .listen((_) {
          if (!mounted || _isReordering) return;
          unawaited(_loadPlaylists());
        });

    _mediaNameSubscription = currentMediaNameStreamController.stream.listen((
      _,
    ) {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _rebuildListSubscription?.cancel();
    _rebuildPlaylistSubscription?.cancel();
    _mediaNameSubscription?.cancel();

    currentMediaPreview = "";
    if (flutterSoundPlayer.isPlaying || flutterSoundPlayer.isPaused) {
      unawaited(flutterSoundPlayer.stopPlayer());
    }
    super.dispose();
  }

  Future<void> _loadPlaylists() async {
    final loaded = await AppDatabase.instance.getAllPlaylists();
    if (!mounted) return;
    setState(() {
      _playlists = List<Playlists>.from(loaded);
    });
  }

  Playlists? _currentPlaylist() {
    if (_playlists.isEmpty ||
        widget.playlistModelIndex < 0 ||
        widget.playlistModelIndex >= _playlists.length) {
      return null;
    }
    return _playlists[widget.playlistModelIndex];
  }

  Future<void> _onReorderItem(int oldIndex, int newIndex) async {
    final playlistIndex = _currentPlaylist();
    if (playlistIndex == null) return;

    final mediaList = playlistIndex.playlistMedia;
    if (oldIndex < 0 ||
        oldIndex >= mediaList.length ||
        newIndex < 0 ||
        newIndex >= mediaList.length) {
      return;
    }

    _isReordering = true;
    try {
      setState(() {
        final item = mediaList.removeAt(oldIndex);
        mediaList.insert(newIndex, item);
      });

      await AppDatabase.instance.updatePlaylistOrder(
        playlistName: playlistIndex.playlistName,
        media: mediaList,
      );

      rebuildMediaListScreenNotifier();
    } finally {
      _isReordering = false;
    }
  }

  Future<void> _onTapPreviewItem(BuildContext context, String mediaPath) async {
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
    if (currentMediaPreview != mediaPath) {
      currentMediaPreview = mediaPath;
      if (mounted) {
        setState(() {});
      }
      flutterSoundPlayerOnMediaChangeNotifier();

      await flutterSoundPlayer.startPlayer(
        fromURI: mediaPath,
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
        setState(() {});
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

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final l10n = AppLocalizations.of(context)!;
    final playlistIndex = _currentPlaylist();

    final headerTitleStyle = TextStyle(
      color: TColor.primaryText.withValues(alpha: 0.84),
      fontSize: PlaylistMediaReorder.titleFontSize,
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
      fontSize: PlaylistMediaReorder.subtitleFontSize,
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
      fontSize: PlaylistMediaReorder.itemTitleFontSize,
    );

    final itemSubtitleStyle = TextStyle(
      color: TColor.secondaryText,
      fontSize: PlaylistMediaReorder.itemSubtitleFontSize,
    );

    return SafeArea(
      child: Scaffold(
        body: Column(
          children: [
            Padding(
              padding: PlaylistMediaReorder.headerTopPadding,
              child: Container(
                color: PlaylistMediaReorder.headerBackgroundColor,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: PlaylistMediaReorder.headerRowPadding,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: PlaylistMediaReorder.titleBoxHeight,
                                width: PlaylistMediaReorder.titleBoxWidth,
                                child: Text(
                                  playlistIndex?.playlistName ?? "",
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
                          Row(
                            children: [
                              Material(
                                color: Colors.transparent,
                                child: SizedBox(
                                  width: PlaylistMediaReorder.backButtonSize,
                                  height: PlaylistMediaReorder.backButtonSize,
                                  child: IconButton(
                                    splashRadius:
                                        PlaylistMediaReorder.backSplashRadius,
                                    iconSize: PlaylistMediaReorder.backIconSize,
                                    onPressed: () {
                                      Navigator.pop(context);
                                    },
                                    icon: Image.asset(
                                      PlaylistMediaReorder.backIconAsset,
                                      color: TColor.lightGray,
                                    ),
                                  ),
                                ),
                              ),

                              Padding(
                                padding: PlaylistMediaReorder.avatarPadding,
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
            ),
            Expanded(
              child: playlistIndex == null
                  ? const SizedBox.shrink()
                  : ReorderableListView.builder(
                      padding: PlaylistMediaReorder.listBottomPadding,
                      itemCount: playlistIndex.playlistMedia.length,
                      onReorderItem: _onReorderItem,
                      itemBuilder: (context, index) {
                        if (index < 0 ||
                            index >= playlistIndex.playlistMedia.length) {
                          return const SizedBox.shrink();
                        }

                        final media = playlistIndex.playlistMedia[index];

                        return Container(
                          key: ValueKey(media.path),
                          color: TColor.bg,
                          height: PlaylistMediaReorder.tileHeight,
                          child: Material(
                            color: Colors.transparent,
                            child: ListTile(
                              key: ValueKey(media.path),
                              leading: (media.path == currentMediaPreview)
                                  ? Padding(
                                      padding: const EdgeInsets.only(
                                        top: 10.0,
                                        left: 5.0,
                                        bottom: 10.0,
                                      ),
                                      child: SizedBox(
                                        height: 27,
                                        width: 30,
                                        child:
                                            VisualizerFlutterSoundPlayerPreview(
                                              barCount: 6,
                                              colors: [
                                                TColor.focus,
                                                TColor.secondaryEnd,
                                                TColor.focusStart,
                                                Colors.blue[900]!,
                                              ],
                                              duration: const [
                                                900,
                                                700,
                                                600,
                                                800,
                                                500,
                                              ],
                                            ),
                                      ),
                                    )
                                  : (media.mediaType == "video")
                                  ? Image.asset(
                                      PlaylistMediaReorder.videoIconAsset,
                                      width: 36,
                                      height: 36,
                                      color: TColor.focus,
                                    )
                                  : Icon(
                                      Icons.music_note_rounded,
                                      color: TColor.focus,
                                      size: 36,
                                    ),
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
                                    PlaylistMediaReorder.reorderSplashRadius,
                                iconSize: PlaylistMediaReorder.reorderIconSize,
                                icon: Icon(
                                  Icons.reorder_sharp,
                                  color: TColor.secondaryText,
                                ),
                                onPressed: null,
                              ),
                              onTap: () => unawaited(
                                _onTapPreviewItem(context, media.path),
                              ),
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
