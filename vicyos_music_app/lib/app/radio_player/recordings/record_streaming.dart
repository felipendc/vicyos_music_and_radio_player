import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:media_scanner/media_scanner.dart';
import 'package:path_provider/path_provider.dart';
import 'package:vicyos_music/app/permission_handler/permission_handler.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_functions_and_more.dart';
import 'package:vicyos_music/app/radio_player/functions_and_streams/radio_stream_controllers.dart';
import 'package:vicyos_music/app/radio_player/widgets/show_radio_top_message.dart';

class RecordingJob {
  final String id;
  final String fileName;
  final List<File> segments;
  final File finalFile;
  final Duration recordingDuration;

  RecordingJob({
    required this.id,
    required this.fileName,
    required this.segments,
    required this.finalFile,
    required this.recordingDuration,
  });
}

class StreamRecorder {
  // ============================================================
  // START / STOP QUEUE
  // ============================================================

  final Queue<Future<void> Function()> _queue = Queue();

  bool _isProcessingQueue = false;

  // ============================================================
  // CONVERSION QUEUE
  // ============================================================

  final Queue<RecordingJob> _conversionQueue = Queue();

  bool _isProcessingConversion = false;

  String _currentTask = "";

  String get currentTask => _currentTask;

  int get pendingTasks => _conversionQueue.length;

  // ============================================================
  // RECORDING STATE
  // ============================================================

  final Stopwatch _stopwatch = Stopwatch();

  Timer? _uiTimer;
  Timer? _autoStopTimer;
  Timer? _reconnectTimer;

  FFmpegSession? _recordSession;

  Completer<void>? _segmentFinishedCompleter;

  bool _isConvertingFile = false;

  bool _isRecording = false;

  bool _stopRequested = false;

  bool _isReconnecting = false;

  bool _allowPlaybackSpeedBottomSheetToOpen = true;

  // ============================================================
  // CURRENT RECORDING
  // ============================================================

  String _streamUrl = "";

  String _baseName = "";

  late String _currentFileName;

  Directory? _recordingTempDirectory;

  late File _finalFile;

  final List<File> _segments = [];

  int _segmentIndex = 0;

  // ============================================================
  // GETTERS
  // ============================================================

  bool get isRecording => _isRecording;

  bool get isConvertingFile => _isConvertingFile;

  bool get allowPlaybackSpeedBottomSheetToOpen =>
      _allowPlaybackSpeedBottomSheetToOpen;

  set isConvertingFile(bool value) {
    if (_isConvertingFile == value) {
      return;
    }

    _isConvertingFile = value;
  }

  // ============================================================
  // START / STOP QUEUE
  // ============================================================

  Future<void> _processQueue() async {
    if (_isProcessingQueue) {
      return;
    }

    _isProcessingQueue = true;

    while (_queue.isNotEmpty) {
      final task = _queue.removeFirst();

      try {
        await task();
      } catch (e, stackTrace) {
        debugPrint('StreamRecorder queue error: $e');

        debugPrintStack(stackTrace: stackTrace);
      }
    }

    _isProcessingQueue = false;
  }

  // ============================================================
  // PUBLIC START
  // ============================================================

  Future<void> startRecording({
    required String streamUrl,
    required BuildContext context,
  }) async {
    if (isUpdatingRadioStations) {
      radioRecordingWarningStationUpdatingCard(context);

      return;
    }

    await radioPlayer.setSpeed(1.0);

    _queue.add(() async {
      await _startRecordingInternal(streamUrl);
    });

    await _processQueue();
  }

  // ============================================================
  // PUBLIC STOP
  // ============================================================

  Future<void> stopRecording() async {
    _queue.add(() async {
      await _stopRecordingInternal();
    });

    await _processQueue();
  }

  // ============================================================
  // START RECORDING
  // ============================================================

  Future<void> _startRecordingInternal(String streamUrl) async {
    if (_isRecording) {
      return;
    }

    await requestAudioPermission();

    _streamUrl = streamUrl;

    _stopRequested = false;

    _isReconnecting = false;

    _recordSession = null;

    _segmentFinishedCompleter = null;

    _reconnectTimer?.cancel();

    _reconnectTimer = null;

    _segments.clear();

    _segmentIndex = 0;

    final cacheDir = await getTemporaryDirectory();

    final formatter = DateFormat('yyyy-MM-dd_HH-mm-ss');

    _baseName = 'radio_${formatter.format(DateTime.now())}';

    _currentFileName = '$_baseName.m4a';

    _recordingTempDirectory = Directory(
      '${cacheDir.path}/'
          '${_baseName}_'
          '${DateTime.now().millisecondsSinceEpoch}',
    );

    await _recordingTempDirectory!.create(recursive: true);

    _finalFile = File(
      '${_recordingTempDirectory!.path}/'
          '$_baseName.m4a',
    );

    // ==========================================================
    // RECORDING ACTIVE
    // ==========================================================

    _isRecording = true;

    showStreamRecordingTimerNotifier(true);

    _allowPlaybackSpeedBottomSheetToOpen = false;

    // ==========================================================
    // TIMER
    // ==========================================================

    _stopwatch
      ..reset()
      ..start();

    _startUiTimer();

    // ==========================================================
    // 10 HOUR AUTO STOP
    // ==========================================================

    _autoStopTimer?.cancel();

    _autoStopTimer = Timer(const Duration(hours: 10), () {
      stopRecording();
    });

    // ==========================================================
    // FIRST SEGMENT
    // ==========================================================

    await _startNewSegment();
  }

  // ============================================================
  // START NEW SEGMENT
  // ============================================================

  Future<void> _startNewSegment() async {
    if (_stopRequested || !_isRecording) {
      return;
    }

    final tempDirectory = _recordingTempDirectory;

    if (tempDirectory == null) {
      return;
    }

    if (_recordSession != null) {
      return;
    }

    final index = _segmentIndex.toString().padLeft(3, '0');

    final segmentFile = File(
      '${tempDirectory.path}/'
          '${_baseName}_part_$index.m4a',
    );

    _segmentIndex++;

    // ==========================================================
    // SEGMENT COMPLETER
    // ==========================================================

    final segmentCompleter = Completer<void>();

    _segmentFinishedCompleter = segmentCompleter;

    // ==========================================================
    // FFMPEG COMMAND
    // ==========================================================

    final cmd =
        '-y '
        '-rw_timeout 5000000 '
        '-timeout 5000000 '
        '-reconnect 1 '
        '-reconnect_streamed 1 '
        '-reconnect_at_eof 1 '
        '-reconnect_on_network_error 1 '
        '-reconnect_on_http_error 4xx,5xx '
        '-reconnect_delay_max 5 '
        '-i "$_streamUrl" '
        '-vn '
        '-c:a aac '
        '-b:a 96k '
        '-ar 44100 '
        '-ac 2 '
        '-f mp4 '
        '"${segmentFile.path}"';

    // debugPrint(
    // 'Starting recording segment: '
    // '${segmentFile.path}',
    // );

    try {
      final session = await FFmpegKit.executeAsync(
        cmd,

        // ======================================================
        // FFMPEG COMPLETE CALLBACK
        // ======================================================
            (session) async {
          try {
            final rc = await session.getReturnCode();

            final sessionId = session.getSessionId();

            // debugPrint(
            // 'Recording FFmpeg session finished. '
            // 'Session: $sessionId '
            // 'ReturnCode: $rc',
            // );

            if (_recordSession?.getSessionId() == sessionId) {
              _recordSession = null;
            }

            // ==================================================
            // REGISTER SEGMENT
            // ==================================================

            await _registerSegment(segmentFile);

            // ==================================================
            // SEGMENT FINISHED
            // ==================================================

            if (!segmentCompleter.isCompleted) {
              segmentCompleter.complete();
            }

            if (_segmentFinishedCompleter == segmentCompleter) {
              _segmentFinishedCompleter = null;
            }

            // ==================================================
            // REAL STOP
            // ==================================================

            if (_stopRequested || !_isRecording) {
              // debugPrint(
              // 'Recording stopped. '
              // 'Last segment finalized.',
              // );

              return;
            }

            // ==================================================
            // CONNECTION LOST / STREAM ENDED
            // ==================================================

            if (!ReturnCode.isSuccess(rc) && !ReturnCode.isCancel(rc)) {
              // debugPrint(
              // 'Radio recording stream lost. '
              // 'Scheduling reconnect...',
              // );
            } else {
              // debugPrint(
              // 'Radio recording stream ended. '
              // 'Scheduling reconnect...',
              // );
            }

            _scheduleReconnect();
          } catch (e, stackTrace) {
            debugPrint('Recording callback error: $e');

            debugPrintStack(stackTrace: stackTrace);
            if (!segmentCompleter.isCompleted) {
              segmentCompleter.complete();
            }

            if (_segmentFinishedCompleter == segmentCompleter) {
              _segmentFinishedCompleter = null;
            }

            if (!_stopRequested && _isRecording) {
              _scheduleReconnect();
            }
          }
        },

        // ======================================================
        // LOG CALLBACK
        // ======================================================
            (_) {},

        // ======================================================
        // STATISTICS CALLBACK
        // ======================================================
        null,
      );

      if (_stopRequested || !_isRecording) {
        try {
          await FFmpegKit.cancel(session.getSessionId());
        } catch (_) {}

        return;
      }

      _recordSession = session;
    } catch (e, stackTrace) {
      _recordSession = null;

      debugPrint(
        'Unable to start recording '
            'FFmpeg session: $e',
      );

      debugPrintStack(stackTrace: stackTrace);
      await _deleteInvalidSegment(segmentFile);

      if (!segmentCompleter.isCompleted) {
        segmentCompleter.complete();
      }

      if (_segmentFinishedCompleter == segmentCompleter) {
        _segmentFinishedCompleter = null;
      }

      if (!_stopRequested && _isRecording) {
        _scheduleReconnect();
      }
    }
  }

  // ============================================================
  // REGISTER SEGMENT
  // ============================================================

  Future<void> _registerSegment(File segmentFile) async {
    try {
      if (!await segmentFile.exists()) {
        // debugPrint(
        // 'Recording segment does not exist: '
        // '${segmentFile.path}',
        // );

        return;
      }

      final length = await segmentFile.length();

      // debugPrint(
      // 'Recording segment size: '
      // '$length bytes',
      // );

      if (length < 1024) {
        // debugPrint('Deleting invalid recording segment.');

        await segmentFile.delete();

        return;
      }

      final alreadyRegistered = _segments.any(
            (file) => file.path == segmentFile.path,
      );

      if (!alreadyRegistered) {
        _segments.add(segmentFile);

        _segments.sort((a, b) => a.path.compareTo(b.path));

        // debugPrint(
        // 'Recording segment saved: '
        // '${segmentFile.path}',
        // );
      }
    } catch (e) {
      // debugPrint(
      // 'Error registering recording '
      // 'segment: $e',
      // );
    }
  }

  // ============================================================
  // DELETE INVALID SEGMENT
  // ============================================================

  Future<void> _deleteInvalidSegment(File file) async {
    try {
      if (!await file.exists()) {
        return;
      }

      final length = await file.length();

      if (length < 1024) {
        await file.delete();
      }
    } catch (_) {}
  }

  // ============================================================
  // RECONNECT
  // ============================================================

  void _scheduleReconnect() {
    if (_stopRequested || !_isRecording) {
      return;
    }

    if (_isReconnecting) {
      return;
    }

    _isReconnecting = true;

    _reconnectTimer?.cancel();

    // debugPrint(
    // 'Next recording reconnect '
    // 'attempt in 3 seconds...',
    // );

    _reconnectTimer = Timer(const Duration(seconds: 3), () async {
      _reconnectTimer = null;

      _isReconnecting = false;

      if (_stopRequested || !_isRecording) {
        return;
      }

      // debugPrint(
      // 'Trying to reconnect '
      // 'radio recording...',
      // );

      await _startNewSegment();
    });
  }

  // ============================================================
  // STOP RECORDING
  // ============================================================

  Future<void> _stopRecordingInternal() async {
    if (!_isRecording) {
      return;
    }

    // ==========================================================
    // REAL STOP REQUEST
    // ==========================================================

    _stopRequested = true;

    _isRecording = false;

    // ==========================================================
    // CANCEL RECONNECT
    // ==========================================================

    _reconnectTimer?.cancel();

    _reconnectTimer = null;

    _isReconnecting = false;

    // ==========================================================
    // CANCEL AUTO STOP
    // ==========================================================

    _autoStopTimer?.cancel();

    _autoStopTimer = null;

    // ==========================================================
    // UI
    // ==========================================================

    showStreamRecordingTimerNotifier(false);

    final recordingDuration = _stopwatch.elapsed;

    _stopwatch.stop();

    _stopwatch.reset();

    _stopUiTimer();

    _allowPlaybackSpeedBottomSheetToOpen = true;

    // ==========================================================
    // CAPTURE CURRENT SESSION STATE
    // ==========================================================
    
    final session = _recordSession;

    final segmentCompleter = _segmentFinishedCompleter;

    // ==========================================================
    // CANCEL FFMPEG
    // ==========================================================

    if (session != null) {
      try {
        // debugPrint(
        // 'Cancelling current recording '
        // 'FFmpeg session...',
        // );

        await FFmpegKit.cancel(session.getSessionId());
      } catch (e) {
        // debugPrint(
        // 'Error cancelling recording '
        // 'FFmpeg session: $e',
        // );
      }
    }

    // ==========================================================
    // WAIT FOR LAST SEGMENT
    // ==========================================================

    if (segmentCompleter != null && !segmentCompleter.isCompleted) {
      // debugPrint(
      // 'Waiting for last recording '
      // 'segment to finalize...',
      // );

      try {
        await segmentCompleter.future.timeout(const Duration(seconds: 10));

        // debugPrint('Last recording segment finalized.');
      } on TimeoutException {
        // debugPrint(
        // 'Timeout waiting for last '
        // 'recording segment.',
        // );
      }
    }

    // ==========================================================
    // RECOVER SEGMENTS FROM DISK
    // ==========================================================

    await _collectExistingSegments();

    final jobSegments = List<File>.from(_segments);

    // debugPrint(
    // 'Recording stopped with '
    // '${jobSegments.length} valid segment(s).',
    // );

    // ==========================================================
    // NO AUDIO
    // ==========================================================

    if (jobSegments.isEmpty) {
      // debugPrint('No valid recording segments found.');

      await _deleteCurrentTempDirectory();

      _segments.clear();

      _recordSession = null;

      _segmentFinishedCompleter = null;

      return;
    }

    // ==========================================================
    // CREATE CONVERSION JOB
    // ==========================================================

    final job = RecordingJob(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fileName: _currentFileName,
      segments: jobSegments,
      finalFile: _finalFile,
      recordingDuration: recordingDuration,
    );

    _conversionQueue.add(job);

    _segments.clear();

    _recordSession = null;

    _segmentFinishedCompleter = null;

    // ==========================================================
    // PROCESS IN BACKGROUND
    // ==========================================================

    _processConversionQueue();
  }

  // ============================================================
  // COLLECT EXISTING SEGMENTS
  // ============================================================

  Future<void> _collectExistingSegments() async {
    final directory = _recordingTempDirectory;

    if (directory == null) {
      return;
    }

    try {
      if (!await directory.exists()) {
        return;
      }

      final files = await directory
          .list()
          .where(
            (entity) =>
        entity is File &&
            entity.path.endsWith('.m4a') &&
            entity.path.contains('_part_'),
      )
          .cast<File>()
          .toList();

      files.sort((a, b) => a.path.compareTo(b.path));

      for (final file in files) {
        try {
          final length = await file.length();

          // debugPrint(
          // 'Found recording segment: '
          // '${file.path} '
          // '($length bytes)',
          // );

          if (length < 1024) {
            // debugPrint(
            // 'Deleting invalid segment: '
            // '${file.path}',
            // );

            await file.delete();

            continue;
          }

          final exists = _segments.any((segment) => segment.path == file.path);

          if (!exists) {
            _segments.add(file);
          }
        } catch (e) {
          // debugPrint(
          // 'Error checking recording '
          // 'segment: $e',
          // );
        }
      }

      _segments.sort((a, b) => a.path.compareTo(b.path));
    } catch (e) {
      // debugPrint(
      // 'Error collecting recording '
      // 'segments: $e',
      // );
    }
  }

  // ============================================================
  // CONVERSION QUEUE
  // ============================================================

  Future<void> _processConversionQueue() async {
    if (_isProcessingConversion) {
      return;
    }

    _isProcessingConversion = true;

    _isConvertingFile = true;

    while (_conversionQueue.isNotEmpty) {
      final job = _conversionQueue.removeFirst();

      _currentTask = job.fileName;

      updateStreamRecorderProgressNotifier();

      try {
        // debugPrint(
        // 'Processing recording: '
        // '${job.fileName}',
        // );

        // ======================================================
        // JOIN
        // ======================================================

        await _joinSegmentsJob(job);

        // ======================================================
        // COPY
        // ======================================================

        await _copyToFinalFolderJob(job);

        // ======================================================
        // DELETE TEMPORARY FILES
        // ======================================================

        await _deleteSegmentsJob(job);

        // debugPrint(
        // 'Recording successfully saved: '
        // '${job.fileName}',
        // );
      } catch (e, stackTrace) {
        debugPrint('Recording processing error: $e');
        debugPrintStack(stackTrace: stackTrace);
      }
    }

    _currentTask = "";

    _isConvertingFile = false;

    updateStreamRecorderProgressNotifier();

    _isProcessingConversion = false;
  }

  // ============================================================
  // JOIN SEGMENTS
  // ============================================================

  Future<void> _joinSegmentsJob(RecordingJob job) async {
    if (job.segments.isEmpty) {
      throw Exception('Recording has no valid segments.');
    }

    final listFile = File(
      '${job.finalFile.parent.path}/'
          'concat_${job.id}.txt',
    );

    final buffer = StringBuffer();

    int validSegments = 0;

    for (final segment in job.segments) {
      if (!await segment.exists()) {
        continue;
      }

      final length = await segment.length();

      if (length < 1024) {
        continue;
      }

      final escapedPath = segment.path.replaceAll("'", "'\\''");

      buffer.writeln("file '$escapedPath'");

      validSegments++;
    }

    if (validSegments == 0) {
      throw Exception(
        'No valid recording segments '
            'were found.',
      );
    }

    // debugPrint(
    // 'Joining $validSegments '
    // 'recording segment(s)...',
    // );

    await listFile.writeAsString(buffer.toString(), flush: true);

    // ==========================================================
    // CONCAT + RE-ENCODE WITH TIMESTAMP RESET
    // ==========================================================

    final durationSeconds =
        job.recordingDuration.inMilliseconds / 1000.0;

    final concatCommand =
        '-y '
        '-f concat '
        '-safe 0 '
        '-i "${listFile.path}" '
        '-vn '
        '-af "atrim=duration=${durationSeconds.toStringAsFixed(3)},asetpts=PTS-STARTPTS" '
        '-c:a aac '
        '-b:a 96k '
        '-ar 44100 '
        '-ac 2 '
        '-f mp4 '
        '"${job.finalFile.path}"';

    final concatSession = await FFmpegKit.execute(concatCommand);

    final concatRc = await concatSession.getReturnCode();

    if (!ReturnCode.isSuccess(concatRc)) {
      throw Exception(
        'Unable to join recording '
            'segments. '
            'FFmpeg return code: '
            '$concatRc',
      );
    }

    // ==========================================================
    // VERIFY FINAL TEMP FILE
    // ==========================================================

    if (!await job.finalFile.exists()) {
      throw Exception('Final recording was not created.');
    }

    final finalLength = await job.finalFile.length();

    if (finalLength < 1024) {
      throw Exception('Final recording is invalid.');
    }

    // debugPrint(
    // 'Final temporary recording created: '
    // '$finalLength bytes',
    // );

    // ==========================================================
    // DELETE CONCAT LIST
    // ==========================================================

    try {
      if (await listFile.exists()) {
        await listFile.delete();
      }
    } catch (_) {}
  }

  // ============================================================
  // COPY FINAL RECORDING
  // ============================================================

  Future<void> _copyToFinalFolderJob(RecordingJob job) async {
    final musicDir = Directory(
      '/storage/emulated/0/Music/'
          'Vicyos Radio Recordings',
    );

    if (!await musicDir.exists()) {
      await musicDir.create(recursive: true);
    }

    if (!await job.finalFile.exists()) {
      throw Exception(
        'Final recording file '
            'does not exist.',
      );
    }

    final finalPath =
        '${musicDir.path}/'
        '${job.fileName}';

    // debugPrint(
    // 'Saving recording to: '
    // '$finalPath',
    // );

    final savedFile = await job.finalFile.copy(finalPath);
    await job.finalFile.delete();

    await MediaScanner.loadMedia(path: savedFile.path);
  }

  // ============================================================
  // DELETE SEGMENTS
  // ============================================================

  Future<void> _deleteSegmentsJob(RecordingJob job) async {

    for (final segment in job.segments) {
      try {
        if (await segment.exists()) {
          await segment.delete();
        }
      } catch (e) {
        // debugPrint(
        // 'Error deleting recording '
        // 'segment: $e',
        // );
      }
    }

    try {
      final directory = job.finalFile.parent;

      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (e) {
      // debugPrint(
      // 'Error deleting recording '
      // 'temporary directory: $e',
      // );
    }
  }

  // ============================================================
  // DELETE EMPTY RECORDING DIRECTORY
  // ============================================================

  Future<void> _deleteCurrentTempDirectory() async {
    final directory = _recordingTempDirectory;

    if (directory == null) {
      return;
    }

    try {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    } catch (e) {
      // debugPrint(
      // 'Error deleting empty recording '
      // 'directory: $e',
      // );
    }
  }

  // ============================================================
  // UI TIMER
  // ============================================================

  void _startUiTimer() {
    _uiTimer?.cancel();

    _uiTimer = Timer.periodic(const Duration(seconds: 1), (_) {

      if (_isRecording) {
        updateStreamRecorderProgressNotifier();
      }
    });
  }

  void _stopUiTimer() {
    _uiTimer?.cancel();

    _uiTimer = null;
  }

  // ============================================================
  // DISPLAY TIMER
  // ============================================================

  String displayTimerProgress() {
    final d = _stopwatch.elapsed;

    if (d.inHours == 0) {
      final m = d.inMinutes.toString().padLeft(2, '0');

      final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');

      return '$m:$s';
    } else {
      final h = d.inHours.toString().padLeft(2, '0');

      final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');

      return '$h:$m';
    }
  }
}

