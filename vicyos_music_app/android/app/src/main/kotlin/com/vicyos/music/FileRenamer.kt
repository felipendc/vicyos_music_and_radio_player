package com.vicyos.music

import android.app.Activity
import android.content.ContentResolver
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.provider.MediaStore
import android.app.RecoverableSecurityException
import java.io.File

object FileRenamer {

    // Request code for permission to rename files on Android 10+
    const val REQUEST_RENAME_PERMISSION = 3001

    // Pending data for rename after permission
    private var pendingRenameCallback: ((Boolean) -> Unit)? = null
    private var pendingRenameUri: Uri? = null
    private var pendingRenameValues: ContentValues? = null
    private var pendingRenameResolver: ContentResolver? = null

    /**
     * Rename a media file given its old path and the new name (without extension).
     * Works for Audio, Video, and Downloads paths.
     */
    fun renameFile(
        context: Context,
        oldPath: String,
        newNameWithoutExt: String,
        callback: (Boolean) -> Unit
    ) {
        try {
            val oldFile = File(oldPath)
            if (!oldFile.exists()) {
                callback(false)
                return
            }

            val extension = oldFile.extension
            val newName = "$newNameWithoutExt.$extension"

            val resolver = context.contentResolver

            // Try Audio first
            var contentUri =
                queryMediaStore(resolver, MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, oldPath)
            // If not found, try Video
            if (contentUri == null) {
                contentUri =
                    queryMediaStore(resolver, MediaStore.Video.Media.EXTERNAL_CONTENT_URI, oldPath)
            }
            // If not found, try Downloads
            if (contentUri == null) {
                contentUri =
                    queryMediaStore(resolver, MediaStore.Downloads.EXTERNAL_CONTENT_URI, oldPath)
            }

            if (contentUri == null) {
//                println("File not found in MediaStore: $oldPath")
                callback(false)
                return
            }

            val values = ContentValues().apply {
                put(MediaStore.MediaColumns.DISPLAY_NAME, newName)
            }

            try {
                val rowsUpdated = resolver.update(contentUri, values, null, null)
                if (rowsUpdated > 0) {
                    val newPath = oldFile.parent + "/" + newName
//                    println("File renamed successfully! New path: $newPath")
                }
                callback(rowsUpdated > 0)

            } catch (e: RecoverableSecurityException) {
                // Save pending data to retry after permission
                pendingRenameUri = contentUri
                pendingRenameCallback = callback
                pendingRenameValues = values
                pendingRenameResolver = resolver

                val intentSender =
                    MediaStore.createWriteRequest(resolver, listOf(contentUri)).intentSender
                if (context is Activity) {
                    context.startIntentSenderForResult(
                        intentSender,
                        REQUEST_RENAME_PERMISSION,
                        null,
                        0,
                        0,
                        0,
                        null
                    )
                } else {
                    callback(false)
                }
            }

        } catch (e: Exception) {
            e.printStackTrace()
            callback(false)
        }
    }

    /**
     * Query a MediaStore URI (Audio, Video, Downloads) to find the content URI for a given file path.
     */
    private fun queryMediaStore(
        resolver: ContentResolver,
        mediaUri: Uri,
        filePath: String
    ): Uri? {
        val projection = arrayOf(MediaStore.MediaColumns._ID)
        val selection = "${MediaStore.MediaColumns.DATA}=?"
        val selectionArgs = arrayOf(filePath)

        resolver.query(mediaUri, projection, selection, selectionArgs, null)?.use { cursor ->
            if (cursor.moveToFirst()) {
                val id = cursor.getLong(cursor.getColumnIndexOrThrow(MediaStore.MediaColumns._ID))
                return Uri.withAppendedPath(mediaUri, id.toString())
            }
        }
        return null
    }

    /**
     * Call this from the Activity's onActivityResult to handle rename permission result.
     */
    fun handleRenameResult(requestCode: Int, resultCode: Int) {
        if (requestCode == REQUEST_RENAME_PERMISSION &&
            pendingRenameUri != null &&
            pendingRenameValues != null &&
            pendingRenameResolver != null
        ) {
            try {
                val rowsUpdated = pendingRenameResolver!!.update(
                    pendingRenameUri!!,
                    pendingRenameValues!!,
                    null,
                    null
                )
                if (rowsUpdated > 0) {
                    val oldFile = File(pendingRenameUri!!.path ?: "")
                    val newName =
                        pendingRenameValues!!.getAsString(MediaStore.MediaColumns.DISPLAY_NAME)
                    val newPath = oldFile.parent + "/" + newName
//                    println("File renamed successfully after permission! New path: $newPath")
                }
                pendingRenameCallback?.invoke(rowsUpdated > 0)
            } catch (e: Exception) {
                e.printStackTrace()
                pendingRenameCallback?.invoke(false)
            } finally {
                pendingRenameCallback = null
                pendingRenameUri = null
                pendingRenameValues = null
                pendingRenameResolver = null
            }
        }
    }
}