package com.vicyos.music

import android.database.Cursor
import android.provider.MediaStore
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MediaQueryHandler(private val context: Context) {

    private val CHANNEL = "media.query.channel"

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "getAudiosAndVideos" -> {
                    result.success(getMediaFiles())
                }

                "getAudiosAndVideosFromM3uList" -> {
                    val paths = call.argument<List<String>>("paths")

                    if (paths == null) {
                        result.error(
                            "INVALID_PATHS",
                            "The paths list was not provided.",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    result.success(
                        getMediaFilesFromM3uList(paths)
                    )
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun getMediaFiles(): List<Map<String, Any?>> {
        val list = mutableListOf<Map<String, Any?>>()

        val projection = arrayOf(
            MediaStore.MediaColumns.DATA,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.MIME_TYPE,
            MediaStore.Video.Media.DURATION,
        )

        val uri = MediaStore.Files.getContentUri("external")

        val selection =
            "${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_AUDIO} OR " +
                    "${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO}"

        val cursor: Cursor? = context.contentResolver.query(
            uri,
            projection,
            selection,
            null,
            MediaStore.MediaColumns.DATE_ADDED + " DESC"
        )

        cursor?.use {

            val idxPath = it.getColumnIndexOrThrow(MediaStore.MediaColumns.DATA)
            val idxName = it.getColumnIndexOrThrow(MediaStore.MediaColumns.DISPLAY_NAME)
            val idxSize = it.getColumnIndexOrThrow(MediaStore.MediaColumns.SIZE)
            val idxMime = it.getColumnIndexOrThrow(MediaStore.MediaColumns.MIME_TYPE)
            val idxDuration = it.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)

            while (it.moveToNext()) {

                list.add(
                    mapOf(
                        "path" to it.getString(idxPath),
                        "name" to it.getString(idxName),
                        "sizeBytes" to it.getLong(idxSize),
                        "mime" to it.getString(idxMime),
                        "durationMs" to it.getLong(idxDuration),
                        "albumArt" to null
                    )
                )
            }
        }

        return list
    }

    private fun getMediaFilesFromM3uList(
        paths: List<String>
    ): List<Map<String, Any?>> {

        if (paths.isEmpty()) {
            return emptyList()
        }

        val list = mutableListOf<Map<String, Any?>>()

        val projection = arrayOf(
            MediaStore.MediaColumns.DATA,
            MediaStore.MediaColumns.DISPLAY_NAME,
            MediaStore.MediaColumns.SIZE,
            MediaStore.MediaColumns.MIME_TYPE,
            MediaStore.Video.Media.DURATION,
        )

        val uri = MediaStore.Files.getContentUri("external")

        // Creates:
        // DATA IN (?, ?, ?, ...)
        val placeholders = paths.joinToString(",") { "?" }

        val selection =
            "${MediaStore.MediaColumns.DATA} IN ($placeholders) AND (" +
                    "${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_AUDIO} OR " +
                    "${MediaStore.Files.FileColumns.MEDIA_TYPE}=${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO}" +
                    ")"

        val selectionArgs = paths.toTypedArray()

        val cursor: Cursor? = context.contentResolver.query(
            uri,
            projection,
            selection,
            selectionArgs,
            null
        )

        cursor?.use {

            val idxPath =
                it.getColumnIndexOrThrow(MediaStore.MediaColumns.DATA)

            val idxName =
                it.getColumnIndexOrThrow(MediaStore.MediaColumns.DISPLAY_NAME)

            val idxSize =
                it.getColumnIndexOrThrow(MediaStore.MediaColumns.SIZE)

            val idxMime =
                it.getColumnIndexOrThrow(MediaStore.MediaColumns.MIME_TYPE)

            val idxDuration =
                it.getColumnIndexOrThrow(MediaStore.Video.Media.DURATION)


            while (it.moveToNext()) {

                list.add(
                    mapOf(
                        "path" to it.getString(idxPath),
                        "name" to it.getString(idxName),
                        "sizeBytes" to it.getLong(idxSize),
                        "mime" to it.getString(idxMime),
                        "durationMs" to it.getLong(idxDuration),
                        "albumArt" to null
                    )
                )
            }
        }

        return list
    }
}