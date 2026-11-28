package com.xnovasystems.pharmaniamey

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Canal `pharma/appareil` (D-27).
 * - `infos` -> { faibleMemoire: Boolean, msDepuisDemarrage: Long, lanceParNotification: Boolean } :
 *   choix de la version de l'ouverture (lot C) ; `lanceParNotification` permet de sauter le splash (D-25)
 *   sans attendre l'initialisation des notifications.
 * - `ouvrirReglagesCanal` { idCanal: String } -> Boolean : réglages du canal (son, vibration) en un geste
 *   (E-11 CA1), repli sur les réglages de notification de l'application.
 */
class MainActivity : FlutterActivity() {
    // Action posée par flutter_local_notifications sur l'intention d'une notification touchée.
    private val actionNotification = "SELECT_NOTIFICATION"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pharma/appareil")
            .setMethodCallHandler { appel, resultat ->
                when (appel.method) {
                    "infos" -> {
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
                                "lanceParNotification" to (intent?.action == actionNotification),
                            )
                        )
                    }
                    "ouvrirReglagesCanal" -> {
                        val idCanal = appel.argument<String>("idCanal")
                        resultat.success(ouvrirReglagesCanal(idCanal))
                    }
                    else -> resultat.notImplemented()
                }
            }
    }

    private fun ouvrirReglagesCanal(idCanal: String?): Boolean {
        val intentions = mutableListOf<Intent>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            if (idCanal != null) {
                intentions += Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    .putExtra(Settings.EXTRA_CHANNEL_ID, idCanal)
            }
            intentions += Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
        intentions += Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
        for (i in intentions) {
            try {
                startActivity(i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (e: Exception) {
                // Réglage absent sur ce constructeur : on essaie le suivant.
            }
        }
        return false
    }
}
