package cloud.rahulsharma.kiroku

import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/** Holds the app awake while it downloads models or writes up a meeting. */
class WorkService : Service() {
    private var wake: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val note = RecorderService.notice(this, intent?.getStringExtra("title") ?: "Kiroku", "")
        if (Build.VERSION.SDK_INT >= 29) startForeground(2, note, ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC) else startForeground(2, note)
        if (wake == null) wake = getSystemService(PowerManager::class.java).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "kiroku:work").apply { acquire(3 * 60 * 60 * 1000L) }
        return START_NOT_STICKY
    }

    // Android 15 limits how long this may run; the work picks up again on the next open.
    override fun onTimeout(startId: Int, fgsType: Int) = stopSelf()

    override fun onDestroy() {
        wake?.takeIf { it.isHeld }?.release()
        super.onDestroy()
    }
}
