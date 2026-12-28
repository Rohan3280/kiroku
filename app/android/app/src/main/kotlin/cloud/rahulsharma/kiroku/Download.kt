package cloud.rahulsharma.kiroku

import java.io.File
import java.io.FileOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest

/** Downloads one file, picks up where it stopped, and checks every byte before the file is used. */
object Download {
    @Volatile var stop = false

    /** Returns "ok", "paused", "network" or "damaged". */
    fun run(url: String, path: String, size: Long, sha256: String): String {
        val done = File(path)
        if (done.length() == size) return "ok"
        val part = File("$path.part")
        done.parentFile?.mkdirs()
        if (part.length() > size) part.delete()
        val digest = MessageDigest.getInstance("SHA-256")
        val buf = ByteArray(1 shl 17)
        if (part.exists()) part.inputStream().use { while (true) { val n = it.read(buf); if (n < 0) break; digest.update(buf, 0, n) } }
        var have = part.length()
        try {
            if (have < size) {
                val c = (URL(url).openConnection() as HttpURLConnection).apply {
                    connectTimeout = 15000
                    readTimeout = 30000
                    if (have > 0) setRequestProperty("Range", "bytes=$have-")
                }
                if (c.responseCode != 200 && c.responseCode != 206) return "network"
                if (c.responseCode == 200 && have > 0) { part.delete(); digest.reset(); have = 0 }
                var told = 0L
                c.inputStream.use { input ->
                    FileOutputStream(part, true).use { out ->
                        while (true) {
                            if (stop) return "paused"
                            val n = input.read(buf)
                            if (n < 0) break
                            out.write(buf, 0, n)
                            digest.update(buf, 0, n)
                            have += n
                            val now = System.currentTimeMillis()
                            if (now - told > 200) { told = now; Events.send(mapOf("type" to "download", "path" to path, "bytes" to have)) }
                        }
                    }
                }
            }
        } catch (e: java.io.IOException) {
            return if (stop) "paused" else "network"
        }
        if (have != size) return "network"
        if (digest.digest().joinToString("") { "%02x".format(it) } != sha256) { part.delete(); return "damaged" }
        return if (part.renameTo(done)) "ok" else "network"
    }
}
