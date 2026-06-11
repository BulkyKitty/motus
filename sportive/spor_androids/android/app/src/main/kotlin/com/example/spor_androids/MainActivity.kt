package com.example.spor_androids

import com.example.spor_androids.api.MarketApiBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob

class MainActivity : FlutterActivity() {
    private val apiScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val bridge = MarketApiBridge(apiScope)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "market_api")
            .setMethodCallHandler { call, result -> bridge.handle(call, result) }
    }
}
