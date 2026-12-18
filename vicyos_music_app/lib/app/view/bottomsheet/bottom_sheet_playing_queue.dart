import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/common_widgets/music_visualizer_widgets/music_visualizer_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/files_and_folders_handler/folders_and_files_related.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/database/database.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

class PlayingQueueBottomSheet extends StatefulWidget {
  const PlayingQueueBottomSheet({super.key});

  // Static constants avoid reallocating dimensions, spacing, and styles across rebuilds
  static const double sheetRadius = 25.0;
  static const double sheetHeightFactor = 0.5;
  static const double tileHeight = 72.0;
  static const double initialScrollPadding = 60.0;
  static const double queueCounterFontSize = 18.0;
  static const double clearButtonWidth = 200.0;
  static const double clearButtonHeight = 50.0;
  static const double clearButtonRadius = 20.0;
  static const double closeButtonSize = 33.0;
  static const double closeSplashRadius = 20.0;
  static const double closeIconSize = 10.0;
  static const double visualizerHeight = 27.0;
  static const double visualizerWidth = 30.0;
  static const int visualizerBarCount = 6;
  static const double playIconSize = 28.0;
  static const double deleteIconSize = 26.0;
  static const double titleFontSize = 17.0;
  static const double subtitleFontSize = 15.0;
  static const String closeIconAsset = "assets/img/menu/close.png";
  static const Duration initialScrollDuration = Duration(seconds: 1);

  static const EdgeInsets visualizerPadding = EdgeInsets.only(
    top: 10.0,
    left: 4.0,
    bottom: 10.0,
  );

  static const BorderRadius sheetBorderRadius = BorderRadius.vertical(
    top: Radius.circular(sheetRadius),
    bottom: Radius.zero,
  );
  static const EdgeInsets tabletCounterPadding = EdgeInsets.only(left: 20.0);
  static const EdgeInsets tabletClosePadding = EdgeInsets.only(right: 24.0);
  static const EdgeInsets clearButtonMargin = EdgeInsets.symmetric(
    vertical: 10,
  );
  static const EdgeInsets clearButtonInnerPadding = EdgeInsets.symmetric(
    horizontal: 20,
    vertical: 8,
  );
  static const EdgeInsets listBottomPadding = EdgeInsets.only(bottom: 50);
  static const EdgeInsets playIconPadding = EdgeInsets.only(left: 6);

  @override
  State<PlayingQueueBottomSheet> createState() =>
      _PlayingQueueBottomSheetState();
}

class _PlayingQueueBottomSheetState extends State<PlayingQueueBottomSheet> {
  late final ScrollController _scrollController;
  StreamSubscription<void>? _rebuildQueueLengthSubscription;
  StreamSubscription<int?>? _currentIndexSubscription;
  bool _isReordering = false;
  int _lastQueueLength = -1;
  late int _activeIndex;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _lastQueueLength = audioPlayer.audioSources.length;
    _activeIndex = audioPlayer.currentIndex ?? currentIndex;

    _currentIndexSubscription = audioPlayer.currentIndexStream.listen((
      newIndex,
    ) {
      if (!mounted || _isReordering || newIndex == null || newIndex < 0) {
        return;
      }
      if (newIndex != _activeIndex) {
        setState(() {
          _activeIndex = newIndex;
        });
      }
    });

    _rebuildQueueLengthSubscription = rebuildPlaybackQueueLengthController
        .stream
        .listen((_) {
          if (!mounted || _isReordering) return;
          final currentLength = audioPlayer.audioSources.length;
          final syncedIndex = audioPlayer.currentIndex ?? currentIndex;
          if (currentLength != _lastQueueLength ||
              syncedIndex != _activeIndex) {
            _lastQueueLength = currentLength;
            _activeIndex = syncedIndex;
            setState(() {});
          }
        });

    // Scroll to the currently playing track once after the initial frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final rawOffset =
          _activeIndex * PlayingQueueBottomSheet.tileHeight -
          PlayingQueueBottomSheet.initialScrollPadding;
      final clampedOffset = rawOffset.clamp(
        _scrollController.position.minScrollExtent,
        _scrollController.position.maxScrollExtent,
      );

      _scrollController.animateTo(
        clampedOffset,
        duration: PlayingQueueBottomSheet.initialScrollDuration,
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _currentIndexSubscription?.cancel();
    _rebuildQueueLengthSubscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  String _getAudioSourceMediaFullPath({required int index}) {
    final source = audioPlayer.audioSources[index];
    if (source is UriAudioSource) {
      final decoded = Uri.decodeFull(source.uri.toString());
      return decoded.startsWith('file://')
          ? decoded.replaceFirst('file://', '')
          : decoded;
    }

    final sequenceUri = source.sequence
        .map(
          (audioSource) =>
              Uri.decodeFull((audioSource as UriAudioSource).uri.toString()),
        )
        .first;
    return sequenceUri.startsWith('file://')
        ? sequenceUri.replaceFirst('file://', '')
        : sequenceUri;
  }

  Key _itemKeyFor(int index, MediaItem mediaItem) {
    final extras = mediaItem.extras;
    final uniqueQueueId = extras?['queueId'] ?? extras?['uid'];
    if (uniqueQueueId != null && uniqueQueueId.toString().isNotEmpty) {
      return ValueKey(uniqueQueueId.toString());
    }
    if (mediaItem.id.isNotEmpty) {
      return ValueKey(
        '${mediaItem.id}_${_getAudioSourceMediaFullPath(index: index)}',
      );
    }
    return ValueKey(_getAudioSourceMediaFullPath(index: index));
  }

  int _calculateNextActiveIndex(int current, int oldIndex, int newIndex) {
    if (current < 0) return current;
    if (oldIndex == current) {
      return newIndex;
    }
    if (oldIndex < current && newIndex >= current) {
      return current - 1;
    }
    if (oldIndex > current && newIndex <= current) {
      return current + 1;
    }
    return current;
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex) return;

    _isReordering = true;
    try {
      final nextActive = _calculateNextActiveIndex(
        _activeIndex,
        oldIndex,
        newIndex,
      );

      setState(() {
        _activeIndex = nextActive;
      });
      currentIndex = nextActive;

      audioPlayer.moveAudioSource(oldIndex, newIndex);

      // If the radio is on, set the audio sources to the new index and keep the same position
      if (isRadioOn) {
        await audioPlayer.setAudioSources(
          audioPlayer.audioSources,
          initialIndex: newIndex,
          initialPosition: currentMediaDurationPosition,
          preload: false,
        );
      }

      await AppDatabase.instance.saveReorderPlaylistState(
        oldIndex: oldIndex,
        newIndex: newIndex,
      );

      playbackQueueLength = audioPlayer.audioSources.length;
      _lastQueueLength = playbackQueueLength;
      rebuildPlaybackQueueLengthNotifier();
    } finally {
      _isReordering = false;
    }
  }

  void _stopRadioIfNeeded(BuildContext context, AppLocalizations l10n) {
    if (!isRadioOn) return;

    if (streamRecorder.isRecording) {
      streamRecorder.stopRecording();
      showRadioPlaybackSpeedWarningSnackBar(
        context: context,
        text: l10n.radio_recording,
        message: l10n.radio_recording_saved_successfully,
      );
    }
    turnOffRadioStation();
  }

  Future<void> _onRemoveItem(
    BuildContext context,
    AppLocalizations l10n,
    int index,
  ) async {
    final removedMediaName = mediaName(
      _getAudioSourceMediaFullPath(index: index),
    );
    showFileDeletedMessageSnackBar(
      context,
      removedMediaName,
      l10n.removed_from_the_queue,
    );

    if (playbackQueueLength == 1) {
      await clearPlaylist();
      await AppDatabase.instance.resetPlayerStateTable();
    } else {
      final source = audioPlayer.audioSources[index] as UriAudioSource;
      final mediaPathFromIndex = source.uri;

      audioPlayer.removeAudioSourceAt(index);
      playbackQueueLength = audioPlayer.audioSources.length;

      await AppDatabase.instance.removeMusicFromPersistPlaylist(
        targetPath: getMediaFullPath(mediaPathFromIndex.toString()),
      );

      rebuildPlaybackQueueLengthNotifier();
    }

    if (!mounted) return;
    _lastQueueLength = audioPlayer.audioSources.length;
    _activeIndex = audioPlayer.currentIndex ?? currentIndex;
    setState(() {});
  }

  Future<void> _onTapItem(
    BuildContext context,
    AppLocalizations l10n,
    int index,
  ) async {
    if (_activeIndex == index) {
      if (mediaIsPlaying) {
        audioPlayer.pause();
        mediaIsPlaying = false;
      } else {
        _stopRadioIfNeeded(context, l10n);
        audioPlayer.play();
        mediaIsPlaying = true;
      }
      return;
    }

    setState(() {
      _activeIndex = index;
    });
    currentIndex = index;

    _stopRadioIfNeeded(context, l10n);

    await audioPlayer.setAudioSources(
      audioPlayer.audioSources,
      initialIndex: index,
      preload: false,
    );

    audioPlayer.play();

    playbackQueueLength = audioPlayer.audioSources.length;
    _lastQueueLength = playbackQueueLength;
    rebuildPlaybackQueueLengthNotifier();

    mediaIsPlaying = true;
  }

  String _buildSubtitle(Map<dynamic, dynamic>? extras) {
    final size = extras?['size']?.toString();
    final ext = extras?['extension']?.toString().toUpperCase();
    final duration = extras?['duration']?.toString();

    final parts = <String>[
      if (size != null && size.isNotEmpty) size,
      if (ext != null && ext.isNotEmpty) ext,
      if (duration != null && duration.isNotEmpty) duration,
    ];

    return parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final bottomNavbarHeight = MediaQuery.viewPaddingOf(context).bottom + 2;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isTablet = deviceTypeIsTablet();

    final counterTextStyle = TextStyle(
      color: TColor.secondaryText,
      fontSize: PlayingQueueBottomSheet.queueCounterFontSize,
    );

    final itemTitleStyle = theme.textTheme.titleLarge!.copyWith(
      color: TColor.primaryText,
      height: 1.6,
      fontSize: PlayingQueueBottomSheet.titleFontSize,
    );

    final itemSubtitleStyle = theme.textTheme.bodyMedium!.copyWith(
      fontSize: PlayingQueueBottomSheet.subtitleFontSize,
      color: Colors.white70,
    );

    return ClipRRect(
      borderRadius: PlayingQueueBottomSheet.sheetBorderRadius,
      child: Container(
        color: TColor.bg,
        height: mediaSize.height * PlayingQueueBottomSheet.sheetHeightFactor,
        padding: EdgeInsets.fromLTRB(0, 5, 0, bottomNavbarHeight),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isTablet)
                  Padding(
                    padding: PlayingQueueBottomSheet.tabletCounterPadding,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StreamBuilder<void>(
                          stream: clearPlaybackQueueStreamController.stream,
                          builder: (context, _) {
                            return StreamBuilder<PlaybackEvent>(
                              stream: audioPlayer.playbackEventStream,
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return Text('0', style: counterTextStyle);
                                }
                                final index = snapshot.data!.currentIndex ?? -1;
                                final isIdleOrEmpty =
                                    audioPlayer.processingState ==
                                        ProcessingState.idle ||
                                    audioPlayer.audioSources.isEmpty;

                                return Text(
                                  (isIdleOrEmpty || index < 0)
                                      ? '0'
                                      : '${index + 1}',
                                  style: counterTextStyle,
                                );
                              },
                            );
                          },
                        ),
                        StreamBuilder<void>(
                          stream: rebuildPlaybackQueueLengthController.stream,
                          builder: (context, _) {
                            return Text(
                              " ${l10n.prepositionOf} $playbackQueueLength",
                              style: counterTextStyle,
                            );
                          },
                        ),
                      ],
                    ),
                  )
                else
                  const SizedBox.shrink(),
                Container(
                  alignment: Alignment.center,
                  width: PlayingQueueBottomSheet.clearButtonWidth,
                  margin: PlayingQueueBottomSheet.clearButtonMargin,
                  height: PlayingQueueBottomSheet.clearButtonHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      PlayingQueueBottomSheet.clearButtonRadius,
                    ),
                  ),
                  child: Center(
                    child: TextButton(
                      onPressed: () async {
                        await clearPlaylist();
                        if (!mounted) return;
                        _lastQueueLength = audioPlayer.audioSources.length;
                        _activeIndex = -1;
                        setState(() {});
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding:
                            PlayingQueueBottomSheet.clearButtonInnerPadding,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            PlayingQueueBottomSheet.clearButtonRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        l10n.clear_queue_all_capitalized,
                        style: const TextStyle(
                          fontSize:
                              PlayingQueueBottomSheet.queueCounterFontSize,
                        ),
                      ),
                    ),
                  ),
                ),
                if (isTablet)
                  Padding(
                    padding: PlayingQueueBottomSheet.tabletClosePadding,
                    child: Material(
                      color: Colors.transparent,
                      child: SizedBox(
                        width: PlayingQueueBottomSheet.closeButtonSize,
                        height: PlayingQueueBottomSheet.closeButtonSize,
                        child: IconButton(
                          splashRadius:
                              PlayingQueueBottomSheet.closeSplashRadius,
                          iconSize: PlayingQueueBottomSheet.closeIconSize,
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          icon: Image.asset(
                            PlayingQueueBottomSheet.closeIconAsset,
                            color: TColor.secondaryText,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const SizedBox.shrink(),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ReorderableListView.builder(
                padding: PlayingQueueBottomSheet.listBottomPadding,
                scrollController: _scrollController,
                itemCount: audioPlayer.audioSources.length,
                onReorderItem: _onReorder,
                itemBuilder: (BuildContext context, int index) {
                  final playerCurrentMediaItem =
                      audioPlayer.sequence[index].tag as MediaItem;
                  final extras = playerCurrentMediaItem.extras;
                  final isCurrentItem = _activeIndex == index;

                  return Container(
                    key: _itemKeyFor(index, playerCurrentMediaItem),
                    height: PlayingQueueBottomSheet.tileHeight,
                    color: TColor.bg,
                    child: Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: isCurrentItem
                            ? const RepaintBoundary(
                                child: Padding(
                                  padding:
                                      PlayingQueueBottomSheet.visualizerPadding,
                                  child: SizedBox(
                                    height: PlayingQueueBottomSheet
                                        .visualizerHeight,
                                    width:
                                        PlayingQueueBottomSheet.visualizerWidth,
                                    child: MusicVisualizer(
                                      barCount: PlayingQueueBottomSheet
                                          .visualizerBarCount,
                                    ),
                                  ),
                                ),
                              )
                            : Padding(
                                padding:
                                    PlayingQueueBottomSheet.playIconPadding,
                                child: Icon(
                                  Icons.play_circle_filled_rounded,
                                  color: TColor.focus,
                                  size: PlayingQueueBottomSheet.playIconSize,
                                ),
                              ),
                        title: Text(
                          playerCurrentMediaItem.title,
                          textAlign: TextAlign.start,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: itemTitleStyle,
                        ),
                        subtitle: Text(
                          _buildSubtitle(extras),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: itemSubtitleStyle,
                        ),
                        trailing: IconButton(
                          splashRadius: PlayingQueueBottomSheet.deleteIconSize,
                          iconSize: PlayingQueueBottomSheet.deleteIconSize,
                          icon: const Icon(Icons.delete_forever_rounded),
                          color: TColor.focusSecondary,
                          onPressed: () => _onRemoveItem(context, l10n, index),
                        ),
                        onTap: () => _onTapItem(context, l10n, index),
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
