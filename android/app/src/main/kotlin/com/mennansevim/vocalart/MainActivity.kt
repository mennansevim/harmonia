package com.mennansevim.vocalart

import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        AudioCodec.register(messenger)
        MethodChannel(messenger, "vocalart/review_pilot_storage").setMethodCallHandler { call, result ->
            if (call.method != "getPrivateDirectory") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                val parent = noBackupFilesDir ?: throw IllegalStateException()
                val directory = File(parent, "review_pilot_v1")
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
