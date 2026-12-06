import java.security.KeyStore
import java.security.MessageDigest
import java.security.PrivateKey
import java.util.Properties
import javax.naming.ldap.LdapName

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystorePropertiesFile = providers.environmentVariable("AURENMAX_SIGNING_PROPERTIES")
    .orNull?.let { file(it) } ?: rootProject.file("key.properties")
val keystoreProperties = Properties().apply {
    if (keystorePropertiesFile.isFile) {
        keystorePropertiesFile.inputStream().use { load(it) }
    }
}
val productionKeystore = keystoreProperties.getProperty("storeFile")
    ?.takeIf { it.isNotBlank() }?.let { file(it) }

android {
    namespace = "com.aurenmax.ai"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("production") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = productionKeystore
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.aurenmax.ai"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "AurenMax"
    }

    flavorDimensions += "distribution"
    productFlavors {
        create("internal") {
            dimension = "distribution"
            applicationIdSuffix = ".internal"
            manifestPlaceholders["appLabel"] = "AurenMax Internal"
            signingConfig = signingConfigs.getByName("debug")
        }
        create("production") {
            dimension = "distribution"
            signingConfig = signingConfigs.getByName("production")
        }
    }
}

androidComponents {
    beforeVariants(selector().withFlavor("distribution" to "production")) {
        if (it.buildType != "release") it.enable = false
    }
}

val verifyProductionSigning = tasks.register("verifyProductionSigning") {
    doLast {
        val storePassword = keystoreProperties.getProperty("storePassword")
        val keyPassword = keystoreProperties.getProperty("keyPassword")
        val alias = keystoreProperties.getProperty("keyAlias")
        val expected = keystoreProperties.getProperty("certificateSha256", "")
            .filterNot { it.isWhitespace() || it == ':' }.lowercase()
        val store = productionKeystore
        if (store == null || !store.isFile || storePassword.isNullOrBlank() ||
            keyPassword.isNullOrBlank() || alias.isNullOrBlank() ||
            !expected.matches(Regex("[0-9a-f]{64}"))
        ) {
            throw GradleException("Production signing requires an upload keystore, credentials and SHA-256 certificate fingerprint.")
        }
        val certificate = try {
            val keys = KeyStore.getInstance(store, storePassword.toCharArray())
            if (keys.getKey(alias, keyPassword.toCharArray()) !is PrivateKey) null
            else keys.getCertificate(alias) as? java.security.cert.X509Certificate
        } catch (_: Exception) {
            null
        } ?: throw GradleException("Production signing could not open the configured private key.")
        val subject = LdapName(certificate.subjectX500Principal.name)
        val debug = subject.rdns.any { it.type.equals("CN", true) && it.value.toString().equals("Android Debug", true) }
        val actual = MessageDigest.getInstance("SHA-256").digest(certificate.encoded)
            .joinToString("") { "%02x".format(it) }
        if (debug || actual != expected) {
            throw GradleException("Production signing certificate is debug-signed or does not match the expected SHA-256 fingerprint.")
        }
    }
}

tasks.matching { it.name == "preProductionReleaseBuild" }.configureEach {
    dependsOn(verifyProductionSigning)
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.camera:camera-camera2:1.5.3")
    implementation("androidx.camera:camera-lifecycle:1.5.3")
    implementation("androidx.camera:camera-view:1.5.3")
    implementation("com.google.mlkit:face-detection:16.1.7")
}

flutter {
    source = "../.."
}
