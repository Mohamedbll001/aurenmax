package com.aurenmax.ai.scan

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.io.IOException
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/** Calls are serialized by the bridge's vault executor. */
internal class PhotoVault(context: Context) {
    private val directory = File(context.noBackupFilesDir, "scan-photos")

    fun store(id: String, front: ByteArray, side: ByteArray) {
        val frontFile = file(id, "front")
        val sideFile = file(id, "side")
        require(front.size in 1..MAX_PHOTO_BYTES && side.size in 1..MAX_PHOTO_BYTES)
        check(!frontFile.exists() && !sideFile.exists())
        if (!directory.isDirectory && !directory.mkdirs()) throw IOException("Vault unavailable")
        val key = key(create = true)
        try {
            write(frontFile, front, key)
            write(sideFile, side, key)
        } catch (error: Exception) {
            runCatching { erase(id) }
            throw error
        }
    }

    fun read(id: String, angle: String): ByteArray {
        val path = file(id, angle)
        val encrypted = AtomicFile(path).openRead().use { stream ->
            require(stream.channel.size() in 33L..(MAX_PHOTO_BYTES + 32L))
            stream.readBytes()
        }
        require(encrypted.size in 33..MAX_PHOTO_BYTES + 32)
        require(encrypted.copyOfRange(0, HEADER.size).contentEquals(HEADER))
        val nonce = encrypted.copyOfRange(HEADER.size, HEADER.size + 12)
        return Cipher.getInstance("AES/GCM/NoPadding").run {
            init(Cipher.DECRYPT_MODE, key(create = false), GCMParameterSpec(128, nonce))
            updateAAD(path.name.toByteArray(Charsets.UTF_8))
            doFinal(encrypted, 16, encrypted.size - 16)
        }
    }

    fun erase(id: String) {
        for (angle in listOf("front", "side")) {
            val path = file(id, angle)
            AtomicFile(path).delete()
            for (suffix in listOf("", ".new", ".bak")) {
                if (File(path.path + suffix).exists()) throw IOException("Vault file remains")
            }
        }
    }

    fun reset() {
        if (directory.exists() && !directory.deleteRecursively()) throw IOException("Vault not erased")
        val store = keyStore()
        if (store.containsAlias(KEY_ALIAS)) store.deleteEntry(KEY_ALIAS)
    }

    private fun write(path: File, photo: ByteArray, key: SecretKey) {
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        require(cipher.iv.size == 12)
        cipher.updateAAD(path.name.toByteArray(Charsets.UTF_8))
        val ciphertext = cipher.doFinal(photo)
        val file = AtomicFile(path)
        val stream = file.startWrite()
        try {
            stream.write(HEADER)
            stream.write(cipher.iv)
            stream.write(ciphertext)
            file.finishWrite(stream)
        } catch (error: Exception) {
            file.failWrite(stream)
            throw error
        }
    }

    private fun file(id: String, angle: String): File {
        require(ID.matches(id) && (angle == "front" || angle == "side"))
        return File(directory, "$id-$angle.amv")
    }

    private fun key(create: Boolean): SecretKey {
        val store = keyStore()
        if (store.containsAlias(KEY_ALIAS)) return store.getKey(KEY_ALIAS, null) as SecretKey
        if (!create) throw IOException("Vault key missing")
        val existingFiles = directory.list() ?: throw IOException("Vault unavailable")
        if (existingFiles.isNotEmpty()) throw IOException("Vault key missing")
        return KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").run {
            init(
                KeyGenParameterSpec.Builder(
                    KEY_ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT,
                )
                    .setKeySize(256)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .build(),
            )
            generateKey()
        }
    }

    private fun keyStore() = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private companion object {
        const val KEY_ALIAS = "aurenmax_scan_photo_v1"
        val HEADER = byteArrayOf(65, 77, 86, 49)
        val ID = Regex("[0-9a-f]{32}")
    }
}
