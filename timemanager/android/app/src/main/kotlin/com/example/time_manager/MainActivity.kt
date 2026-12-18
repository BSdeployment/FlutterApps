package com.example.time_manager

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "time_manager/private_storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "directory") {
                    result.success(noBackupFilesDir.resolve("TimeManager").absolutePath)
                } else {
                    result.notImplemented()
                }
            }
    }
}
