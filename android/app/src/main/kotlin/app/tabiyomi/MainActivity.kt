package app.tabiyomi

import androidx.annotation.NonNull
import libmtorrentserver.Libmtorrentserver
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import io.flutter.embedding.android.FlutterFragmentActivity
import androidx.core.content.FileProvider
import android.Manifest
import android.app.UiModeManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.content.res.Configuration
import android.graphics.drawable.Icon
import android.provider.Settings
import android.view.KeyEvent
import android.view.WindowManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.activity.result.contract.ActivityResultContracts
import java.io.File

class MainActivity: FlutterFragmentActivity() {

    // The reader takes the volume keys while it asks to (see VolumeKeys on
    // the Dart side): each press goes to Flutter and the volume stays put.
    private var volumeKeysChannel: MethodChannel? = null
    private var interceptVolumeKeys = false

    // The default first, each a launcher alias. A choice waits until the app
    // leaves the screen: turning off the alias it was opened from can close it.
    private val iconColors = listOf("blue", "red", "persimmon", "pine")
    private var pendingIcon: String? = null

    // What the menu of the app's icon says, and where it leads.
    private var iconMenu: Pair<String, String>? = null

    private val notificationsAsked =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) {
            NewChapters.answered(it)
        }

    private var videosAsked: MethodChannel.Result? = null
    private val videosPicked =
        registerForActivityResult(ActivityResultContracts.OpenMultipleDocuments()) { uris ->
            videosAsked?.success(uris.map { OpenedFiles.describe(applicationContext, it) })
            videosAsked = null
        }

    private fun pickVideos(result: MethodChannel.Result) {
        videosAsked?.success(emptyList<Map<String, String>>())
        videosAsked = result
        videosPicked.launch(arrayOf("video/*"))
    }

    fun askForNotifications() =
        notificationsAsked.launch(Manifest.permission.POST_NOTIFICATIONS)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) {
            OpenedFiles.open(this, intent)
            NewChapters.pressed(this, intent)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        OpenedFiles.open(this, intent)
        NewChapters.pressed(this, intent)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        OpenedFiles.connect(flutterEngine.dartExecutor.binaryMessenger, ::pickVideos)
        NowPlaying.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        NewChapters.attach(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.libmtorrentserver",
            StandardMethodCodec.INSTANCE,
            flutterEngine.dartExecutor.binaryMessenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    val config = call.argument<String>("config")
                    try {
                        val port = Libmtorrentserver.start(config)
                        result.success(port)
                    } catch (e: Exception) {
                        result.error("ERROR", e.message, null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.apk_install",
            StandardMethodCodec.INSTANCE,
            flutterEngine.dartExecutor.binaryMessenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "installApk" -> {
                    val filePath = call.argument<String>("filePath")
                    installApk(filePath)
                    result.success(null)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        volumeKeysChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.volume_keys"
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "enable" -> {
                        interceptVolumeKeys = true
                        result.success(null)
                    }
                    "disable" -> {
                        interceptVolumeKeys = false
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // The readers' screen brightness: this window's only, so the system
        // setting is left alone and comes back with "reset".
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.screen_brightness"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "set" -> {
                    val value = (call.arguments as? Double)?.toFloat()
                    if (value != null) setWindowBrightness(value.coerceIn(0.01f, 1f))
                    result.success(null)
                }
                "get" -> result.success(currentBrightness())
                "reset" -> {
                    setWindowBrightness(WindowManager.LayoutParams.BRIGHTNESS_OVERRIDE_NONE)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        // Secure screen: the window is left out of screenshots, recordings
        // and the recent apps preview.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.secure_screen"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "set" -> {
                    val secure = call.arguments as? Boolean ?: false
                    runOnUiThread {
                        if (secure) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.app_icon"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "get" -> result.success(pendingIcon ?: enabledIcon())
                "set" -> {
                    val color = call.arguments as? String
                    if (color in iconColors) {
                        pendingIcon = color
                        result.success(null)
                    } else {
                        result.error("arguments", "no such icon: $color", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // The player's landscape, which Flutter's own requests can't ask for:
        // turned by the sensor under the rotation lock, or held where it is.
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.device_orientation"
        ).setMethodCallHandler { call, result ->
            val orientation = when (call.method) {
                "sensorLandscape" -> ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
                "locked" -> ActivityInfo.SCREEN_ORIENTATION_LOCKED
                else -> null
            }
            if (orientation == null) {
                result.notImplemented()
            } else {
                requestedOrientation = orientation
                result.success(null)
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.icon_menu"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "offer" -> {
                    iconMenu = call.argument<String>("title")!! to call.argument<String>("link")!!
                    offerIconMenu()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.kodjodevf.mangayomi.device",
            StandardMethodCodec.INSTANCE
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isTv" -> {
                    result.success(isTvDevice())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    // The app's page is closed, and the Dart behind these with it.
    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        NowPlaying.detach(flutterEngine.dartExecutor.binaryMessenger)
        NewChapters.detach(this)
        super.cleanUpFlutterEngine(flutterEngine)
    }

    // A menu belongs to one launcher alias, so each icon color needs its own.
    private fun offerIconMenu() {
        val (title, link) = iconMenu ?: return
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        try {
            getSystemService(ShortcutManager::class.java)?.dynamicShortcuts = listOf(
                ShortcutInfo.Builder(this, "continue")
                    .setShortLabel(title)
                    .setIcon(Icon.createWithResource(this, R.drawable.shortcut_continue))
                    .setActivity(launcherAlias(enabledIcon()))
                    .setIntent(
                        Intent(Intent.ACTION_VIEW, Uri.parse(link), this, MainActivity::class.java)
                    )
                    .build()
            )
        } catch (e: RuntimeException) {
            Log.w("MainActivity", "no icon menu", e)
        }
    }

    private fun launcherAlias(color: String) = ComponentName(
        packageName,
        MainActivity::class.java.name.removeSuffix("MainActivity") +
            "Launcher" + color.replaceFirstChar { it.uppercase() }
    )

    // Untouched, the aliases are as the manifest has them: blue alone.
    private fun enabledIcon(): String = iconColors.firstOrNull {
        packageManager.getComponentEnabledSetting(launcherAlias(it)) ==
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
    } ?: iconColors.first()

    override fun onStop() {
        super.onStop()
        val chosen = pendingIcon ?: return
        pendingIcon = null
        // The new one first, so there is never no icon at all.
        for (color in listOf(chosen) + (iconColors - chosen)) {
            packageManager.setComponentEnabledSetting(
                launcherAlias(color),
                if (color == chosen) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
                else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP
            )
        }
        offerIconMenu()
    }

    // The window's own brightness when one is set, else the system's.
    private fun currentBrightness(): Double {
        val own = window.attributes.screenBrightness
        if (own >= 0f) return own.toDouble()
        return try {
            val system = Settings.System.getInt(
                contentResolver,
                Settings.System.SCREEN_BRIGHTNESS
            )
            (system / 255.0).coerceIn(0.0, 1.0)
        } catch (e: Settings.SettingNotFoundException) {
            0.5
        }
    }

    private fun setWindowBrightness(value: Float) {
        runOnUiThread {
            val attributes = window.attributes
            attributes.screenBrightness = value
            window.attributes = attributes
        }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val keyCode = event.keyCode
        if (interceptVolumeKeys &&
            (keyCode == KeyEvent.KEYCODE_VOLUME_UP || keyCode == KeyEvent.KEYCODE_VOLUME_DOWN)
        ) {
            // One page per press: the first down, not the repeats of a held
            // key nor the up. Both are consumed so the volume does not move.
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) {
                volumeKeysChannel?.invokeMethod(
                    "press",
                    if (keyCode == KeyEvent.KEYCODE_VOLUME_UP) "up" else "down"
                )
            }
            return true
        }
        return super.dispatchKeyEvent(event)
    }

    // Kept strict so a phone is never taken for a TV: it has neither sign.
    private fun isTvDevice(): Boolean {
        val uiModeManager = getSystemService(Context.UI_MODE_SERVICE) as? UiModeManager
        if (uiModeManager?.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION) {
            return true
        }
        return packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
    }

    private fun installApk(filePath: String?) {
        if (filePath == null) return
        val file = File(filePath)
        val intent = Intent(Intent.ACTION_VIEW)
        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_GRANT_READ_URI_PERMISSION)
        val apkUri: Uri = FileProvider.getUriForFile(this, "$packageName.fileprovider", file)
        intent.setDataAndType(apkUri, "application/vnd.android.package-archive")
        startActivity(intent)
    }
}
