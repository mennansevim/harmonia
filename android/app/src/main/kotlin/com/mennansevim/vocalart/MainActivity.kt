package com.mennansevim.vocalart

import android.speech.tts.TextToSpeech
import android.view.WindowManager
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var voice: TextToSpeech? = null
    private var ready = false
    private var pendingLine: Pair<String, String>? = null

    private fun speakPending() {
        val engine = voice ?: return
        val (text, language) = pendingLine ?: return
        pendingLine = null
        val localVoice = engine.voices?.firstOrNull {
            it.locale.toLanguageTag().equals(language, ignoreCase = true) && !it.isNetworkConnectionRequired
        } ?: return
        if (engine.setVoice(localVoice) == TextToSpeech.SUCCESS) {
            engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, "maestro_result")
        }
    }

    override fun onDestroy() {
        pendingLine = null
        voice?.shutdown()
        voice = null
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        AudioCodec.register(messenger)
        MethodChannel(messenger, "vocalart/maestro_voice").setMethodCallHandler { call, result ->
            when (call.method) {
                "announce" -> {
                    val text = call.argument<String>("text")
                    val language = call.argument<String>("language")
                    if (text != null && language != null) {
                        pendingLine = text to language
                        if (ready) speakPending()
                        else if (voice == null) {
                            voice = TextToSpeech(applicationContext) { status ->
                                runOnUiThread {
                                    ready = status == TextToSpeech.SUCCESS
                                    if (ready) speakPending() else {
                                        pendingLine = null
                                        voice?.shutdown()
                                        voice = null
                                    }
                                }
                            }
                        }
                    }
                }
                "stop" -> {
                    pendingLine = null
                    if (ready) voice?.stop()
                }
                else -> { result.notImplemented(); return@setMethodCallHandler }
            }
            result.success(null)
        }
        // The guided warm-ups keep the screen on while they run.
        MethodChannel(messenger, "vocalart/keep_awake").setMethodCallHandler { call, result ->
            val on = call.arguments as? Boolean
            if (call.method != "set" || on == null) {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
            if (on) window.addFlags(flag) else window.clearFlags(flag)
            result.success(null)
        }
        MethodChannel(messenger, "vocalart/review_pilot_storage").setMethodCallHandler { call, result ->
            val folder = when (call.method) {
                "getPrivateDirectory" -> "review_pilot_v1"
                // Kept melody-echo takes (P3): on this device only, no backup.
                "getKeptTakesDirectory" -> "kept_takes_v1"
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            try {
                val parent = noBackupFilesDir ?: throw IllegalStateException()
                val directory = File(parent, folder)
                if (!directory.isDirectory && !directory.mkdirs() && !directory.isDirectory) {
                    throw IllegalStateException()
                }
                result.success(directory.absolutePath)
            } catch (_: Exception) {
                result.error("pilot_storage_unavailable", "Private pilot storage unavailable", null)
            }
        }
    }
}
