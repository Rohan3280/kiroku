package cloud.rahulsharma.kiroku

import java.io.File
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder

/** Writes 16 kHz mono 16-bit WAV, the format the speech model wants. */
class Wav(file: File) {
    private val out = RandomAccessFile(file, "rw").apply { setLength(0); write(ByteArray(HEADER)) }
    private var bytes = 0L
    private var saved = 0L
    val seconds get() = bytes / 2.0 / RATE

    fun write(samples: ShortArray, count: Int) {
        val b = ByteBuffer.allocate(count * 2).order(ByteOrder.LITTLE_ENDIAN)
        b.asShortBuffer().put(samples, 0, count)
        out.write(b.array())
        bytes += b.capacity()
        // Keep the header right every few seconds, so a dead battery loses almost nothing.
        if (bytes - saved > RATE * 2 * 5) saveHeader()
    }

    private fun saveHeader() {
        val h = ByteBuffer.allocate(HEADER).order(ByteOrder.LITTLE_ENDIAN)
        h.put("RIFF".toByteArray()).putInt((bytes + 36).toInt()).put("WAVEfmt ".toByteArray())
        h.putInt(16).putShort(1).putShort(1).putInt(RATE).putInt(RATE * 2).putShort(2).putShort(16)
        h.put("data".toByteArray()).putInt(bytes.toInt())
        out.seek(0)
        out.write(h.array())
        out.seek(HEADER + bytes)
        saved = bytes
    }

    fun close() {
        saveHeader()
        out.close()
    }

    companion object {
        const val RATE = 16000
        const val HEADER = 44
    }
}
