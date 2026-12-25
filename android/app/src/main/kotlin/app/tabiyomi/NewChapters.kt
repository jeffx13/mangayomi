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

    private val handler = Handler(Looper.getMainLooper())
    private var activity: MainActivity? = null
    private var appChannel: MethodChannel? = null
    private var engine: FlutterEngine? = null
    private var engineChannel: MethodChannel? = null
    private var job: Pair<JobService, JobParameters>? = null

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
        manager.notify(
            TAG, id,
            newNotification(context, NOTIFICATIONS)
                .setContentTitle(args["title"] as? String ?: "")
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setLargeIcon((args["image"] as? String)?.let(BitmapFactory::decodeFile))
                .setNumber(args["badge"] as? Int ?: 0)
                .setAutoCancel(true)
                .setContentIntent(
                    PendingIntent.getActivity(
                        context, id, open,
                        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
                    )
                )
                .build()
        )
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
            startEngine(service.applicationContext, round)
        } else {
            app.invokeMethod("round", round, object : MethodChannel.Result {
                override fun success(result: Any?) = finish()
                override fun error(code: String, message: String?, details: Any?) = finish()
                override fun notImplemented() = finish()
            })
        }
        return true
    }

    fun stop() {
        job = null
        (engineChannel ?: appChannel)?.invokeMethod("stop", null)
    }

    private fun finish() {
        job?.let { (service, parameters) -> service.jobFinished(parameters, false) }
        job = null
    }

    private fun startEngine(context: Context, round: Map<String, Any>) {
        val engine = FlutterEngine(context)
        val channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "request" -> result.success(round)
                "done" -> {
                    result.success(null)
                    // The database is closed by now.
                    handler.post {
                        this.engine = null
                        engineChannel = null
                        engine.destroy()
                        release()
                        finish()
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

class NewChaptersJob : JobService() {
    override fun onStartJob(parameters: JobParameters) = NewChapters.start(this, parameters)

    override fun onStopJob(parameters: JobParameters): Boolean {
        NewChapters.stop()
        return false
    }
}
