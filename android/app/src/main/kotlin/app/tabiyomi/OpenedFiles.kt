package app.tabiyomi

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import kotlin.concurrent.thread

// Files opened from another app come through here into the app's own task, so
// no second copy of the app starts inside the other app's.
class OpenFileActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uri = intent?.data
        if (uri != null) {
            startActivity(
                Intent(this, MainActivity::class.java)
                    .setAction(Intent.ACTION_VIEW)
                    .setData(uri)
                    .addFlags(
                        Intent.FLAG_ACTIVITY_NEW_TASK or
                            Intent.FLAG_ACTIVITY_CLEAR_TOP or
                            Intent.FLAG_ACTIVITY_SINGLE_TOP or
                            Intent.FLAG_GRANT_READ_URI_PERMISSION
                    )
            )
        }
        finish()
    }
}

// Each opened file is copied into a folder of its own under cache/Opened, for
// Dart to take (lib/services/local_books/opened_files.dart).
object OpenedFiles {
    private var channel: MethodChannel? = null

    // Touched on the main thread only.
    private val waiting = mutableListOf<Map<String, String>>()

    fun connect(messenger: BinaryMessenger, pickVideos: (MethodChannel.Result) -> Unit) {
        channel = MethodChannel(messenger, "com.kodjodevf.mangayomi.opened_files").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(waiting.toList())
                    waiting.clear()
                } else if (call.method == "pick") {
                    pickVideos(result)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    fun open(activity: Activity, intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        val uri = intent.data ?: return
        // A path could name one of the app's own files.
        if (uri.scheme != "content") return
        // Coming back from the recent apps brings the old intent again.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val context = activity.applicationContext
        thread {
            // A film is played where it lies.
            val file = if (context.contentResolver.getType(uri)?.startsWith("video/") == true) {
                describe(context, uri)
            } else {
                copy(context, uri)
            }
            activity.runOnUiThread {
                waiting.add(file)
                channel?.invokeMethod("opened", null)
            }
        }
    }

    fun describe(context: Context, uri: Uri): Map<String, String> {
        var name = uri.lastPathSegment ?: "video"
        var size = 0L
        context.contentResolver.query(
            uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                cursor.getString(0)?.let { name = it }
                size = cursor.getLong(1)
            }
        }
        // A name without its ending would be taken for a book's.
        if (File(name).extension.isEmpty()) name = "$name.mp4"
        return mapOf("name" to name, "path" to uri.toString(), "size" to size.toString())
    }

    private fun copy(context: Context, uri: Uri): Map<String, String> {
        var name = uri.lastPathSegment ?: "file"
        return try {
            context.contentResolver.query(
                uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null
            )?.use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0)?.let { name = it }
            }
            // The other app chooses the name: only its last part is used.
            name = File(name).name
            if (name.isBlank() || name == "." || name == "..") name = "file"
            val folder = File(context.cacheDir, "Opened/${UUID.randomUUID()}")
            folder.mkdirs()
            val file = File(folder, name)
            context.contentResolver.openInputStream(uri)!!.use { input ->
                file.outputStream().use { input.copyTo(it) }
            }
            mapOf("name" to name, "path" to file.path)
        } catch (e: Exception) {
            mapOf("name" to name, "error" to (e.message ?: e.toString()))
        }
    }
}
