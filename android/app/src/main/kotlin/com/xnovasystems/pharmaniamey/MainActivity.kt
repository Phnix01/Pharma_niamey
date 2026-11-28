package com.xnovasystems.pharmaniamey

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.Process
import android.os.SystemClock
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Canal `pharma/appareil` (D-27) : sert uniquement à choisir la version courte du splash.
 * Méthode `infos` -> { faibleMemoire: Boolean, msDepuisDemarrage: Long }.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pharma/appareil")
            .setMethodCallHandler { appel, resultat ->
                if (appel.method == "infos") {
                    val gestionnaire = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val depuis = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                        SystemClock.elapsedRealtime() - Process.getStartElapsedRealtime()
                    } else {
                        -1L
                    }
                    resultat.success(
                        mapOf(
                            "faibleMemoire" to gestionnaire.isLowRamDevice,
                            "msDepuisDemarrage" to depuis,
                        )
                    )
                } else {
                    resultat.notImplemented()
                }
            }
    }
}
