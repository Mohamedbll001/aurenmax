package com.aurenmax.ai

import com.aurenmax.ai.reminders.ReminderBridge
import com.aurenmax.ai.scan.ScanBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var scanBridge: ScanBridge? = null
    private var progressShareBridge: ProgressShareBridge? = null
    private var reminderBridge: ReminderBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        scanBridge = ScanBridge(this, flutterEngine)
        progressShareBridge = ProgressShareBridge(this, flutterEngine)
        reminderBridge = ReminderBridge(this, flutterEngine)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        scanBridge?.permissions(requestCode, grantResults)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        scanBridge?.dispose()
        scanBridge = null
        progressShareBridge?.dispose()
        progressShareBridge = null
        reminderBridge?.dispose()
        reminderBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
