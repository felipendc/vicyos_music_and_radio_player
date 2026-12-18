import 'package:uuid/uuid.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/models/radio_stations_model.dart';

List<RadioStationInfo> radioStationsUK = <RadioStationInfo>[
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'BBC Radio 4',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl:
        'https://as-hls-ww-live.akamaized.net/pool_55057080/live/ww/bbc_radio_fourfm/bbc_radio_fourfm.isml/bbc_radio_fourfm-audio%3d96000.norewind.m3u8',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'LBC London News',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://media-the.musicradio.com/LBC1152',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'BBC World Service',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://stream.live.vc.bbcmedia.co.uk/bbc_world_service',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: '60 North Radio',
    radioStationLocation: 'Hillswick • United Kingdom',
    radioStationUrl: 'https://cdn1.zetcast.net/stream',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: '80s Radio Zoom',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://17653.live.streamtheworld.com/SAM03AAC226_SC',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Capital FM Manchester',
    radioStationLocation: 'Manchester • United Kingdom',
    radioStationUrl:
        'https://media-ice.musicradio.com/CapitalManchesterMP3?.mp3',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Capital Xtra Reloaded',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://media-ssl.musicradio.com/CapitalXTRAReloaded',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Dragon 470 Radio',
    radioStationLocation: 'Dolgellau • United Kingdom',
    radioStationUrl: 'https://s4.radio.co/sf48c236db/listen',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'GB News',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://listen-gbnews.sharp-stream.com/gbnews.mp3',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'LBC London',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://media-the.musicradio.com/LBCLondon',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Radio Skye FM 102.7',
    radioStationLocation: 'Portree • United Kingdom',
    radioStationUrl: 'https://cuillinf.radioca.st/stream',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'talkRADIO',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://talk.live.stream.broadcasting.news/stream',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Venture FM',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://c20.radioboss.fm:8383/stream',
  ),
  RadioStationInfo(
    radioStationCountry: RadioCountries.unitedKingdom,
    radioStationId: const Uuid().v4(),
    radioStationName: 'Virgin Radio',
    radioStationLocation: 'London • United Kingdom',
    radioStationUrl: 'https://virgin.live.stream.broadcasting.news/stream',
  ),
];
