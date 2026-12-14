package ae.rush.rush_customer

import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Exposes the Maps key (from AndroidManifest meta-data) plus the app's
        // package + signing SHA-1 so Dart can call Places / Geocoding REST APIs
        // with an Android-restricted key.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "rush/maps_config")
            .setMethodCallHandler { call, result ->
                if (call.method == "get") {
                    result.success(
                        mapOf(
                            "apiKey" to mapsApiKey(),
                            "package" to packageName,
                            "cert" to signingSha1(),
                        ),
                    )
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun mapsApiKey(): String? = try {
        @Suppress("DEPRECATION")
        packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
            .metaData?.getString("com.google.android.geo.API_KEY")
    } catch (e: Exception) {
        null
    }

    private fun signingSha1(): String? = try {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION")
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES).signatures
        }
        signatures?.firstOrNull()?.let { sig ->
            MessageDigest.getInstance("SHA1").digest(sig.toByteArray())
                .joinToString("") { "%02X".format(it) }
        }
    } catch (e: Exception) {
        null
    }
}
