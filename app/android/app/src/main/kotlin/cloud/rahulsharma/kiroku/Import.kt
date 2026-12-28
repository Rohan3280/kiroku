package cloud.rahulsharma.kiroku

import android.content.Context
import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.net.Uri
import java.io.File
import java.nio.ByteOrder

/** Turns any audio file Android can play into the WAV the speech model wants. */
object Import {
    fun run(context: Context, from: Uri, to: File): Double {
        val ex = MediaExtractor()
        ex.setDataSource(context, from, null)
        val track = (0 until ex.trackCount).firstOrNull { ex.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true }
            ?: throw IllegalArgumentException("no audio")
        ex.selectTrack(track)
        var format = ex.getTrackFormat(track)
        val codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME)!!)
        val wav = Wav(to)
        try {
            codec.configure(format, null, null, 0)
            codec.start()
            var mix = Resampler(format)
            val info = MediaCodec.BufferInfo()
            var fed = false
            while (true) {
                if (!fed) {
                    val i = codec.dequeueInputBuffer(10000)
                    if (i >= 0) {
                        val n = ex.readSampleData(codec.getInputBuffer(i)!!, 0)
                        if (n < 0) { codec.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM); fed = true }
                        else { codec.queueInputBuffer(i, 0, n, ex.sampleTime, 0); ex.advance() }
                    }
                }
                val o = codec.dequeueOutputBuffer(info, 10000)
                if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) { format = codec.outputFormat; mix = Resampler(format) }
                if (o < 0) continue
                if (info.size > 0) {
                    val b = codec.getOutputBuffer(o)!!.order(ByteOrder.LITTLE_ENDIAN)
                    b.position(info.offset).limit(info.offset + info.size)
                    val out = mix.take(b)
                    wav.write(out, out.size)
                }
                codec.releaseOutputBuffer(o, false)
                if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) break
            }
        } finally {
            wav.close()
            runCatching { codec.stop() }
            codec.release()
            ex.release()
        }
        return wav.seconds
    }

    /** Mixes to one channel and averages down to 16 kHz. */
    private class Resampler(f: MediaFormat) {
        private val rate = f.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        private val channels = f.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        private val float = f.containsKey(MediaFormat.KEY_PCM_ENCODING) && f.getInteger(MediaFormat.KEY_PCM_ENCODING) == AudioFormat.ENCODING_PCM_FLOAT
        private var phase = 0L // counts in units of 1 / (rate * 16000) seconds
        private var sum = 0.0
        private var count = 0
        private var last = 0.0

        fun take(b: java.nio.ByteBuffer): ShortArray {
            val frames = b.remaining() / ((if (float) 4 else 2) * channels)
            val out = ShortArray((frames.toLong() * Wav.RATE / rate + 2).toInt())
            var n = 0
            repeat(frames) {
                var v = 0.0
                repeat(channels) { v += if (float) b.float.toDouble() else b.short / 32768.0 }
                v /= channels
                sum += v
                count++
                phase += Wav.RATE
                while (phase >= rate) {
                    phase -= rate
                    if (count > 0) last = sum / count
                    sum = 0.0
                    count = 0
                    if (n < out.size) out[n++] = (last * 32767).toInt().coerceIn(-32768, 32767).toShort()
                }
            }
            return out.copyOf(n)
        }
    }
}
