package com.aurenmax.ai

import com.aurenmax.ai.scan.ScanBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var scanBridge: ScanBridge? = null
    private var progressShareBridge: ProgressShareBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        scanBridge = ScanBridge(this, flutterEngine)
        progressShareBridge = ProgressShareBridge(this, flutterEngine)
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
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
