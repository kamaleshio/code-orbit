package com.codeorbit.app

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val aesGcmEngine by lazy {
        AesGcmCipherEngine(AndroidKeystoreKeyProvider())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.codeorbit.app/system_settings",
        ).setMethodCallHandler { call, result ->
            if (call.method == "openNotificationSettings") {
                try {
                    val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                            putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        }
                    } else {
                        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                            data = Uri.fromParts("package", packageName, null)
                        }
                    }
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    startActivity(intent)
                    result.success(true)
                } catch (_: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.codeorbit.app/keystore_crypto",
        ).setMethodCallHandler { call, result ->
            val key = call.argument<String>("key")
            when (call.method) {
                "encrypt" -> {
                    val plaintext = call.argument<String>("plaintext")
                    if (key.isNullOrBlank() || plaintext == null) {
                        result.error("CRYPTO_MALFORMED", "Missing key or plaintext argument.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(aesGcmEngine.encrypt(key, plaintext))
                    } catch (e: Exception) {
                        result.error("CRYPTO_ERROR", "Encryption failed.", null)
                    }
                }
                "decrypt" -> {
                    val payload = call.argument<String>("payload")
                    if (key.isNullOrBlank() || payload.isNullOrEmpty()) {
                        result.error("CRYPTO_MALFORMED", "Missing key or encrypted payload.", null)
                        return@setMethodCallHandler
                    }
                    try {
                        result.success(aesGcmEngine.decrypt(key, payload))
                    } catch (e: CorruptedCiphertextException) {
                        result.error("CRYPTO_AUTH_FAILED", e.message ?: "Authentication failed.", null)
                    } catch (e: Exception) {
                        result.error("CRYPTO_ERROR", "Decryption failed.", null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
