package com.vicyos.music

import android.media.AudioManager
import android.media.MediaMetadataRetriever
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import android.net.Uri
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import android.app.RecoverableSecurityException
import android.database.Cursor
import android.content.Intent
import android.app.Activity
import com.vicyos.music.MediaQueryHandler
import com.vicyos.music.MediaStoreMediaObserver
import com.vicyos.music.AudioOutputReceiver
import com.vicyos.music.AudioRouteCallback


class MyAudioActivity : AudioServiceActivity() {

    private val AUDIO_CHANNEL = "audioOutputChannel"
    private val MEDIASTORE_CHANNEL = "mediastore_music_changes"
    private val CHANNEL = "audio_metadata"
    private val CHANNEL_DELETE = "vicyos/delete_media_uri"

    private var audioRouteCallback: AudioRouteCallback? = null
    private var outputReceiver: AudioOutputReceiver? = null
    private var mediaStoreObserver: MediaStoreMediaObserver? = null
    private var pendingDeleteUri: Uri? = null
    private var pendingResult: MethodChannel.Result? = null

    private lateinit var backupExportHandler: BackupExportHandler

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // ----------------------------------------------
        //  MediaStore Query (Áudios + Vídeos) Handler
        // ----------------------------------------------
        MediaQueryHandler(this).register(flutterEngine)


        backupExportHandler = BackupExportHandler(this)
        backupExportHandler.register(flutterEngine)


        // --------------------------------
        //  Audio metadata (duration)
        // --------------------------------
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method == "getDuration") {
                val path = call.argument<String>("path")

                if (path.isNullOrEmpty()) {
                    result.success(0L)
                    return@setMethodCallHandler
                }

                try {
                    val retriever = MediaMetadataRetriever()
                    retriever.setDataSource(path)

                    val durationMs =
                        retriever.extractMetadata(
                            MediaMetadataRetriever.METADATA_KEY_DURATION
                        )?.toLong() ?: 0L

                    retriever.release()
                    result.success(durationMs)

                } catch (e: Exception) {
                    // Nunca quebra o Dart
                    result.success(0L)
                }
            } else {
                result.notImplemented()
            }
        }

        // --------------------------------
        //  Audio output listener
        // --------------------------------
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {

            override fun onListen(
                args: Any?,
                events: EventChannel.EventSink?
            ) {
                val audioManager =
                    getSystemService(AUDIO_SERVICE) as AudioManager

                // AudioDeviceCallback (API 23+)
                audioRouteCallback =
                    AudioRouteCallback(audioManager, events)

                audioRouteCallback?.start()

                // Legacy receiver (headset / BT / noisy)
                outputReceiver =
                    AudioOutputReceiver(
                        this@MyAudioActivity,
                        events
                    )

                outputReceiver?.startListening()
            }

            override fun onCancel(args: Any?) {
                audioRouteCallback?.stop()
                audioRouteCallback = null

                outputReceiver?.stopListening()
                outputReceiver = null
            }
        })

        // --------------------------------
        //  MediaStore listener
        // --------------------------------
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            MEDIASTORE_CHANNEL
        ).setStreamHandler(object : EventChannel.StreamHandler {

            override fun onListen(
                arguments: Any?,
                events: EventChannel.EventSink?
            ) {
                mediaStoreObserver =
                    MediaStoreMediaObserver(
                        contentResolver,
                        events
                    )

                mediaStoreObserver?.start()
            }

            override fun onCancel(arguments: Any?) {
                mediaStoreObserver?.stop()
                mediaStoreObserver = null
            }
        })

        // --------------------------------
        //  Delete a file
        // --------------------------------
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_DELETE
        ).setMethodCallHandler { call, result ->

            if (call.method == "deleteAudioByPath") {

                val path =
                    call.argument<String>("path") ?: ""

                val resolver = contentResolver

                val projection = arrayOf(
                    MediaStore.Audio.Media._ID
                )

                val selection =
                    MediaStore.Audio.Media.DATA + "=?"

                val selectionArgs =
                    arrayOf(path)

                val cursor: Cursor? =
                    resolver.query(
                        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                        projection,
                        selection,
                        selectionArgs,
                        null
                    )

                cursor?.use {

                    if (it.moveToFirst()) {

                        val id = it.getLong(0)

                        val uri =
                            Uri.withAppendedPath(
                                MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
                                id.toString()
                            )

                        try {

                            val deleted =
                                resolver.delete(
                                    uri,
                                    null,
                                    null
                                )

                            result.success(
                                deleted > 0
                            )

                        } catch (
                            e: android.app.RecoverableSecurityException
                        ) {

                            pendingDeleteUri = uri
                            pendingResult = result

                            val request =
                                MediaStore.createDeleteRequest(
                                    resolver,
                                    listOf(uri)
                                )

                            startIntentSenderForResult(
                                request.intentSender,
                                2001,
                                null,
                                0,
                                0,
                                0,
                                null
                            )
                        }

                    } else {
                        result.success(false)
                    }
                }

            } else {
                result.notImplemented()
            }
        }

        // --- End of Delete a file

        // -----------------------
        //  File renamer channel
        // -----------------------
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "file_renamer_channel"
        ).setMethodCallHandler { call, result ->

            if (call.method == "renameFile") {

                val oldPath =
                    call.argument<String>("oldPath") ?: ""

                val newNameWithoutExt =
                    call.argument<String>("newName") ?: ""

                FileRenamer.renameFile(
                    this,
                    oldPath,
                    newNameWithoutExt
                ) { success ->
                    result.success(success)
                }

            } else {
                result.notImplemented()
            }
        }
    }


    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
        super.onActivityResult(
            requestCode,
            resultCode,
            data
        )

        // Handle delete permission
        if (requestCode == 2001) {

            if (resultCode == Activity.RESULT_OK) {
                pendingResult?.success(true)
            } else {
                pendingResult?.success(false)
            }

            pendingResult = null
            pendingDeleteUri = null
        }

        // Handle rename permission
        if (
            requestCode ==
            FileRenamer.REQUEST_RENAME_PERMISSION
        ) {
            FileRenamer.handleRenameResult(
                requestCode,
                resultCode
            )
        }

        // Handle backup export
        backupExportHandler.onActivityResult(
            requestCode,
            resultCode,
            data
        )

        // --- end of onActivityResult
    }
}