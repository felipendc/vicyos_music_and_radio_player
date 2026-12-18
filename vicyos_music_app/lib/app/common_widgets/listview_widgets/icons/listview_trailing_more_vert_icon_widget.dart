import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/color_palette/color_extension.dart';
import 'package:vicyos_music/app/models/audio_info.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_functions_and_more.dart';
import 'package:vicyos_music/app/music_player_functions_streams_and_listeners/music_player_stream_controllers.dart';
import 'package:vicyos_music/app/view/bottomsheet/bottom_sheet_song_info_more.dart';
import 'package:vicyos_music/database/database.dart';

class ListviewTrailingMoreVertIcon extends StatelessWidget {
  final MediaInfo media;
  final MediaTypeFilter mediaType;
  final bool isFromMediaScreen;
  final bool isFromPlaylistMediaScreen;
  final bool isFromFavoriteScreen;
  final String audioRoute;
  final List<MediaInfo> folderMediaList;

  const ListviewTrailingMoreVertIcon({
    super.key,
    required this.mediaType,
    required this.media,
    required this.isFromMediaScreen,
    required this.isFromPlaylistMediaScreen,
    required this.isFromFavoriteScreen,
    required this.audioRoute,
    required this.folderMediaList,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      splashRadius: 24,
      iconSize: 20,
      icon: Image.asset(
        "assets/img/menu/more_vert.png",

        color: TColor.lightGray,
      ),
      onPressed: () async {
        final mediaIsFavorite = await AppDatabase.instance.isFavorite(
          media.path,
        );

        hideMiniPlayerNotifier(true);

        if (context.mounted) {
          final result = await showModalBottomSheet<String>(
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            context: context,
            builder: (BuildContext context) {
              return MediaInfoMoreBottomSheet(
                listOfMediaModel: folderMediaList,
                isFromMediaScreen: isFromMediaScreen,
                mediaIsFavorite: mediaIsFavorite,
                isFromPlaylistMediaScreen: isFromPlaylistMediaScreen,
                mediaModel: media,
                isFromFavoriteScreen: isFromFavoriteScreen,
                audioRoute: audioRoute,
              );
            },
          );

          if (result == "hide_bottom_player") {
            // Hide radio mini player if it is open
            hideMiniPlayerNotifier(true);
          } else {
            // "When the bottom sheet is closed, send a signal to show the mini player again."
            hideMiniPlayerNotifier(false);
          }
        }
      },
    );
  }
}
