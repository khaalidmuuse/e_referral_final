// Top-level Gradle build file for the Android app (Kotlin DSL)

import org.gradle.api.tasks.compile.JavaCompile

plugins {
    // ✅ Use the version bundled with Flutter (do NOT specify a version here)
    id("com.android.application") apply false
    id("org.jetbrains.kotlin.android") apply false

    // ✅ Google Services plugin version is still required
    id("com.google.gms.google-services") version "4.4.4" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

// ✅ Custom build directory configuration
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // ✅ Only set Java compatibility for our app module, not all dependencies
    // This prevents conflicts with dependencies that use different Java versions
    if (project.name == "app") {
        tasks.withType(JavaCompile::class.java).configureEach {
            sourceCompatibility = "17"
            targetCompatibility = "17"
        }
    }
}

// ✅ Ensure the app module evaluates before other modules
subprojects {
    project.evaluationDependsOn(":app")
}

// ✅ Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
