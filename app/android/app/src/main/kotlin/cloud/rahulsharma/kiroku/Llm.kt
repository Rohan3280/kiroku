package cloud.rahulsharma.kiroku

import java.io.File

/** The language model, through llama.cpp. Not thread-safe: MainActivity uses one worker thread. */
class Llm {
    private var handle = 0L

    private external fun open(path: ByteArray, context: Int, threads: Int): Long
    private external fun answer(handle: Long, prompt: ByteArray, maxTokens: Int, stop: ByteArray): ByteArray?
    private external fun cancel(handle: Long)
    private external fun close(handle: Long)

    fun load(path: String): Boolean {
        if (handle != 0L) return true
        if (!supported) return false
        System.loadLibrary("kiroku_llm")
        // Our longest prompt and answer need under 1000 tokens. Every 1000 cost 200 MB of KV cache.
        handle = open(path.toByteArray(), 1024, fastCores())
        return handle != 0L
    }

    fun ask(prompt: String, maxTokens: Int, stop: String): String? =
        if (handle == 0L) null else answer(handle, prompt.toByteArray(), maxTokens, stop.toByteArray())?.toString(Charsets.UTF_8)

    fun free() {
        if (handle != 0L) close(handle)
        handle = 0L
    }

    companion object {
        /** Built for Arm chips with dot-product instructions (about 2018 onwards). */
        val supported: Boolean by lazy {
            if (!android.os.Build.SUPPORTED_ABIS.first().startsWith("arm")) return@lazy true
            val cpu = runCatching { File("/proc/cpuinfo").readText() }.getOrDefault("")
            "asimddp" in cpu && "asimdhp" in cpu
        }

        /** Phones mix fast and slow cores, and waiting for a slow one holds up the rest. */
        fun fastCores(): Int {
            val n = Runtime.getRuntime().availableProcessors()
            val speeds = (0 until n).mapNotNull {
                runCatching { File("/sys/devices/system/cpu/cpu$it/cpufreq/cpuinfo_max_freq").readText().trim().toInt() }.getOrNull()
            }
            val fast = if (speeds.size == n) speeds.count { it > speeds.min() } else 0
            return (if (fast > 0) fast else n / 2).coerceIn(2, 4)
        }
    }
}
