
import 'package:material_ui/material_ui.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_subtitle_widget.dart';
import 'package:vicyos_music/app/common_widgets/listview_widgets/text/listview_text_title_widget.dart';
import 'package:vicyos_music/app/common_widgets/show_top_message_widget.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_listview_trailing.dart';
import 'package:vicyos_music/app/radio_player/screens/widgets/listview_widgets/radio_logo.dart';
import 'package:vicyos_music/app/radio_player/widgets/radio_music_visualizer.dart';
import 'package:vicyos_music/app/services/iap/iap_service.dart';
import 'package:vicyos_music/app/view/bottomsheet/iap_paywall_screen/iap_paywall_screen.dart';
import 'package:vicyos_music/l10n/app_localizations.dart';

// When true, scroll to the currently playing radio station
final ValueNotifier<bool> scrollToCurrentStation = ValueNotifier<bool>(false);

class RadioStationCountryListview extends StatefulWidget {
  final List<RadioStationInfo> radioStationCountryList;
  final String countryNameForKey;

  const RadioStationCountryListview({
    super.key,
    required this.radioStationCountryList,
    required this.countryNameForKey,
  });

  @override
  State<RadioStationCountryListview> createState() =>
      _RadioStationCountryListviewState();
}

class _RadioStationCountryListviewState
    extends State<RadioStationCountryListview> {
  static const double _tileHeight = 67.0;
  static const double _scrollPadding = 60.0;

  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    scrollToCurrentStation.addListener(_onScrollRequest);

    if (scrollToCurrentStation.value) {
      _scheduleScrollToCurrent();
    }
  }

  @override
  void didUpdateWidget(covariant RadioStationCountryListview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (scrollToCurrentStation.value) {
      _scheduleScrollToCurrent();
    }
  }

  void _onScrollRequest() {
    if (scrollToCurrentStation.value) {
      _scheduleScrollToCurrent();
    }
  }

  void _scheduleScrollToCurrent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_scrollController.hasClients) {
        _scheduleScrollToCurrent();
        return;
      }

      // It only resets the flag when it really finds the station name and starts the scroll
      final bool didScroll = _scrollToCurrentStation();
      if (didScroll) {
        scrollToCurrentStation.value = false;
      }
    });
  }

  bool _scrollToCurrentStation() {
    if (!mounted || !_scrollController.hasClients) return false;
    if (currentRadioStationName.isEmpty) return false;

    final int currentStationIndex = widget.radioStationCountryList.indexWhere(
          (station) => station.radioStationName == currentRadioStationName,
    );

    if (currentStationIndex == -1) return false;

    final double scrollOffset =
        (currentStationIndex * _tileHeight) - _scrollPadding;

    _scrollController.animateTo(
      scrollOffset.clamp(0.0, _scrollController.position.maxScrollExtent),
      duration: const Duration(seconds: 1),
      curve: Curves.easeInOut,
    );
    return true;
  }

  Future<void> _handleStationTap(int index) async {
    if (IAPService().isPro) {
      favoriteRadioStationHeartbeatEffect.stop();

      if (streamRecorder.isRecording) {
        streamRecorder.stopRecording();
        if (!mounted) return;
        final l10n = AppLocalizations.of(context)!;
        showRadioPlaybackSpeedWarningSnackBar(
          context: context,
          text: l10n.radio_recording,
          message: l10n.radio_recording_saved_successfully,
        );
      }

      if (!mounted) return;
      await playRadioStation(
        radioRoute: RadioRoute.stationList,
        context: context,
        index: index,
        radioStationCountryList: widget.radioStationCountryList,
      );
      return;
    }

    hideMiniRadioPlayerNotifier(true);

    showModalBottomSheet<void>(
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext sheetContext) {
        IAPService().onPurchaseSuccess = () async {
          if (Navigator.of(sheetContext).canPop()) {
            Navigator.of(sheetContext).pop();
          }
          if (!mounted) return;

          final l10n = AppLocalizations.of(context)!;
          purchaseAndRestoreProVersionSnackBar(
            context: context,
            text: l10n.purchase_status,
            message: l10n.purchase_completed_successfully,
          );

          if (IAPService().isPro && mounted) {
            await playRadioStation(
              radioRoute: RadioRoute.stationList,
              context: context,
              index: index,
              radioStationCountryList: widget.radioStationCountryList,
            );
          }
        };

        IAPService().onRestoreSuccess = () async {
          if (Navigator.of(sheetContext).canPop()) {
            Navigator.of(sheetContext).pop();
          }
          if (!mounted) return;

          final l10n = AppLocalizations.of(context)!;
          purchaseAndRestoreProVersionSnackBar(
            context: context,
            text: l10n.purchase_status,
            message: l10n.purchase_restored,
          );

          if (IAPService().isPro && mounted) {
            await playRadioStation(
              radioRoute: RadioRoute.stationList,
              context: context,
              index: index,
              radioStationCountryList: widget.radioStationCountryList,
            );
          }
        };

        return const BuyProVersionScreen();
      },
    ).whenComplete(() {
      hideMiniRadioPlayerNotifier(false);
    });
  }

  @override
  void dispose() {
    scrollToCurrentStation.removeListener(_onScrollRequest);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _scrollController,
      key: PageStorageKey(widget.countryNameForKey),
      padding: const EdgeInsets.only(bottom: 112),
      itemExtent: _tileHeight,
      itemCount: widget.radioStationCountryList.length,
      itemBuilder: (context, index) {
        final station = widget.radioStationCountryList[index];
        return _RadioStationTile(
          key: ValueKey(station.radioStationUrl),
          station: station,
          isCurrentStation: station.radioStationId == currentRadioStationID,
          onTap: () => _handleStationTap(index),
        );
      },
    );
  }
}

class _RadioStationTile extends StatelessWidget {
  final RadioStationInfo station;
  final bool isCurrentStation;
  final VoidCallback onTap;

  const _RadioStationTile({
    super.key,
    required this.station,
    required this.isCurrentStation,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5),
        child: isCurrentStation
            ? StreamBuilder<bool>(
          stream: radioPlayer.playerStateStream
              .map((_) => isRadioPaused || isRadioPlaying)
              .distinct(),
          initialData: isRadioPaused || isRadioPlaying,
          builder: (context, snapshot) {
            if (snapshot.data == true) {
              return const Padding(
                padding: EdgeInsets.only(
                  top: 10.0,
                  left: 2.0,
                  bottom: 10.0,
                ),
                child: SizedBox(
                  height: 27,
                  width: 30,
                  child: RadioMusicVisualizer(barCount: 6),
                ),
              );
            }
            return RadioLogoImage(radioLogo: station.radioStationLogo);
          },
        )
            : RadioLogoImage(radioLogo: station.radioStationLogo),
      ),
      title: ListviewTextTitle(title: station.radioStationName),
      subtitle: ListviewTextSubtitle(subtitle: station.radioStationLocation),
      trailing: RadioListviewTrailing(radioStation: station),
      onTap: onTap,
    );
  }
}