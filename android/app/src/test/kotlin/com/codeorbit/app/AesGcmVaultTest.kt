package com.codeorbit.app

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Assert.fail
import org.junit.Test
import java.security.SecureRandom
import java.util.Base64
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey

class AesGcmVaultTest {

    private class InMemoryAes256KeyProvider(
        private val secretKey: SecretKey = generateAes256Key(),
    ) : SecretKeyProvider {
        override fun getOrCreateKey(): SecretKey = secretKey

        companion object {
            fun generateAes256Key(): SecretKey {
                val generator = KeyGenerator.getInstance("AES")
                generator.init(256, SecureRandom())
                return generator.generateKey()
            }
        }
    }

    private fun newJvmEngine(keyProvider: SecretKeyProvider = InMemoryAes256KeyProvider()): AesGcmCipherEngine {
        return AesGcmCipherEngine(
            keyProvider = keyProvider,
            secureRandom = SecureRandom(),
            base64Encoder = { bytes -> Base64.getUrlEncoder().withoutPadding().encodeToString(bytes) },
            base64Decoder = { encoded -> Base64.getUrlDecoder().decode(encoded) },
        )
    }

    @Test
    fun roundTripEncryptDecryptPreservesPlaintext() {
        val engine = newJvmEngine()
        val secret = "gho_exampleTokenValue_0123456789abcdef"

        val encrypted = engine.encrypt("auth_github_token", secret)
        assertTrue(encrypted.startsWith(AesGcmCipherEngine.VERSION_PREFIX))
        assertEquals(secret, engine.decrypt("auth_github_token", encrypted))
    }

    @Test
    fun repeatedEncryptionsUseDistinctNonces() {
        val engine = newJvmEngine()
        val plain = "LEETCODE_SESSION=abc123; csrftoken=def456"

        val ciphertexts = (1..30).map { engine.encrypt("auth_leetcode_session", plain) }.toSet()
        assertEquals(30, ciphertexts.size)
        ciphertexts.forEach {
            assertEquals(plain, engine.decrypt("auth_leetcode_session", it))
        }
    }

    @Test
    fun modifiedCiphertextAndTagAreRejected() {
        val engine = newJvmEngine()
        val encrypted = engine.encrypt("auth_github_token", "gho_sensitive_secret_payload")
        val raw = Base64.getUrlDecoder().decode(encrypted.removePrefix(AesGcmCipherEngine.VERSION_PREFIX))

        // Flip a byte inside ciphertext body
        val tamperedBody = raw.clone()
        tamperedBody[13] = (tamperedBody[13].toInt() xor 0x01).toByte()
        val tamperedBodyEnvelope =
            AesGcmCipherEngine.VERSION_PREFIX + Base64.getUrlEncoder().withoutPadding().encodeToString(tamperedBody)

        try {
            engine.decrypt("auth_github_token", tamperedBodyEnvelope)
            fail("Expected modified ciphertext to be rejected")
        } catch (expected: CorruptedCiphertextException) {
            assertTrue(expected.message?.isNotEmpty() == true)
        }

        // Flip a byte inside 16-byte GCM authentication tag (last byte)
        val tamperedTag = raw.clone()
        tamperedTag[tamperedTag.lastIndex] = (tamperedTag[tamperedTag.lastIndex].toInt() xor 0x80).toByte()
        val tamperedTagEnvelope =
            AesGcmCipherEngine.VERSION_PREFIX + Base64.getUrlEncoder().withoutPadding().encodeToString(tamperedTag)

        try {
            engine.decrypt("auth_github_token", tamperedTagEnvelope)
            fail("Expected modified authentication tag to be rejected")
        } catch (expected: CorruptedCiphertextException) {
            assertTrue(expected.message?.isNotEmpty() == true)
        }
    }

    @Test
    fun wrongKeyAndWrongContextAadAreRejected() {
        val engineA = newJvmEngine()
        val engineB = newJvmEngine()
        val encrypted = engineA.encrypt("auth_github_token", "secret-token")

        try {
            engineB.decrypt("auth_github_token", encrypted)
            fail("Expected wrong key to fail decryption")
        } catch (_: CorruptedCiphertextException) {
        }

        try {
            engineA.decrypt("auth_leetcode_session", encrypted)
            fail("Expected mismatched context AAD to fail decryption")
        } catch (_: CorruptedCiphertextException) {
        }
    }

    @Test
    fun emptyMalformedAndTruncatedPayloadsFailClosed() {
        val engine = newJvmEngine()
        val badInputs = listOf(
            "",
            "co:gcm:v1:AAAA",
            AesGcmCipherEngine.VERSION_PREFIX,
            "${AesGcmCipherEngine.VERSION_PREFIX}not-valid-base64!!!",
            "${AesGcmCipherEngine.VERSION_PREFIX}${Base64.getUrlEncoder().withoutPadding().encodeToString(ByteArray(20))}",
        )
        for (bad in badInputs) {
            try {
                engine.decrypt("auth_github_token", bad)
                fail("Expected malformed payload '$bad' to throw")
            } catch (_: CorruptedCiphertextException) {
            }
        }
        assertNotEquals("", AesGcmCipherEngine.VERSION_PREFIX)
    }
}
