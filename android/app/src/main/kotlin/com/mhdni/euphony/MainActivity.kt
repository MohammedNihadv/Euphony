package com.mhdni.euphony

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream

// AudioServiceActivity, not FlutterActivity: audio_service routes media button
// intents and service reconnection through it. With a plain FlutterActivity the
// notification and lock-screen controls never reach the app.
class MainActivity : AudioServiceActivity() {
    private var pendingPickResult: MethodChannel.Result? = null
    private var pendingCreateResult: MethodChannel.Result? = null
    private var pendingCreateBytes: ByteArray? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mhdni.euphony/export")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "writeToContentUri" -> {
                        val uriString = call.argument<String>("uri")
                        val sourcePath = call.argument<String>("sourcePath")
                        if (uriString != null && sourcePath != null) {
                            try {
                                val uri = Uri.parse(uriString)
                                val sourceFile = File(sourcePath)
                                contentResolver.openOutputStream(uri)?.use { outputStream ->
                                    FileInputStream(sourceFile).use { inputStream ->
                                        inputStream.copyTo(outputStream)
                                    }
                                }
                                result.success(true)
                            } catch (e: Exception) {
                                result.error("ERROR", "Failed to write to URI: ${e.message}", null)
                            }
                        } else {
                            result.error("INVALID_ARGUMENTS", "uri or sourcePath is null", null)
                        }
                    }

                    // Storage Access Framework (SAF) picker: works on all Android versions
                    // without requiring READ_EXTERNAL_STORAGE / READ_MEDIA_* permissions.
                    "pickDocument" -> {
                        if (pendingPickResult != null) {
                            result.error("ALREADY_ACTIVE", "A file picker is already open", null)
                            return@setMethodCallHandler
                        }
                        pendingPickResult = result
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = call.argument<String>("mimeType") ?: "*/*"
                        }
                        startActivityForResult(intent, REQUEST_PICK_DOCUMENT)
                    }

                    "createDocument" -> {
                        if (pendingCreateResult != null) {
                            result.error("ALREADY_ACTIVE", "A save dialog is already open", null)
                            return@setMethodCallHandler
                        }
                        val fileName = call.argument<String>("fileName") ?: "backup"
                        val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                        pendingCreateBytes = call.argument<ByteArray>("bytes")
                        pendingCreateResult = result
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = mimeType
                            putExtra(Intent.EXTRA_TITLE, fileName)
                        }
                        startActivityForResult(intent, REQUEST_CREATE_DOCUMENT)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_PICK_DOCUMENT) {
            val callback = pendingPickResult ?: return
            pendingPickResult = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                callback.success(null)
                return
            }
            val uri = data.data!!
            try {
                val displayName = queryDisplayName(uri) ?: "imported_file"
                val safeName = displayName.replace(Regex("[^A-Za-z0-9._-]"), "_")
                val tempFile = File(cacheDir, "saf_${System.currentTimeMillis()}_$safeName")
                contentResolver.openInputStream(uri)?.use { input ->
                    FileOutputStream(tempFile).use { output ->
                        input.copyTo(output)
                    }
                } ?: run {
                    callback.error("READ_FAILED", "Could not open selected document", null)
                    return
                }
                callback.success(
                    mapOf(
                        "path" to tempFile.absolutePath,
                        "name" to displayName,
                    )
                )
            } catch (e: Exception) {
                callback.error("PICK_ERROR", e.message, null)
            }
        } else if (requestCode == REQUEST_CREATE_DOCUMENT) {
            val callback = pendingCreateResult ?: return
            val bytes = pendingCreateBytes
            pendingCreateResult = null
            pendingCreateBytes = null
            if (resultCode != Activity.RESULT_OK || data?.data == null) {
                callback.success(null)
                return
            }
            val uri = data.data!!
            try {
                if (bytes != null) {
                    contentResolver.openOutputStream(uri)?.use { output ->
                        output.write(bytes)
                        output.flush()
                    } ?: run {
                        callback.error("WRITE_FAILED", "Could not open output document", null)
                        return
                    }
                }
                callback.success(uri.toString())
            } catch (e: Exception) {
                callback.error("SAVE_ERROR", e.message, null)
            }
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val idx = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (idx >= 0) return cursor.getString(idx)
                }
            }
        return null
    }

    companion object {
        private const val REQUEST_PICK_DOCUMENT = 9001
        private const val REQUEST_CREATE_DOCUMENT = 9002
    }
}
