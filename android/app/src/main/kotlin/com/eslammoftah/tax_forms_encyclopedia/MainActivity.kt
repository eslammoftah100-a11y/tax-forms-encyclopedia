package com.eslammoftah.tax_forms_encyclopedia

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // الخروج أثناء تنزيل التحديث: التطبيق ينتقل للخلفية بدل إغلاقه، فيكمل التنزيل.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "taxforms/app").setMethodCallHandler { call, result ->
            if (call.method == "moveToBack") {
                moveTaskToBack(true)
                result.success(true)
            } else {
                result.notImplemented()
            }
        }
    }
}
