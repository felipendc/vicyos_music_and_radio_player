package com.vicyos.music

import android.app.Activity
import android.content.Intent
import androidx.documentfile.provider.DocumentFile
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class BackupExportHandler(
    private val activity: Activity
) : PluginRegistry.ActivityResultListener {

    private val channelName = "vicyos.backup.channel"
    private val requestCode = 9001

    private var pendingResult: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null
    private var pendingFileName: String? = null

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName
        ).setMethodCallHandler { call, result ->

            when (call.method) {
                "exportBackup" -> {
                    val bytes = call.argument<ByteArray>("bytes")
                    val fileName = call.argument<String>("fileName")

                    if (bytes == null || fileName == null) {
                        result.error(
                            "INVALID_ARGUMENTS",
                            "Bytes or file name not provided.",
                            null
                        )

                        return@setMethodCallHandler
                    }

                    pendingResult = result
                    pendingBytes = bytes
                    pendingFileName = fileName

                    val intent =
                        Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
                            addFlags(
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                                        Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION
                            )
                        }

                    activity.startActivityForResult(
                        intent,
                        requestCode
                    )
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ): Boolean {

        if (requestCode != this.requestCode) {
            return false
        }

        if (
            resultCode != Activity.RESULT_OK ||
            data?.data == null
        ) {
            pendingResult?.success(false)

            clearPendingData()

            return true
        }

        val treeUri = data.data!!
        val bytes = pendingBytes
        val fileName = pendingFileName

        if (
            bytes == null ||
            fileName == null
        ) {
            pendingResult?.error(
                "INVALID_DATA",
                "Backup data is missing.",
                null
            )

            clearPendingData()

            return true
        }

        try {
            val flags =
                data.flags and
                        (
                                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                                        Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                                )

            activity.contentResolver
                .takePersistableUriPermission(
                    treeUri,
                    flags
                )

            val directory =
                DocumentFile.fromTreeUri(
                    activity,
                    treeUri
                )

            if (
                directory == null ||
                !directory.canWrite()
            ) {
                pendingResult?.error(
                    "DIRECTORY_NOT_WRITABLE",
                    "The selected directory is not writable.",
                    null
                )

                clearPendingData()

                return true
            }

            // Remove an existing backup with the same name.
            directory
                .findFile(fileName)
                ?.delete()

            // Create the Vicyos backup file.
            val backupFile =
                directory.createFile(
                    "application/octet-stream",
                    fileName
                )

            if (backupFile == null) {
                pendingResult?.error(
                    "FILE_CREATION_FAILED",
                    "Could not create the backup file.",
                    null
                )

                clearPendingData()

                return true
            }

            // Write the backup data.
            activity.contentResolver
                .openOutputStream(
                    backupFile.uri
                )
                ?.use { outputStream ->
                    outputStream.write(bytes)
                }
                ?: throw IllegalStateException(
                    "Could not open output stream."
                )

            pendingResult?.success(true)

        } catch (e: Exception) {
            pendingResult?.error(
                "EXPORT_FAILED",
                e.message,
                null
            )
        }

        clearPendingData()

        return true
    }

    private fun clearPendingData() {
        pendingResult = null
        pendingBytes = null
        pendingFileName = null
    }
}