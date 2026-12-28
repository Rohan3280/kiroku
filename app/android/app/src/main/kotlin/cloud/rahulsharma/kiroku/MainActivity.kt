package cloud.rahulsharma.kiroku

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val main = Handler(Looper.getMainLooper())
    private val slow = Executors.newSingleThreadExecutor() // language model
    private val files = Executors.newSingleThreadExecutor() // downloads and imports
    private val llm = Llm()
    private var micAnswer: MethodChannel.Result? = null
    private var pickAnswer: MethodChannel.Result? = null
    private var pickTo: String? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        EventChannel(engine.dartExecutor.binaryMessenger, "kiroku/events").setStreamHandler(Events)
        MethodChannel(engine.dartExecutor.binaryMessenger, "kiroku/native").setMethodCallHandler(::handle)
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "folder" -> result.success(filesDir.path)
            "askForMic" -> askForMic(result)
            "record" -> {
                startForegroundService(Intent(this, RecorderService::class.java).putExtra("path", call.argument<String>("path"))
                    .putExtra("title", call.argument<String>("title")).putExtra("text", call.argument<String>("text")))
                result.success(null)
            }
            "stop" -> { startService(Intent(this, RecorderService::class.java).setAction(RecorderService.STOP)); result.success(null) }
            "recording" -> result.success(RecorderService.current)
            "stayAwake" -> {
                val i = Intent(this, WorkService::class.java).putExtra("title", call.argument<String>("title"))
                // Not allowed when the app is already in the background; the work still runs while it can.
                runCatching { if (call.argument<Boolean>("on") == true) startForegroundService(i) else stopService(i) }
                result.success(null)
            }
            "download" -> {
                Download.stop = false
                run(files, result) {
                    Download.run(call.argument("url")!!, call.argument("path")!!, call.argument<Number>("size")!!.toLong(), call.argument("sha256")!!)
                }
            }
            "pauseDownload" -> { Download.stop = true; result.success(null) }
            "llmLoad" -> run(slow, result) { llm.load(call.argument("path")!!) }
            "llmAsk" -> run(slow, result) { llm.ask(call.argument("prompt")!!, call.argument("max")!!, call.argument("stop")!!) }
            "llmFree" -> run(slow, result) { llm.free(); null }
            "share" -> {
                val send = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                startActivity(Intent.createChooser(send, null))
                result.success(null)
            }
            "pickAudio" -> {
                pickAnswer?.success(null)
                pickAnswer = result
                pickTo = call.argument("path")
                @Suppress("DEPRECATION")
                startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("audio/*"), PICK)
            }
            else -> result.notImplemented()
        }
    }

    private fun run(on: java.util.concurrent.Executor, result: MethodChannel.Result, work: () -> Any?) = on.execute {
        val answer = runCatching(work)
        main.post {
            answer.fold({ result.success(it) }, { android.util.Log.e("kiroku", "failed", it); result.error("failed", it.message, null) })
        }
    }

    private fun askForMic(result: MethodChannel.Result) {
        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) return result.success(true)
        micAnswer?.success(false)
        micAnswer = result
        val wanted = mutableListOf(Manifest.permission.RECORD_AUDIO)
        if (Build.VERSION.SDK_INT >= 33) wanted += Manifest.permission.POST_NOTIFICATIONS
        requestPermissions(wanted.toTypedArray(), MIC)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, grants: IntArray) {
        super.onRequestPermissionsResult(code, permissions, grants)
        if (code != MIC) return
        micAnswer?.success(checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED)
        micAnswer = null
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(code: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(code, resultCode, data)
        if (code != PICK) return
        val answer = pickAnswer ?: return
        pickAnswer = null
        val uri: Uri = data?.data?.takeIf { resultCode == Activity.RESULT_OK } ?: return answer.success(null)
        run(files, answer) {
            val name = contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { if (it.moveToFirst()) it.getString(0) else null }
            mapOf("seconds" to Import.run(this, uri, File(pickTo!!)), "name" to (name ?: "").substringBeforeLast('.'))
        }
    }

    override fun onDestroy() {
        slow.execute { llm.free() }
        slow.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val MIC = 1
        private const val PICK = 2
    }
}
