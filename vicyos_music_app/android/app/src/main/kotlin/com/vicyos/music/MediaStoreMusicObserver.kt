package com.vicyos.music

import android.content.ContentResolver
import android.database.ContentObserver
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import io.flutter.plugin.common.EventChannel

class MediaStoreMediaObserver(
    private val contentResolver: ContentResolver,
    private val events: EventChannel.EventSink?
) {

    private val handler = Handler(Looper.getMainLooper())

    // path -> title
    private var lastSnapshot: Map<String, String> = emptyMap()

    private val observer = object : ContentObserver(handler) {
        override fun onChange(selfChange: Boolean, uri: android.net.Uri?) {
            super.onChange(selfChange, uri)
            processChanges()
        }
    }

    fun start() {
        lastSnapshot = queryAllMediaPathsWithTitle()

        // Observe audio changes
        contentResolver.registerContentObserver(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            true,
            observer
        )

        // Observe video changes
        contentResolver.registerContentObserver(
            MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
            true,
            observer
        )
    }

    fun stop() {
        contentResolver.unregisterContentObserver(observer)
    }

    private fun processChanges() {
        val currentSnapshot = queryAllMediaPathsWithTitle()

        val oldPaths = lastSnapshot.keys
        val newPaths = currentSnapshot.keys

        // Added and removed files
        val added = newPaths - oldPaths
        val removed = oldPaths - newPaths

        // Detect renamed files (same path, title changed)
        val renamed = mutableListOf<Map<String, String>>()
        for ((path, newTitle) in currentSnapshot) {
            val oldTitle = lastSnapshot[path]
            if (oldTitle != null && oldTitle != newTitle) {
                renamed.add(
                    mapOf(
                        "path" to path,
                        "oldTitle" to oldTitle,
                        "newTitle" to newTitle
                    )
                )
            }
        }

        lastSnapshot = currentSnapshot

        if (added.isNotEmpty() || removed.isNotEmpty() || renamed.isNotEmpty()) {
            events?.success(
                mapOf(
                    "type" to "MEDIASTORE_UPDATED",
                    "added" to added.toList(),
                    "removed" to removed.toList(),
                    "renamed" to renamed
                )
            )
        }
    }

    private fun queryAllMediaPathsWithTitle(): Map<String, String> {
        val map = mutableMapOf<String, String>()

        // AUDIO QUERY
        val audioProjection = arrayOf(
            MediaStore.Audio.Media.DATA,
            MediaStore.Audio.Media.TITLE
        )

        val audioCursor = contentResolver.query(
            MediaStore.Audio.Media.EXTERNAL_CONTENT_URI,
            audioProjection,
            null,
            null,
            null
        )

        audioCursor?.use {
            while (it.moveToNext()) {
                val path = it.getString(0)
                val title = it.getString(1)
                map[path] = title
            }
        }

        // VIDEO QUERY
        val videoProjection = arrayOf(
            MediaStore.Video.Media.DATA,
            MediaStore.Video.Media.TITLE
        )

        val videoCursor = contentResolver.query(
            MediaStore.Video.Media.EXTERNAL_CONTENT_URI,
            videoProjection,
            null,
            null,
            null
        )

        videoCursor?.use {
            while (it.moveToNext()) {
                val path = it.getString(0)
                val title = it.getString(1)
                map[path] = title
            }
        }

        return map
    }
}