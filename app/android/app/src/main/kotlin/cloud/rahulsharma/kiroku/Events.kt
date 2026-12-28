package cloud.rahulsharma.kiroku

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.EventChannel

/** One stream of small messages to the Flutter side. */
object Events : EventChannel.StreamHandler {
    private val main = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null

    fun send(message: Map<String, Any?>) {
        main.post { sink?.success(message) }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events }
    override fun onCancel(arguments: Any?) { sink = null }
}
