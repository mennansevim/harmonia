package com.mennansevim.vocalart

import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.Executors

/**
 * `vocalart/audio_codec`: shrinks a choir WAV to AAC before it goes to the
 * choir's Drive, and decodes it back to mono PCM16 for the loudness outline.
 * The Dart side keeps the WAV when anything here fails.
 */
object AudioCodec {
    private const val TIMEOUT_US = 10_000L
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "vocalart/audio_codec").setMethodCallHandler { call, result ->
            val from = call.argument<String>("from")
            val to = call.argument<String>("to")
            if (from == null || to == null) {
                result.error("bad_args", null, null)
                return@setMethodCallHandler
            }
            val work: (String, String) -> Unit = when (call.method) {
                "compress" -> ::compress
                "decode" -> ::decodeMono16
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            worker.execute {
                try {
                    File(to).delete()
                    work(from, to)
                    main.post { result.success(null) }
                } catch (e: Exception) {
                    File(to).delete()
                    main.post { result.error("codec", e.toString(), null) }
                }
            }
        }
    }

    private class Pcm(val rate: Int, val channels: Int, val data: ByteArray)

    /** PCM16 WAV only; anything else throws and the WAV is sent as it is. */
    private fun readPcm16Wav(file: File): Pcm {
        val bytes = file.readBytes()
        val view = ByteBuffer.wrap(bytes).order(ByteOrder.LITTLE_ENDIAN)
        fun tag(at: Int) = String(bytes, at, 4, Charsets.US_ASCII)
        require(bytes.size >= 44 && tag(0) == "RIFF" && tag(8) == "WAVE") { "Not a WAV" }
        var rate = 0
        var channels = 0
        var at = 12
        while (at + 8 <= bytes.size) {
            val id = tag(at)
            val size = view.getInt(at + 4)
            val body = at + 8
            if (id == "fmt ") {
                val format = view.getShort(body).toInt() and 0xFFFF
                channels = view.getShort(body + 2).toInt()
                rate = view.getInt(body + 4)
                val bits = view.getShort(body + 14).toInt()
                require((format == 1 || format == 0xFFFE) && bits == 16) { "Not PCM16" }
            } else if (id == "data") {
                require(rate > 0 && channels > 0) { "data before fmt" }
                val available = bytes.size - body
                val length = if (size <= 0 || size > available) available else size
                return Pcm(rate, channels, bytes.copyOfRange(body, body + length))
            }
            at = body + size + (size and 1)
        }
        throw IllegalArgumentException("WAV has no audio")
    }

    /** AAC-LC at 96 kbps per channel in an M4A (MPEG-4) container. */
    private fun compress(from: String, to: String) {
        val wav = readPcm16Wav(File(from))
        val format = MediaFormat.createAudioFormat(
            MediaFormat.MIMETYPE_AUDIO_AAC, wav.rate, wav.channels,
        ).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, 96_000 * wav.channels)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16_384)
        }
        val codec = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
        val muxer = MediaMuxer(to, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        val frameBytes = 2 * wav.channels
        val info = MediaCodec.BufferInfo()
        var track = -1
        var offset = 0
        var inputDone = false
        var outputDone = false
        try {
            codec.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            codec.start()
            while (!outputDone) {
                if (!inputDone) {
                    val i = codec.dequeueInputBuffer(TIMEOUT_US)
                    if (i >= 0) {
                        val buffer = codec.getInputBuffer(i)!!
                        buffer.clear()
                        val n = minOf(buffer.remaining() / frameBytes * frameBytes, wav.data.size - offset)
                        val pts = offset.toLong() / frameBytes * 1_000_000L / wav.rate
                        if (n <= 0) {
                            codec.queueInputBuffer(i, 0, 0, pts, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            inputDone = true
                        } else {
                            buffer.put(wav.data, offset, n)
                            codec.queueInputBuffer(i, 0, n, pts, 0)
                            offset += n
                        }
                    }
                }
                val o = codec.dequeueOutputBuffer(info, TIMEOUT_US)
                if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    track = muxer.addTrack(codec.outputFormat)
                    muxer.start()
                } else if (o >= 0) {
                    val buffer = codec.getOutputBuffer(o)!!
                    val config = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
                    if (!config && info.size > 0 && track >= 0) {
                        buffer.position(info.offset)
                        buffer.limit(info.offset + info.size)
                        muxer.writeSampleData(track, buffer, info)
                    }
                    codec.releaseOutputBuffer(o, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
                }
            }
            check(track >= 0) { "Encoder produced no audio" }
        } finally {
            codec.stop()
            codec.release()
            if (track >= 0) muxer.stop()
            muxer.release()
        }
    }

    /** Any file the platform can read as mono PCM16 WAV: channels are averaged. */
    private fun decodeMono16(from: String, to: String) {
        val extractor = MediaExtractor()
        extractor.setDataSource(from)
        val index = (0 until extractor.trackCount).first {
            extractor.getTrackFormat(it).getString(MediaFormat.KEY_MIME)?.startsWith("audio/") == true
        }
        extractor.selectTrack(index)
        val input = extractor.getTrackFormat(index)
        var rate = input.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        var channels = input.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        val codec = MediaCodec.createDecoderByType(input.getString(MediaFormat.KEY_MIME)!!)
        val mono = ByteArrayOutputStream()
        val info = MediaCodec.BufferInfo()
        var inputDone = false
        var outputDone = false
        try {
            codec.configure(input, null, null, 0)
            codec.start()
            while (!outputDone) {
                if (!inputDone) {
                    val i = codec.dequeueInputBuffer(TIMEOUT_US)
                    if (i >= 0) {
                        val n = extractor.readSampleData(codec.getInputBuffer(i)!!, 0)
                        if (n < 0) {
                            codec.queueInputBuffer(i, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            inputDone = true
                        } else {
                            codec.queueInputBuffer(i, 0, n, extractor.sampleTime, 0)
                            extractor.advance()
                        }
                    }
                }
                val o = codec.dequeueOutputBuffer(info, TIMEOUT_US)
                if (o == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
                    rate = codec.outputFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
                    channels = codec.outputFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
                } else if (o >= 0) {
                    val pcm = codec.getOutputBuffer(o)!!
                        .order(ByteOrder.LITTLE_ENDIAN)
                    pcm.position(info.offset)
                    pcm.limit(info.offset + info.size)
                    val samples = pcm.asShortBuffer()
                    while (samples.remaining() >= channels) {
                        var sum = 0
                        repeat(channels) { sum += samples.get() }
                        val v = sum / channels
                        mono.write(v and 0xFF)
                        mono.write((v shr 8) and 0xFF)
                    }
                    codec.releaseOutputBuffer(o, false)
                    if (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0) outputDone = true
                }
            }
        } finally {
            codec.stop()
            codec.release()
            extractor.release()
        }
        val data = mono.toByteArray()
        val header = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN).apply {
            put("RIFF".toByteArray(Charsets.US_ASCII))
            putInt(36 + data.size)
            put("WAVEfmt ".toByteArray(Charsets.US_ASCII))
            putInt(16)
            putShort(1)
            putShort(1)
            putInt(rate)
            putInt(rate * 2)
            putShort(2)
            putShort(16)
            put("data".toByteArray(Charsets.US_ASCII))
            putInt(data.size)
        }
        File(to).outputStream().use {
            it.write(header.array())
            it.write(data)
        }
    }
}
