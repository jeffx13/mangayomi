package app.tabiyomi

import android.Manifest
import android.app.ActivityManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.BitmapFactory
import android.net.ConnectivityManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.os.PowerManager
import android.provider.Settings
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// New chapter notifications; Dart does the looking (lib/services/new_chapters).
// The app asks ("idle") before it opens the database that has.
object NewChapters {
    private const val CHANNEL = "com.kodjodevf.mangayomi.notifications"
    private const val NOTIFICATIONS = "tabiyomi_new_chapters"
    private const val TAG = "new-chapters"
    private const val JOB = 1209
    private const val EVERY_MS = 60 * 60 * 1000L

    // Well under the ten minutes Android gives a job.
    private const val ROUND_SECONDS = 120
    private const val ACTION_SECONDS = 540

    // The notification a button was pressed on.
    private const val SHOWN = "newChapters.notification"

    private val handler = Handler(Looper.getMainLooper())
    private var activity: MainActivity? = null
    private var appChannel: MethodChannel? = null
    private var engine: FlutterEngine? = null
    private var engineChannel: MethodChannel? = null
    private var job: Pair<JobService, JobParameters>? = null

    // Buttons pressed that wait for an engine to do them.
    private val actions = mutableListOf<Pair<Map<String, Any>, () -> Unit>>()

    // The app's calls waiting for the other engine to be done.
    private val waiting = mutableListOf<MethodChannel.Result>()
    private var asking: MethodChannel.Result? = null

    fun attach(to: MainActivity, messenger: BinaryMessenger) {
        activity = to
        val context = to.applicationContext
        appChannel = MethodChannel(messenger, CHANNEL).also {
            it.setMethodCallHandler { call, result -> handle(context, call, result) }
        }
    }

    fun detach(from: MainActivity) {
        if (activity != from) return
        activity = null
        appChannel = null
        asking = null
        // The answer to a round went with the app's engine.
        if (engine == null) finish()
    }

    private fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "idle" -> {
                val busy = engineChannel ?: return result.success(null)
                waiting.add(result)
                busy.invokeMethod("stop", null)
                handler.postDelayed(::release, 10_000)
                return
            }
            "authorize" -> {
                val page = activity
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && page != null &&
                    context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                    PackageManager.PERMISSION_GRANTED
                ) {
                    asking?.success(false)
                    asking = result
                    return page.askForNotifications()
                }
                return result.success(allowed(context))
            }
            "blocked" -> return result.success(blocked(context))
            "post" -> post(context, call.arguments as Map<*, *>)
            // Android's launchers count the notifications.
            "badge" -> {}
            "withdraw" -> withdraw(context)
            "schedule" -> schedule(context, call.arguments == true)
            "openSettings" -> openSettings(context)
            else -> return result.notImplemented()
        }
        result.success(null)
    }

    fun answered(granted: Boolean) {
        asking?.success(granted)
        asking = null
    }

    private fun notifications(context: Context) =
        context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun allowed(context: Context): Boolean {
        val manager = notifications(context)
        if (!manager.areNotificationsEnabled()) return false
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            manager.getNotificationChannel(NOTIFICATIONS)?.importance !=
            NotificationManager.IMPORTANCE_NONE
    }

    private fun blocked(context: Context): String? {
        if (!allowed(context)) return "notifications"
        val activities = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val restricted = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P &&
            activities.isBackgroundRestricted
        return if (restricted) "refresh" else null
    }

    private fun openSettings(context: Context) {
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !allowed(context)) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName)
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                .setData(Uri.fromParts("package", context.packageName, null))
        }
        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    private fun post(context: Context, args: Map<*, *>) {
        val manager = notifications(context)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            // Listed without a sound.
            manager.createNotificationChannel(
                NotificationChannel(
                    NOTIFICATIONS, args["channel"] as? String ?: "",
                    NotificationManager.IMPORTANCE_LOW
                )
            )
        }
        val id = (System.currentTimeMillis() / 1000).toInt()
        val body = args["body"] as? String ?: ""
        val open = Intent(
            Intent.ACTION_VIEW, Uri.parse(args["link"] as? String ?: ""),
            context, MainActivity::class.java
        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        val notification = newNotification(context, NOTIFICATIONS)
                .setContentTitle(args["title"] as? String ?: "")
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setLargeIcon((args["image"] as? String)?.let(BitmapFactory::decodeFile))
                .setNumber(args["badge"] as? Int ?: 0)
                .setAutoCancel(true)
                .setContentIntent(opening(context, id, open))
        val chapters = (args["chapters"] as? List<*>).orEmpty()
            .map { (it as Number).toLong() }.toLongArray()
        for (button in (args["actions"] as? List<*>).orEmpty()) {
            val (name, title) = (button as Map<*, *>).let { it["id"] as String to it["title"] as String }
            val intent = if (name == "read") {
                // Reading opens the app.
                val read = Intent(
                    Intent.ACTION_VIEW, Uri.parse(args["read"] as? String ?: ""),
                    context, MainActivity::class.java
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK).putExtra(SHOWN, id)
                opening(context, id, read)
            } else {
                PendingIntent.getBroadcast(
                    context, id,
                    Intent(context, NewChapterActions::class.java)
                        .setAction(name)
                        // Tells the pending intents of two notifications apart.
                        .setData(Uri.parse("tabiyomi://notification/$id/$name"))
                        .putExtra("chapters", chapters)
                        .putExtra(SHOWN, id),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                )
            }
            @Suppress("DEPRECATION")
            notification.addAction(Notification.Action.Builder(0, title, intent).build())
        }
        manager.notify(TAG, id, notification.build())
    }

    private fun opening(context: Context, id: Int, intent: Intent) = PendingIntent.getActivity(
        context, id, intent,
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
    )

    // A button, unlike a tap, leaves its notification standing.
    fun pressed(context: Context, intent: Intent?) {
        val id = intent?.getIntExtra(SHOWN, 0) ?: return
        if (id != 0) notifications(context).cancel(TAG, id)
    }

    // A button that works without opening the app: the running app does it, else
    // a job does, which may take its time.
    fun act(context: Context, intent: Intent) {
        pressed(context, intent)
        val action = intent.action ?: return
        val chapters = intent.getLongArrayExtra("chapters") ?: return
        val extras = PersistableBundle()
        extras.putString("action", action)
        extras.putLongArray("chapters", chapters)
        val info = JobInfo.Builder(
            intent.dataString.hashCode(),
            ComponentName(context, NewChaptersJob::class.java)
        ).setExtras(extras)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            info.setExpedited(true)
        } else {
            info.setOverrideDeadline(0)
        }
        val jobs = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
        jobs.schedule(info.build())
    }

    private fun withdraw(context: Context) {
        val manager = notifications(context)
        for (shown in manager.activeNotifications) {
            if (shown.tag == TAG) manager.cancel(shown.tag, shown.id)
        }
    }

    // One that waits already is kept: a new one would start its hour again.
    private fun schedule(context: Context, on: Boolean) {
        val jobs = context.getSystemService(Context.JOB_SCHEDULER_SERVICE) as JobScheduler
        if (!on) return jobs.cancel(JOB)
        if (jobs.getPendingJob(JOB) != null) return
        val info = JobInfo.Builder(JOB, ComponentName(context, NewChaptersJob::class.java))
            .setPeriodic(EVERY_MS)
            .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
            .setPersisted(true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) info.setRequiresBatteryNotLow(true)
        jobs.schedule(info.build())
    }

    fun start(service: JobService, parameters: JobParameters): Boolean {
        parameters.extras.getString("action")?.let { return start(service, parameters, it) }
        val power = service.getSystemService(Context.POWER_SERVICE) as PowerManager
        if (power.isPowerSaveMode || engine != null) return false
        val network = service.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val round = mapOf(
            "seconds" to ROUND_SECONDS,
            "unmetered" to !network.isActiveNetworkMetered
        )
        job = service to parameters
        val app = appChannel
        if (app == null) {
            startEngine(service.applicationContext, round, ::finish)
        } else {
            app.invokeMethod("round", round, answered(::finish))
        }
        return true
    }

    private fun start(service: JobService, parameters: JobParameters, action: String): Boolean {
        val app = appChannel
        val request = mapOf(
            "action" to action,
            "chapters" to (parameters.extras.getLongArray("chapters")?.toList() ?: emptyList<Long>()),
            "seconds" to if (app == null) ACTION_SECONDS else 20
        )
        val done = { service.jobFinished(parameters, false) }
        if (app != null) {
            app.invokeMethod("act", request, answered(done))
        } else {
            actions.add(request to done)
            // A round under way makes room.
            if (engine == null) next(service.applicationContext) else stop()
        }
        return true
    }

    private fun answered(done: () -> Unit) = object : MethodChannel.Result {
        override fun success(result: Any?) = done()
        override fun error(code: String, message: String?, details: Any?) = done()
        override fun notImplemented() = done()
    }

    // Starts what waits, once no engine has the database.
    private fun next(context: Context) {
        if (engine != null) return
        val (request, done) = actions.removeFirstOrNull() ?: return release()
        val app = appChannel
        if (app == null) {
            startEngine(context, request, done)
        } else {
            app.invokeMethod("act", request, answered(done))
            next(context)
        }
    }

    private fun stop() {
        (engineChannel ?: appChannel)?.invokeMethod("stop", null)
    }

    fun stop(parameters: JobParameters) {
        if (parameters.jobId == JOB) job = null
        stop()
    }

    private fun finish() {
        job?.let { (service, parameters) -> service.jobFinished(parameters, false) }
        job = null
    }

    private fun startEngine(context: Context, request: Map<String, Any>, done: () -> Unit) {
        val engine = FlutterEngine(context)
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "request" -> result.success(request)
                "done" -> {
                    result.success(null)
                    // The database is closed by now.
                    handler.post {
                        this.engine = null
                        engineChannel = null
                        engine.destroy()
                        done()
                        next(context)
                    }
                }
                else -> handle(context, call, result)
            }
        }
        this.engine = engine
        engineChannel = channel
        engine.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                "package:mangayomi/background_check.dart", "backgroundCheck"
            )
        )
    }

    private fun release() {
        val calls = waiting.toList()
        waiting.clear()
        calls.forEach { it.success(null) }
    }
}

// The buttons of the notification that leave the app closed.
class NewChapterActions : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) = NewChapters.act(context, intent)
}

class NewChaptersJob : JobService() {
    override fun onStartJob(parameters: JobParameters) = NewChapters.start(this, parameters)

    override fun onStopJob(parameters: JobParameters): Boolean {
        NewChapters.stop(parameters)
        return false
    }
}
