package app.tabiyomi

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaMetadata
import android.media.session.MediaSession
import android.media.session.PlaybackState
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.util.Log
import android.view.KeyEvent
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// NowPlaying in Dart, and what should pause it. PlaybackService keeps the app
// running meanwhile.
object NowPlaying {
    const val NOTIFICATION = 1208
    private const val CHANNEL = "tabiyomi_playback"

    // How long a pause keeps the app from being put to sleep.
    private const val PAUSE_MS = 10 * 60 * 1000L

    // How long the next video may take to claim what this one gave up.
    private const val NEXT_MS = 60 * 1000L

    private lateinit var context: Context
    private var messenger: BinaryMessenger? = null
    private var channel: MethodChannel? = null
    private val handler = Handler(Looper.getMainLooper())

    private var session: MediaSession? = null
    private var commands = emptySet<String>()
    private var skip = 10.0
    private var playing = false
    private var video = false

    // Pauses under a spoken direction, where Android lowers a film by itself.
    private var speech = true
    private var artworkKey: String? = null
    private var artwork: Bitmap? = null

    // The last one shown, which a service still starting has to show too.
    private var notification: Notification? = null
    private var service: PlaybackService? = null
    private var starting = false

    private var focus: AudioFocusRequest? = null
    private var focused = false
    private var lostForNow = false

    private val audio
        get() = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val notifications
        get() = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    // Without them a locked phone falls asleep between two chapters, or its
    // Wi-Fi does while a video loads.
    private val wakeLock by lazy {
        (context.getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "tabiyomi:playback")
            .apply { setReferenceCounted(false) }
    }

    @Suppress("DEPRECATION")
    private val wifiLock by lazy {
        (context.getSystemService(Context.WIFI_SERVICE) as WifiManager)
            .createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "tabiyomi:playback")
            .apply { setReferenceCounted(false) }
    }

    fun attach(app: Context, messenger: BinaryMessenger) {
        context = app.applicationContext
        this.messenger = messenger
        channel = MethodChannel(messenger, "com.kodjodevf.mangayomi.now_playing").also {
            it.setMethodCallHandler(::handle)
        }
    }

    // An app opened again at once is attached before the old one is let go.
    fun detach(from: BinaryMessenger) {
        if (messenger != from) return
        messenger = null
        channel = null
        end()
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "video" -> video = call.arguments == true
            "update" -> update(call.arguments as Map<*, *>)
            "clear" -> if (call.arguments == true) {
                handler.postDelayed(::end, NEXT_MS)
            } else {
                end()
            }
            // Read aloud gives the sound back once a pause has lasted.
            "spokenAudio" -> if (call.arguments == false && !playing) giveAudioBack()
            else -> return result.notImplemented()
        }
        result.success(null)
    }

    private fun send(name: String, value: Double? = null) {
        channel?.invokeMethod("command", mapOf("name" to name, "value" to value))
    }

    // A button of the notification or the lock screen.
    fun press(name: String) {
        send(name, if (name.startsWith("skip")) skip else null)
    }

    private fun update(args: Map<*, *>) {
        handler.removeCallbacksAndMessages(null)
        val session = session ?: open().also { session = it }
        commands = (args["commands"] as? List<*>).orEmpty().filterIsInstance<String>().toSet()
        skip = args["skip"] as? Double ?: 10.0
        val key = args["artworkKey"] as? String
        if (key != artworkKey) {
            artworkKey = key
            artwork = (args["artwork"] as? ByteArray)?.let(::decode)
        }
        val title = args["title"] as? String ?: ""
        val artist = args["artist"] as? String
        // None: a live stream, or speech, which has no timeline.
        val duration = (args["duration"] as? Double)?.takeIf { it > 0 }
        val rate = args["rate"] as? Double ?: 0.0
        playing = rate > 0
        val speech = !video || args["sound"] == true
        if (speech != this.speech) {
            this.speech = speech
            // Asked for anew, as what it now is.
            focused = false
        }
        val labels = args["labels"] as? Map<*, *> ?: emptyMap<Any, Any>()
        fun label(name: String) = labels[name] as? String ?: name

        val metadata = MediaMetadata.Builder()
            .putString(MediaMetadata.METADATA_KEY_TITLE, title)
            .putString(MediaMetadata.METADATA_KEY_ARTIST, artist)
        artwork?.let { metadata.putBitmap(MediaMetadata.METADATA_KEY_ALBUM_ART, it) }
        duration?.let { metadata.putLong(MediaMetadata.METADATA_KEY_DURATION, (it * 1000).toLong()) }
        session.setMetadata(metadata.build())

        var actions = PlaybackState.ACTION_PLAY or PlaybackState.ACTION_PAUSE or
            PlaybackState.ACTION_PLAY_PAUSE
        if ("seek" in commands && duration != null) {
            actions = actions or PlaybackState.ACTION_SEEK_TO
        }
        val state = PlaybackState.Builder().setActions(actions).setState(
            if (playing) PlaybackState.STATE_PLAYING else PlaybackState.STATE_PAUSED,
            ((args["position"] as? Double ?: 0.0) * 1000).toLong(),
            rate.toFloat()
        )
        val buttons = buttons()
        // Since Android 13 the first two stand beside play, the others after.
        for ((name, icon) in buttons.sortedBy { !it.first.startsWith("skip") }) {
            state.addCustomAction(name, label(name), icon)
        }
        session.setPlaybackState(state.build())
        session.isActive = true

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                NotificationChannel(
                    CHANNEL, label("channel"), NotificationManager.IMPORTANCE_LOW
                ).apply { setShowBadge(false) }
            )
        }
        val play = if (playing) {
            "pause" to R.drawable.playback_pause
        } else {
            "play" to R.drawable.playback_play
        }
        // Before Android 13 the notification's own buttons are the ones seen.
        val (back, forward) = buttons.partition {
            it.first == "previous" || it.first == "skipBackward"
        }
        val own = back + play + forward
        val builder = newNotification(context, CHANNEL)
            .setContentTitle(title)
            .setContentText(artist)
            .setLargeIcon(artwork)
            .setContentIntent(openApp())
            .setCategory(Notification.CATEGORY_TRANSPORT)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setShowWhen(false)
            .setOngoing(playing)
            .setStyle(
                Notification.MediaStyle()
                    .setMediaSession(session.sessionToken)
                    .setShowActionsInCompactView(
                        *own.indices.filter {
                            own[it] == play || own[it].first.startsWith("skip")
                        }.toIntArray()
                    )
            )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        for ((name, icon) in own) {
            builder.addAction(
                Notification.Action.Builder(
                    Icon.createWithResource(context, icon), label(name), pressing(name)
                ).build()
            )
        }
        notification = builder.build()
        if (playing) goOn() else rest()
    }

    // In the order of a player's bar, without play, which goes in the middle.
    private fun buttons(): List<Pair<String, Int>> = listOfNotNull(
        ("previous" to R.drawable.playback_previous).takeIf { "previous" in commands },
        ("skipBackward" to R.drawable.playback_back).takeIf { "skip" in commands },
        ("skipForward" to R.drawable.playback_forward).takeIf { "skip" in commands },
        ("next" to R.drawable.playback_next).takeIf { "next" in commands },
    )

    private fun openApp(): PendingIntent = PendingIntent.getActivity(
        context, 0, context.packageManager.getLaunchIntentForPackage(context.packageName)!!,
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    )

    private fun pressing(name: String): PendingIntent = PendingIntent.getBroadcast(
        context, 0, Intent(context, PlaybackButtons::class.java).setAction(name),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    )

    // Small enough for the lock screen, however large the cover is.
    private fun decode(bytes: ByteArray): Bitmap? {
        val options = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
        var sample = 1
        while (maxOf(options.outWidth, options.outHeight) / sample > 1024) sample *= 2
        return BitmapFactory.decodeByteArray(
            bytes, 0, bytes.size, BitmapFactory.Options().apply { inSampleSize = sample }
        )
    }

    private fun open(): MediaSession {
        context.registerReceiver(unplugged, IntentFilter(AudioManager.ACTION_AUDIO_BECOMING_NOISY))
        return MediaSession(context, "Tabiyomi").apply {
            setCallback(callback, handler)
            setSessionActivity(openApp())
        }
    }

    private val callback = object : MediaSession.Callback() {
        override fun onPlay() = send("play")
        override fun onPause() = send("pause")
        override fun onStop() = send("pause")
        override fun onSeekTo(position: Long) = send("seek", position / 1000.0)
        override fun onCustomAction(action: String, extras: Bundle?) = press(action)

        // Next and previous are not among the actions, where they would take
        // the places beside play; headphones send them all the same.
        override fun onMediaButtonEvent(intent: Intent): Boolean {
            @Suppress("DEPRECATION")
            val event = intent.getParcelableExtra<KeyEvent>(Intent.EXTRA_KEY_EVENT)
            val name = when (event?.keyCode) {
                KeyEvent.KEYCODE_MEDIA_NEXT -> "next"
                KeyEvent.KEYCODE_MEDIA_PREVIOUS -> "previous"
                KeyEvent.KEYCODE_MEDIA_FAST_FORWARD,
                KeyEvent.KEYCODE_MEDIA_SKIP_FORWARD -> "skipForward"
                KeyEvent.KEYCODE_MEDIA_REWIND,
                KeyEvent.KEYCODE_MEDIA_SKIP_BACKWARD -> "skipBackward"
                else -> return super.onMediaButtonEvent(intent)
            }
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) press(name)
            return true
        }
    }

    private val unplugged = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = send("routeLost")
    }

    private fun goOn() {
        wakeLock.acquire()
        wifiLock.acquire()
        service?.let {
            takeAudio()
            return it.show(notification!!)
        }
        if (starting) return
        val intent = Intent(context, PlaybackService::class.java)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
            starting = true
        } catch (e: IllegalStateException) {
            // Refused to an app that is behind others: it plays for as long as
            // Android lets it run.
            Log.w("NowPlaying", "no playback service", e)
            takeAudio()
        }
    }

    private fun rest() {
        letGo()
        service?.show(notification!!) ?: return
        handler.postDelayed(PAUSE_MS) {
            service?.stop(keep = true)
            service = null
        }
    }

    private fun letGo() {
        if (wakeLock.isHeld) wakeLock.release()
        if (wifiLock.isHeld) wifiLock.release()
    }

    fun started(playback: PlaybackService) {
        starting = false
        // Android ends an app whose service shows nothing after such a start.
        playback.show(notification!!)
        if (session == null) return playback.stop(keep = false)
        service = playback
        // Since Android 15 only an app on the screen or with such a service is
        // given the sound.
        if (playing) takeAudio() else rest()
    }

    fun stopped(playback: PlaybackService) {
        if (service == playback) service = null
    }

    fun end() {
        handler.removeCallbacksAndMessages(null)
        playing = false
        val session = session ?: return
        NowPlaying.session = null
        session.release()
        context.unregisterReceiver(unplugged)
        letGo()
        giveAudioBack()
        artworkKey = null
        artwork = null
        service?.stop(keep = false)
        service = null
        notifications.cancel(NOTIFICATION)
    }

    private fun takeAudio() {
        if (focused && !lostForNow) return
        lostForNow = false
        val answer = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_MEDIA)
                        .setContentType(
                            if (speech) AudioAttributes.CONTENT_TYPE_SPEECH
                            else AudioAttributes.CONTENT_TYPE_MOVIE
                        )
                        .build()
                )
                .setWillPauseWhenDucked(speech)
                .setOnAudioFocusChangeListener(onFocus, handler)
                .build()
            focus = request
            audio.requestAudioFocus(request)
        } else {
            @Suppress("DEPRECATION")
            audio.requestAudioFocus(
                onFocus, AudioManager.STREAM_MUSIC, AudioManager.AUDIOFOCUS_GAIN
            )
        }
        focused = answer == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        // During a call.
        if (!focused) lost()
    }

    private fun giveAudioBack() {
        if (!focused) return
        focused = false
        lostForNow = false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let(audio::abandonAudioFocusRequest)
        } else {
            @Suppress("DEPRECATION")
            audio.abandonAudioFocus(onFocus)
        }
    }

    // To another player, for good: it goes on only when asked to.
    private fun lost() {
        lostForNow = false
        send("interrupted")
        send("interruptionEnded")
    }

    private val onFocus = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            AudioManager.AUDIOFOCUS_GAIN -> if (lostForNow) {
                lostForNow = false
                send("resume")
            }
            AudioManager.AUDIOFOCUS_LOSS -> {
                focused = false
                lost()
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                lostForNow = true
                send("interrupted")
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> if (speech) {
                lostForNow = true
                send("interrupted")
            }
        }
    }
}

fun newNotification(context: Context, channel: String): Notification.Builder {
    @Suppress("DEPRECATION")
    val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Notification.Builder(context, channel)
    } else {
        Notification.Builder(context)
    }
    return builder.setSmallIcon(R.drawable.notification)
}

// Keeps the app running while it plays with nothing of it on the screen.
class PlaybackService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        NowPlaying.started(this)
        return START_NOT_STICKY
    }

    fun show(notification: Notification) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                NowPlaying.NOTIFICATION, notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK
            )
        } else {
            startForeground(NowPlaying.NOTIFICATION, notification)
        }
    }

    // [keep] leaves the notification, to go on from.
    fun stop(keep: Boolean) {
        stopForeground(if (keep) STOP_FOREGROUND_DETACH else STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    // The app was swiped away. What it played goes on in the process, which
    // Android leaves running for this service, with nothing left to stop it.
    override fun onTaskRemoved(rootIntent: Intent?) {
        NowPlaying.end()
        stop(keep = false)
        Handler(Looper.getMainLooper()).postDelayed(500) { Process.killProcess(Process.myPid()) }
    }

    override fun onDestroy() {
        NowPlaying.stopped(this)
        super.onDestroy()
    }
}

// The notification's buttons.
class PlaybackButtons : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        intent.action?.let(NowPlaying::press)
    }
}

private fun Handler.postDelayed(ms: Long, action: () -> Unit) = postDelayed(action, ms)
