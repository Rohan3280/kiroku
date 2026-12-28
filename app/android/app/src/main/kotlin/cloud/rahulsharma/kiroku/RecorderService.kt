package cloud.rahulsharma.kiroku

import android.annotation.SuppressLint
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import java.io.File
import kotlin.math.sqrt

/** Records in the foreground, so it keeps going with the screen off or another app open. */
class RecorderService : Service() {
    @Volatile private var recording = false
    private var worker: Thread? = null
    private var wake: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == STOP) { finish(); return START_NOT_STICKY }
        val path = intent?.getStringExtra("path") ?: return START_NOT_STICKY
        if (recording) return START_NOT_STICKY
        val note = notice(this, intent.getStringExtra("title") ?: "", intent.getStringExtra("text") ?: "")
        if (Build.VERSION.SDK_INT >= 30) startForeground(1, note, ServiceInfo.FOREGROUND_SERVICE_TYPE_MICROPHONE) else startForeground(1, note)
        wake = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "kiroku:record").apply { acquire(6 * 60 * 60 * 1000L) }
        recording = true
        current = path
        seconds = 0.0
        worker = Thread({ record(path) }, "kiroku-record").apply { start() }
        return START_NOT_STICKY
    }

    @SuppressLint("MissingPermission") // MainActivity asks before starting us.
    private fun record(path: String) {
        var mic: AudioRecord? = null
        var wav: Wav? = null
        var failed = false
        try {
            val least = AudioRecord.getMinBufferSize(Wav.RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
            mic = AudioRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION, Wav.RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, maxOf(least, Wav.RATE * 2))
            check(mic.state == AudioRecord.STATE_INITIALIZED) { "microphone busy" }
            wav = Wav(File(path))
            mic.startRecording()
            val buf = ShortArray(Wav.RATE / 10)
            while (recording) {
                val n = mic.read(buf, 0, buf.size)
                if (n < 0) throw IllegalStateException("microphone error $n")
                if (n == 0) continue
                wav.write(buf, n)
                var sum = 0.0
                for (i in 0 until n) sum += buf[i].toDouble() * buf[i]
                seconds = wav.seconds
                Events.send(mapOf("type" to "level", "level" to sqrt(sum / n) / 32768, "seconds" to seconds))
            }
        } catch (e: Exception) {
            android.util.Log.e("kiroku", "recording failed", e)
            failed = true
        } finally {
            runCatching { mic?.stop() }
            mic?.release()
            runCatching { wav?.close() }
            recording = false
            current = null
            Events.send(mapOf("type" to "stopped", "path" to path, "seconds" to (wav?.seconds ?: 0.0), "failed" to failed))
            wake?.takeIf { it.isHeld }?.release()
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
        }
    }

    private fun finish() {
        recording = false
        if (worker == null) stopSelf()
    }

    override fun onDestroy() {
        recording = false
        worker?.join(2000)
        super.onDestroy()
    }

    companion object {
        const val STOP = "stop"
        @Volatile var current: String? = null
        @Volatile var seconds = 0.0

        fun notice(c: Context, title: String, text: String): Notification {
            val m = c.getSystemService(NotificationManager::class.java)
            m.createNotificationChannel(NotificationChannel("work", "Kiroku", NotificationManager.IMPORTANCE_LOW))
            val open = PendingIntent.getActivity(c, 0, Intent(c, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
            return Notification.Builder(c, "work").setSmallIcon(R.drawable.ic_note).setContentTitle(title).setContentText(text)
                .setContentIntent(open).setOngoing(true).setColor(0xFF8F1D28.toInt()).build()
        }
    }
}
