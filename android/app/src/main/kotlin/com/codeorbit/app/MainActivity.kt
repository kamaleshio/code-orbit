package com.codeorbit.app

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.ExifInterface
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val aesGcmEngine by lazy {
        AesGcmVaultHolder.engine
    }

    private val photoExecutor = Executors.newSingleThreadExecutor()
    private var pendingPhotoResult: MethodChannel.Result? = null
    private var pendingCaptureFile: File? = null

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
                    } catch (_: Exception) {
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
                    } catch (_: Exception) {
                        result.error("CRYPTO_ERROR", "Decryption failed.", null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.codeorbit.app/profile_photo",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isCameraAvailable" -> {
                    val hasHardware = packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY)
                    val captureIntent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                    val canResolve = captureIntent.resolveActivity(packageManager) != null
                    result.success(hasHardware && canResolve)
                }
                "pickFromGallery" -> launchGalleryPicker(result)
                "takePhoto" -> launchCameraCapture(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun launchGalleryPicker(result: MethodChannel.Result) {
        if (pendingPhotoResult != null) {
            result.error("IN_PROGRESS", "A photo selection request is already running.", null)
            return
        }
        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            Intent(MediaStore.ACTION_PICK_IMAGES).apply {
                type = "image/*"
            }
        } else {
            Intent(Intent.ACTION_GET_CONTENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "image/*"
            }
        }
        val chooser = if (intent.resolveActivity(packageManager) != null) {
            intent
        } else {
            Intent(Intent.ACTION_GET_CONTENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "image/*"
            }
        }
        if (chooser.resolveActivity(packageManager) == null) {
            result.error("PICKER_UNAVAILABLE", "No photo picker is available on this device.", null)
            return
        }
        pendingPhotoResult = result
        @Suppress("DEPRECATION")
        startActivityForResult(chooser, REQUEST_PICK_GALLERY)
    }

    private fun launchCameraCapture(result: MethodChannel.Result) {
        if (pendingPhotoResult != null) {
            result.error("IN_PROGRESS", "A photo selection request is already running.", null)
            return
        }
        val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
        if (intent.resolveActivity(packageManager) == null) {
            result.error("NO_CAMERA", "No camera app is available on this device.", null)
            return
        }
        try {
            val captureDir = File(cacheDir, "profile_capture").apply { mkdirs() }
            val tempFile = File(captureDir, "capture_${UUID.randomUUID()}.jpg")
            val photoUri = FileProvider.getUriForFile(
                this,
                "${packageName}.fileprovider",
                tempFile,
            )
            pendingCaptureFile = tempFile
            pendingPhotoResult = result
            intent.putExtra(MediaStore.EXTRA_OUTPUT, photoUri)
            intent.addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_TAKE_PHOTO)
        } catch (_: Exception) {
            pendingCaptureFile?.delete()
            pendingCaptureFile = null
            pendingPhotoResult = null
            result.error("CAMERA_ERROR", "Could not start camera capture.", null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_PICK_GALLERY && requestCode != REQUEST_TAKE_PHOTO) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }

        val callback = pendingPhotoResult ?: return
        pendingPhotoResult = null

        if (resultCode != Activity.RESULT_OK) {
            pendingCaptureFile?.delete()
            pendingCaptureFile = null
            callback.error("CANCELLED", "Photo selection cancelled.", null)
            return
        }

        if (requestCode == REQUEST_PICK_GALLERY) {
            val uri = data?.data
            if (uri == null) {
                callback.error("CANCELLED", "No image was selected.", null)
                return
            }
            photoExecutor.execute {
                val savedPath = persistOptimizedUri(uri)
                runOnUiThread {
                    if (savedPath != null) {
                        callback.success(savedPath)
                    } else {
                        callback.error("INVALID_IMAGE", "Unsupported or corrupted image file.", null)
                    }
                }
            }
        } else {
            val captured = pendingCaptureFile
            pendingCaptureFile = null
            if (captured == null || !captured.exists() || captured.length() <= 0L) {
                callback.error("INVALID_IMAGE", "Captured photo could not be read.", null)
                return
            }
            photoExecutor.execute {
                val savedPath = persistOptimizedFile(captured)
                captured.delete()
                runOnUiThread {
                    if (savedPath != null) {
                        callback.success(savedPath)
                    } else {
                        callback.error("INVALID_IMAGE", "Captured photo could not be processed.", null)
                    }
                }
            }
        }
    }

    private fun persistOptimizedUri(uri: Uri): String? {
        return try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            contentResolver.openInputStream(uri)?.use { stream ->
                BitmapFactory.decodeStream(stream, null, bounds)
            }
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

            val sampleSize = computeInSampleSize(bounds.outWidth, bounds.outHeight, MAX_DIMENSION_PX)
            val decodeOpts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
            val decoded = contentResolver.openInputStream(uri)?.use { stream ->
                BitmapFactory.decodeStream(stream, null, decodeOpts)
            } ?: return null

            val orientation = contentResolver.openInputStream(uri)?.use { stream ->
                ExifInterface(stream).getAttributeInt(
                    ExifInterface.TAG_ORIENTATION,
                    ExifInterface.ORIENTATION_NORMAL,
                )
            } ?: ExifInterface.ORIENTATION_NORMAL

            saveNormalizedAvatar(decoded, orientation)
        } catch (_: Exception) {
            null
        }
    }

    private fun persistOptimizedFile(sourceFile: File): String? {
        return try {
            val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
            BitmapFactory.decodeFile(sourceFile.absolutePath, bounds)
            if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null

            val sampleSize = computeInSampleSize(bounds.outWidth, bounds.outHeight, MAX_DIMENSION_PX)
            val decodeOpts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
            val decoded = BitmapFactory.decodeFile(sourceFile.absolutePath, decodeOpts) ?: return null
            val orientation = ExifInterface(sourceFile.absolutePath).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )

            saveNormalizedAvatar(decoded, orientation)
        } catch (_: Exception) {
            null
        }
    }

    private fun saveNormalizedAvatar(source: Bitmap, exifOrientation: Int): String? {
        var oriented = source
        try {
            val matrix = Matrix()
            when (exifOrientation) {
                ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
                ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
                ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
                ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
                ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            }
            if (!matrix.isIdentity) {
                oriented = Bitmap.createBitmap(source, 0, 0, source.width, source.height, matrix, true)
                if (oriented != source) {
                    source.recycle()
                }
            }

            val maxSide = maxOf(oriented.width, oriented.height)
            val finalBitmap = if (maxSide > MAX_DIMENSION_PX) {
                val scale = MAX_DIMENSION_PX.toFloat() / maxSide.toFloat()
                val targetW = maxOf(1, (oriented.width * scale).toInt())
                val targetH = maxOf(1, (oriented.height * scale).toInt())
                val scaled = Bitmap.createScaledBitmap(oriented, targetW, targetH, true)
                if (scaled != oriented) {
                    oriented.recycle()
                }
                scaled
            } else {
                oriented
            }

            val outDir = File(filesDir, "profile_photos").apply { mkdirs() }
            val target = File(outDir, "avatar_${System.currentTimeMillis()}.jpg")
            FileOutputStream(target).use { out ->
                finalBitmap.compress(Bitmap.CompressFormat.JPEG, 88, out)
                out.flush()
            }
            finalBitmap.recycle()
            return target.absolutePath
        } catch (_: Exception) {
            return null
        }
    }

    private fun computeInSampleSize(width: Int, height: Int, maxDim: Int): Int {
        var inSampleSize = 1
        while ((width / inSampleSize) > maxDim * 2 || (height / inSampleSize) > maxDim * 2) {
            inSampleSize *= 2
        }
        return inSampleSize
    }

    companion object {
        private const val REQUEST_PICK_GALLERY = 4101
        private const val REQUEST_TAKE_PHOTO = 4102
        private const val MAX_DIMENSION_PX = 512
    }
}

private object AesGcmVaultHolder {
    val engine by lazy {
        AesGcmCipherEngine(AndroidKeystoreKeyProvider())
    }
}
