package io.github.soloak21.kise

import android.Manifest
import android.app.backup.BackupManager
import android.content.ClipData
import android.content.ClipDescription
import android.content.ClipboardManager
import android.content.Context
import android.os.PersistableBundle
import android.content.Intent
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.Telephony
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.renderer.FlutterUiDisplayListener
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.KeyStore
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * All native code of the app lives here and in SmsAlerts.kt: SMS reading, the
 * Keystore key wrapper, the biometric prompt, Storage Access Framework files, SMS alerts
 * and the file that Android's own backup copies to the user's Google account.
 * The app has no INTERNET permission, so none of this can send anything anywhere.
 */
class MainActivity : FlutterFragmentActivity() {
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    private var pending: MethodChannel.Result? = null
    private var pendingBytes: ByteArray? = null

    private var channel: MethodChannel? = null

    // READ_SMS and RECEIVE_SMS are one permission group: the user sees a single dialog.
    private val smsPermission =
        registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { finish(hasSms()) }

    private val alertPermission =
        registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { finish(alertsAllowed()) }

    // Live import while the app is open: the inbox changed, tell Dart (debounced).
    private val smsObserver = object : ContentObserver(Handler(Looper.getMainLooper())) {
        override fun onChange(selfChange: Boolean) {
            main.removeCallbacks(notifySmsChanged)
            main.postDelayed(notifySmsChanged, 1200)
        }
    }
    private val notifySmsChanged = Runnable { channel?.invokeMethod("sms.changed", null) }

    // The real type goes with the name: with "application/octet-stream" the Files app turns a second
    // "kise-2026-12.pdf" into "kise-2026-12.pdf (1)", which no app recognises. With the right type
    // it becomes "kise-2026-12 (1).pdf".
    private var pendingMime = "application/octet-stream"
    private val createDoc =
        registerForActivityResult(object : ActivityResultContracts.CreateDocument("application/octet-stream") {
            override fun createIntent(context: Context, input: String): Intent =
                super.createIntent(context, input).setType(pendingMime)
        }) { uri ->
            val bytes = pendingBytes
            pendingBytes = null
            if (uri == null || bytes == null) finish(false) else background({
                contentResolver.openOutputStream(uri, "wt")!!.use { it.write(bytes) }
                true
            }, pending.also { pending = null })
        }

    // Auto-backup to one file the user creates in any storage app, Google Drive included (Drive
    // offers single files, not folders, to other apps). Kise keeps write access and overwrites it;
    // the storage app does the uploading, so Kise itself still needs no network access.
    private val linkDoc =
        registerForActivityResult(ActivityResultContracts.CreateDocument("application/octet-stream")) { uri ->
            val bytes = pendingBytes
            pendingBytes = null
            if (uri == null || bytes == null) finish(null) else background({
                try {
                    contentResolver.takePersistableUriPermission(
                        uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                    )
                } catch (_: SecurityException) {
                    // Provider without lasting grants: the first copy is still written below.
                }
                writeFile(uri, bytes)
                uri.toString()
            }, pending.also { pending = null })
        }

    private val openDoc =
        registerForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
            if (uri == null) finish(null) else background({
                contentResolver.openInputStream(uri)!!.use { input -> readLimited(input, MAX_IMPORT_BYTES) }
            }, pending.also { pending = null })
        }

    private val openTree =
        registerForActivityResult(ActivityResultContracts.OpenDocumentTree()) { uri ->
            if (uri == null) finish(null) else {
                contentResolver.takePersistableUriPermission(
                    uri, Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
                )
                finish(uri.toString())
            }
        }

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // Tapjacking: ignore touches while another app draws over Kise.
        window.decorView.filterTouchesWhenObscured = true
        pendingAction = actionOf(intent)
        // Until Flutter's first frame, the window itself shows the splash's line on green, so Android's splash
        // can leave (or fade) over the same picture instead of a bare page: no blink before the animation.
        window.setBackgroundDrawableResource(R.drawable.launch_background)
        // Android 12+ would cross-fade its splash into the app, dimming both halfway (a visible blink).
        // The window underneath already shows the same picture, so the splash can simply go.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) splashScreen.setOnExitAnimationListener { it.remove() }
    }

    // From the home-screen widget, app shortcuts and budget alerts: "add" or "plan". Text another
    // app shares into Kise (a receipt, a screenshot's extracted text) comes as "share:<text>".
    private var pendingAction: String? = null

    // A receipt PDF shared or opened with Kise, held until Dart takes it ("receipt" action).
    private var sharedPdf: ByteArray? = null

    private fun pdfUri(intent: Intent): Uri? = when (intent.action) {
        Intent.ACTION_SEND -> if (android.os.Build.VERSION.SDK_INT >= 33) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
        } else {
            @Suppress("DEPRECATION") intent.getParcelableExtra(Intent.EXTRA_STREAM)
        }
        Intent.ACTION_VIEW -> intent.data
        else -> null
    }

    private fun actionOf(intent: Intent?): String? {
        if (intent != null && intent.type == "application/pdf") {
            val uri = pdfUri(intent) ?: return null
            // Only content the sharing app granted; a file:// path or another app's private file is refused.
            if (uri.scheme != "content") return null
            sharedPdf = try {
                contentResolver.openInputStream(uri)?.use { input ->
                    val out = java.io.ByteArrayOutputStream()
                    val buf = ByteArray(16384)
                    var total = 0
                    while (true) {
                        val n = input.read(buf)
                        if (n < 0) break
                        total += n
                        if (total > 8 * 1024 * 1024) return null // Receipts are small; refuse anything huge.
                        out.write(buf, 0, n)
                    }
                    out.toByteArray()
                }
            } catch (_: Exception) {
                null
            }
            return if (sharedPdf == null) null else "receipt"
        }
        if (intent?.action == Intent.ACTION_SEND && intent.type?.startsWith("text/") == true) {
            val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.take(4000) ?: return null
            return "share:$text"
        }
        // Any app can start Kise with this extra, so only the three known actions are taken.
        return intent?.getStringExtra(EXTRA_ACTION)?.takeIf { it in ACTIONS }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val a = actionOf(intent) ?: return
        pendingAction = a
        channel?.invokeMethod("app.action", null)
    }

    override fun onResume() {
        super.onResume()
        inForeground = true
        if (hasSms()) contentResolver.registerContentObserver(Telephony.Sms.CONTENT_URI, true, smsObserver)
    }

    override fun onPause() {
        inForeground = false
        contentResolver.unregisterContentObserver(smsObserver)
        main.removeCallbacks(notifySmsChanged)
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.renderer.addIsDisplayingFlutterUiListener(object : FlutterUiDisplayListener {
            override fun onFlutterUiDisplayed() {
                // Flutter draws the opening from here on; behind it, only the plain page.
                window.setBackgroundDrawableResource(R.color.kise_page)
                flutterEngine.renderer.removeIsDisplayingFlutterUiListener(this)
            }
            override fun onFlutterUiNoLongerDisplayed() {}
        })
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kise/native")
            .apply { setMethodCallHandler { call, result -> handle(call, result) } }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "sms.hasPermission" -> result.success(hasSms())
                "sms.requestPermission" ->
                    if (hasSms() && hasReceive()) result.success(true)
                    else start(result) { smsPermission.launch(arrayOf(Manifest.permission.READ_SMS, Manifest.permission.RECEIVE_SMS)) }
                "alerts.request" ->
                    if (alertsAllowed()) result.success(true) else start(result) {
                        val perms = mutableListOf(Manifest.permission.RECEIVE_SMS)
                        if (Build.VERSION.SDK_INT >= 33) perms.add(Manifest.permission.POST_NOTIFICATIONS)
                        alertPermission.launch(perms.toTypedArray())
                    }
                "alerts.allowed" -> result.success(alertsAllowed())
                "lock.settings" -> {
                    // Where the person sets a PIN, pattern or password for the phone.
                    try {
                        startActivity(Intent(android.app.admin.DevicePolicyManager.ACTION_SET_NEW_PASSWORD))
                    } catch (_: Exception) {
                        startActivity(Intent(android.provider.Settings.ACTION_SECURITY_SETTINGS))
                    }
                    result.success(null)
                }
                "backup.settings" -> {
                    // Google's backup page where it exists, otherwise the phone's Settings.
                    val google = Intent().setClassName(
                        "com.google.android.gms", "com.google.android.gms.backup.component.BackupSettingsActivity"
                    )
                    try {
                        startActivity(google)
                    } catch (_: Exception) {
                        startActivity(Intent(android.provider.Settings.ACTION_SETTINGS))
                    }
                    result.success(null)
                }
                "battery.ok" -> {
                    val pm = getSystemService(Context.POWER_SERVICE) as android.os.PowerManager
                    result.success(Build.VERSION.SDK_INT < Build.VERSION_CODES.M || pm.isIgnoringBatteryOptimizations(packageName))
                }
                "battery.open" -> {
                    // The phone's own battery list (no extra permission); app details as a fallback.
                    try {
                        startActivity(Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                    } catch (_: Exception) {
                        startActivity(Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                            Uri.parse("package:$packageName")))
                    }
                    result.success(null)
                }
                "share.text" -> {
                    // The person picks where it goes (Telegram, email...); Kise itself sends nothing.
                    val send = Intent(Intent.ACTION_SEND).setType("text/plain")
                        .putExtra(Intent.EXTRA_SUBJECT, call.argument<String>("subject"))
                        .putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                    startActivity(Intent.createChooser(send, call.argument<String>("subject")))
                    result.success(null)
                }
                "open.receipt" -> {
                    // A bank's receipt page, opened by the user in their browser: Kise itself
                    // has no network access.
                    val url = call.argument<String>("url") ?: ""
                    if (url.startsWith("https://")) {
                        try { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) } catch (_: Exception) {}
                    }
                    result.success(null)
                }
                "open.url" -> {
                    val url = call.argument<String>("url") ?: ""
                    if (url.startsWith("https://github.com/SoloAk21/kise")) {
                        try { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) } catch (_: Exception) {}
                    }
                    result.success(null)
                }
                "app.fromPlay" -> result.success(fromPlay())
                "open.update" -> {
                    // A copy from Google Play may only be updated by Play; any other copy opens the GitHub page.
                    val page = if (fromPlay()) "market://details?id=$packageName"
                        else "https://github.com/SoloAk21/kise/releases/latest"
                    try { startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(page))) } catch (_: Exception) {}
                    result.success(null)
                }
                "app.version" -> {
                    // "1.0.0 (45)": the build number tells two releases of the same version apart.
                    val info = packageManager.getPackageInfo(packageName, 0)
                    val build = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) info.longVersionCode
                        else @Suppress("DEPRECATION") info.versionCode.toLong()
                    // Release files use 10000 + build × 10 + CPU digit (tool/build_release.ps1); older ones
                    // and plain Flutter builds add 1000 × CPU type (or 5000) or nothing.
                    result.success("${info.versionName ?: ""} (${if (build >= 10000) (build - 10000) / 10 else build % 1000})")
                }
                // What Android itself says about this copy of Kise, for the "Is Kise safe?" page.
                "sys.permissions" -> {
                    @Suppress("DEPRECATION")
                    val info = packageManager.getPackageInfo(packageName, PackageManager.GET_PERMISSIONS)
                    result.success(info.requestedPermissions?.toList() ?: emptyList<String>())
                }
                "sys.signer" -> result.success(signer())
                "sys.appInfo" -> {
                    startActivity(Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.parse("package:$packageName")))
                    result.success(null)
                }
                "popup.state" -> result.success(PopupCard.enabled(this) && PopupCard.allowed(this))
                "popup.allowed" -> result.success(PopupCard.allowed(this))
                "popup.set" -> {
                    val on = call.argument<Boolean>("on") == true
                    PopupCard.setEnabled(this, on)
                    if (on && !PopupCard.allowed(this) && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        startActivity(Intent(android.provider.Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            android.net.Uri.parse("package:$packageName")))
                    }
                    result.success(PopupCard.allowed(this))
                }
                "alerts.configure" -> {
                    val senders = call.argument<Map<String, String>>("senders") ?: emptyMap()
                    Alerts.save(
                        this, call.argument<Boolean>("on") == true, call.argument<Boolean>("hide") == true,
                        senders.mapKeys { BankSenders.normalize(it.key) },
                        call.argument<String>("public") ?: "", call.argument<String>("channel") ?: "",
                        call.argument<String>("balance") ?: "",
                        call.argument<List<String>>("labels") ?: emptyList(),
                        call.argument<List<String>>("dropped") ?: emptyList()
                    )
                    result.success(null)
                }
                "alerts.budget" -> {
                    Alerts.budget(
                        this, call.argument<Int>("id") ?: 0, call.argument<String>("channel") ?: "",
                        call.argument<String>("title") ?: "", call.argument<String>("text") ?: ""
                    )
                    result.success(null)
                }
                "app.takeAction" -> result.success(pendingAction.also { pendingAction = null })
                "app.takePdf" -> result.success(sharedPdf.also { sharedPdf = null })
                "widget.update" -> {
                    KiseWidget.save(
                        this, call.argument<String>("label") ?: "", call.argument<String>("value") ?: "",
                        call.argument<String>("sub") ?: ""
                    )
                    result.success(null)
                }
                "sms.senders" -> {
                    val known = call.argument<List<String>>("known") ?: emptyList()
                    background({ findSenders(known.toSet()) }, result)
                }
                "pdf.text" -> {
                    val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
                    val password = call.argument<String>("password")
                    background({ PdfText.read(this, bytes, password) }, result)
                }
                "pdf.statement" -> {
                    @Suppress("UNCHECKED_CAST")
                    background({
                        Statement.render(
                            call.argument<String>("title") ?: "", call.argument<String>("subtitle") ?: "",
                            call.argument<List<String>>("summary") ?: emptyList(),
                            call.argument<List<String>>("header") ?: emptyList(),
                            call.argument<List<List<String>>>("rows") ?: emptyList(),
                            (call.argument<List<Number>>("widths") ?: emptyList()).map { it.toDouble() },
                            call.argument<List<Boolean>>("right") ?: emptyList(),
                            call.argument<String>("footer") ?: "",
                            call.argument<List<String>>("tones") ?: emptyList(),
                            call.argument<String>("owner") ?: "",
                        )
                    }, result)
                }

                // Recent messages from a few exact senders (phone packages from 994 or Safaricom).
                "sms.recent" -> {
                    val since = (call.argument<Number>("sinceMs") ?: 0).toLong()
                    val senders = (call.argument<List<String>>("senders") ?: emptyList()).toSet()
                    background({ readRecent(since, senders) }, result)
                }

                "sms.read" -> {

                    val since = (call.argument<Number>("sinceId") ?: 0).toLong()
                    val senders = call.argument<List<String>>("senders") ?: emptyList()
                    background({ readSms(since, senders.toSet()) }, result)
                }

                // Keystore operations can take hundreds of ms (StrongBox): never on the UI thread.
                "keystore.wrap" -> call.argument<ByteArray>("data")!!.let { d -> background({ wrap(d) }, result) }
                "keystore.unwrap" -> call.argument<ByteArray>("data")!!.let { d -> background({ unwrap(d) }, result) }
                "keystore.delete" -> {
                    keyStore().deleteEntry(KEY_ALIAS); result.success(null)
                }

                "auth.available" -> result.success(
                    BiometricManager.from(this).canAuthenticate(AUTHENTICATORS) == BiometricManager.BIOMETRIC_SUCCESS
                )
                "clip.sensitive" -> {
                    copySensitive(call.argument<String>("text") ?: ""); result.success(null)
                }
                "auth.prompt" -> prompt(call.argument("title") ?: "", call.argument("subtitle") ?: "", result)

                "files.save" -> {
                    pendingBytes = call.argument<ByteArray>("bytes")
                    pendingMime = call.argument<String>("mime") ?: "application/octet-stream"
                    start(result) { createDoc.launch(call.argument<String>("name")!!) }
                }
                "files.open" -> start(result) { openDoc.launch(arrayOf("*/*")) }
                "files.linkFile" -> {
                    pendingBytes = call.argument<ByteArray>("bytes")
                    start(result) { linkDoc.launch(call.argument<String>("name")!!) }
                }
                "files.writeFile" -> background({
                    writeFile(Uri.parse(call.argument<String>("uri")!!), call.argument<ByteArray>("bytes")!!)
                    null
                }, result)
                "files.pickFolder" -> start(result) { openTree.launch(null) }
                "files.writeToFolder" -> background({
                    writeToFolder(
                        Uri.parse(call.argument<String>("uri")!!), call.argument<String>("name")!!,
                        call.argument<ByteArray>("bytes")!!, call.argument<Int>("keep") ?: 5
                    )
                    null
                }, result)
                "files.folderName" -> background({ folderName(Uri.parse(call.argument<String>("uri")!!)) }, result)

                "sys.dbPath" -> {
                    val f = getDatabasePath("kise.db"); f.parentFile?.mkdirs(); result.success(f.absolutePath)
                }
                // Android's own backup (to the user's Google account) copies only this one file,
                // which Dart writes already encrypted with the backup passphrase. See backup_rules.xml.
                "sys.cloudPath" -> {
                    val dir = File(filesDir, "cloud"); dir.mkdirs(); result.success(File(dir, "kise-latest.kise").absolutePath)
                }
                "sys.cloudKeyPath" -> {
                    val dir = File(filesDir, "cloud"); dir.mkdirs(); result.success(File(dir, "kise-key").absolutePath)
                }
                "sys.autoBackupOk" -> {
                    // Google encrypts the phone backup end to end with the screen lock only on
                    // Android 9+ with a secure lock screen; only then may the backup key travel with it.
                    val km = getSystemService(Context.KEYGUARD_SERVICE) as android.app.KeyguardManager
                    result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.P && km.isDeviceSecure)
                }
                "sys.cloudChanged" -> {
                    BackupManager(this).dataChanged(); result.success(null)
                }
                "sys.deleteDb" -> {
                    for (s in listOf("", "-wal", "-shm", "-journal")) File(getDatabasePath("kise.db").path + s).delete()
                    result.success(null)
                }
                "sys.launchShift" -> {
                    // Where the system bars push the app's view off the window's middle (the splash is centred there).
                    val view = findViewById<android.view.View>(android.R.id.content)
                    val at = IntArray(2).also { view.getLocationInWindow(it) }
                    val laidOut = view.height > 0
                    result.success(if (laidOut) at[1] + view.height / 2.0 - window.decorView.height / 2.0 else 0.0)
                }
                "sys.secure" -> {
                    if (call.argument<Boolean>("on") == true) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    else window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("native", e.javaClass.simpleName, null) // Never echo message contents.
        }
    }

    // ------------------------------------------------------------------ helpers
    private fun start(result: MethodChannel.Result, launch: () -> Unit) {
        pending?.error("busy", "Another request replaced this one", null)
        pending = result
        launch()
    }

    private fun finish(value: Any?) {
        pending?.success(value)
        pending = null
    }

    private fun background(work: () -> Any?, result: MethodChannel.Result?) {
        io.execute {
            try {
                val v = work()
                main.post { result?.success(v) }
            } catch (e: Exception) {
                main.post { result?.error("native", e.javaClass.simpleName, null) }
            }
        }
    }

    /** Reads at most [limit] bytes, failing early instead of loading a huge file into memory. */
    private fun readLimited(input: java.io.InputStream, limit: Int): ByteArray {
        val out = java.io.ByteArrayOutputStream()
        val buf = ByteArray(64 * 1024)
        while (true) {
            val n = input.read(buf)
            if (n < 0) break
            require(out.size() + n <= limit) { "File too large" }
            out.write(buf, 0, n)
        }
        return out.toByteArray()
    }

    /** Whether Google Play installed (or last updated) this copy. */
    private fun fromPlay(): Boolean {
        val installer = try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                packageManager.getInstallSourceInfo(packageName).installingPackageName
            } else {
                @Suppress("DEPRECATION") packageManager.getInstallerPackageName(packageName)
            }
        } catch (_: Exception) { null }
        return installer == "com.android.vending"
    }

    /** SHA-256 of the certificate this copy is signed with, as "15D5 8B53 …". */
    private fun signer(): String {
        @Suppress("DEPRECATION")
        val cert = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners?.firstOrNull()
        } else {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures?.firstOrNull()
        } ?: return ""
        return java.security.MessageDigest.getInstance("SHA-256").digest(cert.toByteArray())
            .joinToString("") { "%02X".format(it) }.chunked(4).joinToString(" ")
    }

    // ------------------------------------------------------------------ SMS
    private fun hasSms() =
        ContextCompat.checkSelfPermission(this, Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED

    private fun hasReceive() =
        ContextCompat.checkSelfPermission(this, Manifest.permission.RECEIVE_SMS) == PackageManager.PERMISSION_GRANTED

    private fun alertsAllowed() = hasReceive() && androidx.core.app.NotificationManagerCompat.from(this).areNotificationsEnabled()

    /**
     * Senders Kise does not know whose messages look like money alerts (a currency and a figure),
     * so the person can say "this is my bank". Personal phone numbers are never listed. Only the
     * newest 4,000 messages are looked at, and nothing leaves the phone.
     */
    private fun findSenders(known: Set<String>): List<Map<String, Any>> {
        if (!hasSms()) return emptyList()
        val money = Regex("(ETB|birr|ብር)", RegexOption.IGNORE_CASE)
        val code = Regex("\\b(otp|password|verification code)\\b", RegexOption.IGNORE_CASE)
        val digit = Regex("\\d")
        class Seen(val address: String) { var all = 0; var money = 0; var sample = ""; var last = 0L }
        val seen = LinkedHashMap<String, Seen>()
        contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            null, null, "${Telephony.Sms.DATE} DESC"
        )?.use { c ->
            var n = 0
            while (c.moveToNext() && n++ < 4000) {
                val address = c.getString(0) ?: continue
                val norm = BankSenders.normalize(address)
                if (norm.isEmpty() || Regex("^\\+?\\d{9,}$").matches(norm)) continue
                if (BankSenders.match(address, known) != null) continue
                val body = c.getString(1) ?: ""
                val s = seen.getOrPut(norm) { Seen(address) }
                s.all++
                if (money.containsMatchIn(body) && digit.containsMatchIn(body) && !code.containsMatchIn(body)) {
                    if (s.money == 0) { s.sample = body.take(300); s.last = c.getLong(2) }
                    s.money++
                }
            }
        }
        return seen.values.filter { it.money > 0 }.sortedByDescending { it.money }.take(30).map {
            mapOf("address" to it.address, "count" to it.all, "money" to it.money, "sample" to it.sample, "date" to it.last)
        }
    }

    private fun readRecent(sinceMs: Long, senders: Set<String>): List<Map<String, Any>> {
        val out = ArrayList<Map<String, Any>>()
        if (!hasSms() || senders.isEmpty()) return out
        contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms._ID, Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            "${Telephony.Sms.DATE} > ?", arrayOf(sinceMs.toString()), "${Telephony.Sms.DATE} ASC"
        )?.use { c ->
            while (c.moveToNext() && out.size < 500) {
                val address = c.getString(1) ?: continue
                if (BankSenders.normalize(address) !in senders) continue
                out.add(mapOf("id" to c.getLong(0), "address" to address, "body" to (c.getString(2) ?: ""), "date" to c.getLong(3)))
            }
        }
        return out
    }

    private fun readSms(sinceId: Long, aliases: Set<String>): List<Map<String, Any>> {
        val out = ArrayList<Map<String, Any>>()
        if (!hasSms()) return out
        contentResolver.query(
            Telephony.Sms.Inbox.CONTENT_URI,
            arrayOf(Telephony.Sms._ID, Telephony.Sms.ADDRESS, Telephony.Sms.BODY, Telephony.Sms.DATE),
            "${Telephony.Sms._ID} > ?", arrayOf(sinceId.toString()), "${Telephony.Sms._ID} ASC"
        )?.use { c ->
            while (c.moveToNext()) {
                val address = c.getString(1) ?: continue
                if (BankSenders.match(address, aliases) == null) continue
                out.add(mapOf("id" to c.getLong(0), "address" to address, "body" to (c.getString(2) ?: ""), "date" to c.getLong(3)))
            }
        }
        return out
    }

    // ------------------------------------------------------------------ Keystore
    private fun keyStore() = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private fun key(): SecretKey {
        (keyStore().getKey(KEY_ALIAS, null) as? SecretKey)?.let { return it }
        fun gen(strongBox: Boolean): SecretKey {
            val spec = KeyGenParameterSpec.Builder(KEY_ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                .setKeySize(256)
                .setRandomizedEncryptionRequired(true)
            if (strongBox && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) spec.setIsStrongBoxBacked(true)
            return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore")
                .apply { init(spec.build()) }.generateKey()
        }
        return try { gen(true) } catch (e: Exception) { gen(false) }
    }

    private fun wrap(data: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.ENCRYPT_MODE, key())
        return c.iv + c.doFinal(data)
    }

    private fun unwrap(blob: ByteArray): ByteArray {
        val c = Cipher.getInstance("AES/GCM/NoPadding")
        c.init(Cipher.DECRYPT_MODE, key(), GCMParameterSpec(128, blob, 0, 12))
        return c.doFinal(blob, 12, blob.size - 12)
    }

    // ------------------------------------------------------------------ clipboard
    /** Copies a secret marked sensitive (hidden from the clipboard preview) and clears it after a minute. */
    private fun copySensitive(text: String) {
        val cm = getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
        val clip = ClipData.newPlainText("Kise", text)
        clip.description.extras = PersistableBundle().apply {
            if (Build.VERSION.SDK_INT >= 33) putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)
            else putBoolean("android.content.extra.IS_SENSITIVE", true)
        }
        cm.setPrimaryClip(clip)
        main.postDelayed({
            val now = cm.primaryClip
            if (now != null && now.itemCount > 0 && now.getItemAt(0).text?.toString() == text) {
                if (Build.VERSION.SDK_INT >= 28) cm.clearPrimaryClip() else cm.setPrimaryClip(ClipData.newPlainText("", ""))
            }
        }, 60_000)
    }

    // ------------------------------------------------------------------ biometric / device credential
    private fun prompt(title: String, subtitle: String, result: MethodChannel.Result) {
        val info = BiometricPrompt.PromptInfo.Builder()
            .setTitle(title).setSubtitle(subtitle)
            .setAllowedAuthenticators(AUTHENTICATORS)
            .build()
        var done = false
        BiometricPrompt(this, ContextCompat.getMainExecutor(this), object : BiometricPrompt.AuthenticationCallback() {
            override fun onAuthenticationSucceeded(r: BiometricPrompt.AuthenticationResult) {
                if (!done) { done = true; result.success(true) }
            }
            override fun onAuthenticationError(code: Int, msg: CharSequence) {
                if (!done) { done = true; result.success(false) }
            }
        }).authenticate(info)
    }

    // ------------------------------------------------------------------ folder backups
    private fun writeToFolder(tree: Uri, name: String, bytes: ByteArray, keep: Int) {
        val rootId = DocumentsContract.getTreeDocumentId(tree)
        val parent = DocumentsContract.buildDocumentUriUsingTree(tree, rootId)
        val doc = DocumentsContract.createDocument(contentResolver, parent, "application/octet-stream", name)
            ?: throw IllegalStateException("create failed")
        contentResolver.openOutputStream(doc, "wt")!!.use { it.write(bytes) }

        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, rootId)
        val autos = ArrayList<Pair<String, String>>()
        contentResolver.query(
            children,
            arrayOf(DocumentsContract.Document.COLUMN_DOCUMENT_ID, DocumentsContract.Document.COLUMN_DISPLAY_NAME),
            null, null, null
        )?.use { c ->
            while (c.moveToNext()) {
                val n = c.getString(1) ?: continue
                if (n.startsWith("kise-auto-")) autos.add(c.getString(0) to n)
            }
        }
        autos.sortByDescending { it.second }
        for ((id, _) in autos.drop(keep)) {
            DocumentsContract.deleteDocument(contentResolver, DocumentsContract.buildDocumentUriUsingTree(tree, id))
        }
    }

    private fun writeFile(uri: Uri, bytes: ByteArray) {
        val out = try {
            contentResolver.openOutputStream(uri, "wt")
        } catch (_: Exception) {
            null
        } ?: contentResolver.openOutputStream(uri, "w")!!
        out.use { it.write(bytes) }
    }

    /** Display name of a backup folder or linked file, with "Google Drive · " in front for Drive. */
    private fun folderName(uri: Uri): String? {
        val doc = if (DocumentsContract.isTreeUri(uri))
            DocumentsContract.buildDocumentUriUsingTree(uri, DocumentsContract.getTreeDocumentId(uri)) else uri
        val name = queryName(doc) ?: return null
        return if (uri.authority?.startsWith("com.google.android.apps.docs") == true) "Google Drive · $name" else name
    }

    private fun queryName(doc: Uri): String? {
        contentResolver.query(doc, arrayOf(DocumentsContract.Document.COLUMN_DISPLAY_NAME), null, null, null)?.use { c ->
            if (c.moveToFirst()) return c.getString(0)
        }
        return null
    }

    companion object {
        @Volatile
        var inForeground = false
        const val EXTRA_ACTION = "kise_action"
        private val ACTIONS = setOf("add", "plan", "activity")
        private const val KEY_ALIAS = "kise_db_key_wrap"
        private const val MAX_IMPORT_BYTES = 64 * 1024 * 1024
        private const val AUTHENTICATORS =
            BiometricManager.Authenticators.BIOMETRIC_WEAK or BiometricManager.Authenticators.DEVICE_CREDENTIAL
    }
}
