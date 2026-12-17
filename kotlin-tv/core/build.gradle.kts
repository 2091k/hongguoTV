plugins { kotlin("jvm"); application }
kotlin { jvmToolchain(17) }

// Build-time update repository. CI injects GITHUB_REPOSITORY automatically;
// local builds may set HONGGUOTV_REPOSITORY. The value is frozen into the
// APK so installed clients keep checking the repository that built them.
val updateRepository = (System.getenv("GITHUB_REPOSITORY") ?: System.getenv("HONGGUOTV_REPOSITORY") ?: "N3urda/hongguoTV")
val generatedUpdateConfig = layout.buildDirectory.dir("generated/update-config")
val updateConfigFile = generatedUpdateConfig.file("UpdateConfig.kt")
updateConfigFile.asFile.apply {
    parentFile.mkdirs()
    writeText("package com.hongguotv.core\n\ninternal const val UPDATE_REPOSITORY = \"$updateRepository\"\n")
}
sourceSets.main.kotlin.srcDir(generatedUpdateConfig)

dependencies {
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("org.bouncycastle:bcprov-jdk18on:1.79")
    implementation("org.json:json:20240303")
    implementation("org.jsoup:jsoup:1.23.2")
    testImplementation("junit:junit:4.13.2")
}
application { mainClass.set("com.hongguotv.core.ProbeKt") }
