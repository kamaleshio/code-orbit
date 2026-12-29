package com.codeorbit.app

import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.nio.charset.StandardCharsets
import java.security.GeneralSecurityException
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.AEADBadTagException
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

interface SecretKeyProvider {
    fun getOrCreateKey(): SecretKey
}

/**
 * Hardware-backed Android Keystore AES-256-GCM key provider.
 * Keys never leave the Android Keystore boundary and require randomized encryption.
 */
class AndroidKeystoreKeyProvider(
    private val keyAlias: String = DEFAULT_KEY_ALIAS,
) : SecretKeyProvider {

    override fun getOrCreateKey(): SecretKey {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply { load(null) }
        val existing = keyStore.getKey(keyAlias, null)
        if (existing is SecretKey) {
            return existing
        }

        val generator = KeyGenerator.getInstance(
            KeyProperties.KEY_ALGORITHM_AES,
            ANDROID_KEYSTORE,
        )
        val spec = KeyGenParameterSpec.Builder(
            keyAlias,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(KEY_SIZE_BITS)
            .setRandomizedEncryptionRequired(true)
            .build()
        generator.init(spec)
        return generator.generateKey()
    }

    companion object {
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private const val DEFAULT_KEY_ALIAS = "com.codeorbit.app.vault.aes256gcm.v2"
        private const val KEY_SIZE_BITS = 256
    }
}

class CorruptedCiphertextException(message: String, cause: Throwable? = null) :
    SecurityException(message, cause)

/**
 * Authenticated AES-256-GCM codec with versioned wire format:
 *   co:gcm:v2:<base64url_nopad(iv_12 || ciphertext_with_16_byte_gcm_tag)>
 *
 * Every encryption draws a fresh 96-bit nonce from [SecureRandom] and binds the
 * logical storage slot [contextKey] as Additional Authenticated Data (AAD).
 * Corrupted, truncated, wrong-key, or tampered payloads always fail closed.
 */
class AesGcmCipherEngine(
    private val keyProvider: SecretKeyProvider,
    private val secureRandom: SecureRandom = SecureRandom(),
    private val base64Encoder: (ByteArray) -> String = { bytes ->
        Base64.encodeToString(bytes, Base64.URL_SAFE or Base64.NO_WRAP or Base64.NO_PADDING)
    },
    private val base64Decoder: (String) -> ByteArray = { encoded ->
        Base64.decode(encoded, Base64.URL_SAFE or Base64.NO_WRAP or Base64.NO_PADDING)
    },
) {

    fun encrypt(contextKey: String, plaintext: String): String {
        if (contextKey.isBlank()) {
            throw IllegalArgumentException("Storage context key must not be blank.")
        }
        val secretKey = keyProvider.getOrCreateKey()
        val iv = ByteArray(NONCE_LENGTH_BYTES).also { secureRandom.nextBytes(it) }
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, secretKey, GCMParameterSpec(GCM_TAG_LENGTH_BITS, iv))
        cipher.updateAAD(aadBytes(contextKey))

        val plaintextBytes = plaintext.toByteArray(StandardCharsets.UTF_8)
        val cipherBytes = cipher.doFinal(plaintextBytes)

        val combined = ByteArray(iv.size + cipherBytes.size)
        System.arraycopy(iv, 0, combined, 0, iv.size)
        System.arraycopy(cipherBytes, 0, combined, iv.size, cipherBytes.size)

        return "$VERSION_PREFIX${base64Encoder(combined)}"
    }

    fun decrypt(contextKey: String, envelope: String): String {
        if (contextKey.isBlank()) {
            throw IllegalArgumentException("Storage context key must not be blank.")
        }
        if (envelope.isEmpty() || !envelope.startsWith(VERSION_PREFIX)) {
            throw CorruptedCiphertextException("Unsupported or malformed encrypted payload header.")
        }

        val encodedBody = envelope.substring(VERSION_PREFIX.length)
        if (encodedBody.isEmpty()) {
            throw CorruptedCiphertextException("Encrypted payload body is empty.")
        }

        val combined = try {
            base64Decoder(encodedBody)
        } catch (e: IllegalArgumentException) {
            throw CorruptedCiphertextException("Malformed Base64URL ciphertext encoding.", e)
        }

        val minBytes = NONCE_LENGTH_BYTES + (GCM_TAG_LENGTH_BITS / 8)
        if (combined.size < minBytes) {
            throw CorruptedCiphertextException("Encrypted payload is truncated.")
        }

        val iv = combined.copyOfRange(0, NONCE_LENGTH_BYTES)
        val ciphertext = combined.copyOfRange(NONCE_LENGTH_BYTES, combined.size)

        return try {
            val secretKey = keyProvider.getOrCreateKey()
            val cipher = Cipher.getInstance(TRANSFORMATION)
            cipher.init(Cipher.DECRYPT_MODE, secretKey, GCMParameterSpec(GCM_TAG_LENGTH_BITS, iv))
            cipher.updateAAD(aadBytes(contextKey))
            val plaintextBytes = cipher.doFinal(ciphertext)
            String(plaintextBytes, StandardCharsets.UTF_8)
        } catch (e: AEADBadTagException) {
            throw CorruptedCiphertextException("AES-GCM authentication tag verification failed.", e)
        } catch (e: GeneralSecurityException) {
            throw CorruptedCiphertextException("AES-GCM decryption failed.", e)
        }
    }

    private fun aadBytes(contextKey: String): ByteArray =
        "codeorbit:secure_store:v2:$contextKey".toByteArray(StandardCharsets.UTF_8)

    companion object {
        const val VERSION_PREFIX = "co:gcm:v2:"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val NONCE_LENGTH_BYTES = 12
        private const val GCM_TAG_LENGTH_BITS = 128
    }
}
