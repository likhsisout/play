allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.projectDirectory
        .dir("../build")
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    plugins.withId("com.android.library") {
        val androidExt = project.extensions.findByName("android")
        if (androidExt != null) {
            try {
                val getNamespaceMethod = androidExt.javaClass.methods.firstOrNull { it.name == "getNamespace" && it.parameterCount == 0 }
                val setNamespaceMethod = androidExt.javaClass.methods.firstOrNull { it.name == "setNamespace" && it.parameterCount == 1 && it.parameterTypes[0] == String::class.java }
                if (getNamespaceMethod != null && setNamespaceMethod != null) {
                    val current = getNamespaceMethod.invoke(androidExt)
                    if (current == null || current.toString().isEmpty()) {
                        val knownNamespaces = mapOf(
                            "audio_service" to "com.ryanheise.audioservice",
                            "audio_session" to "com.ryanheise.audio_session",
                            "dynamic_color" to "io.material.plugins.dynamic_color",
                            "just_audio" to "com.ryanheise.just_audio",
                            "on_audio_query_android" to "com.lucasjosino.on_audio_query",
                            "permission_handler_android" to "com.baseflow.permissionhandler",
                            "sqflite_android" to "com.tekartik.sqflite",
                            "jni" to "com.github.dart_lang.jni",
                            "jni_flutter" to "com.github.dart_lang.jni_flutter"
                        )
                        val groupStr = project.group.toString()
                        val fallback = knownNamespaces[project.name]
                            ?: if (groupStr.isNotEmpty() && groupStr != "android") {
                                groupStr
                            } else {
                                "com.resonance.${project.name.replace('-', '_')}"
                            }
                        setNamespaceMethod.invoke(androidExt, fallback)
                        println("Resonance AGP fix: Injected namespace '$fallback' into project '${project.name}'")
                    }
                }
            } catch (e: Throwable) {
                println("Failed to inject namespace into ${project.name}: $e")
            }

            try {
                val getCompileSdk = androidExt.javaClass.methods.firstOrNull {
                    (it.name == "getCompileSdk" || it.name == "getCompileSdkVersion") && it.parameterCount == 0
                }
                val currentSdkStr = getCompileSdk?.invoke(androidExt)?.toString()?.replace("android-", "")
                val currentSdk = currentSdkStr?.toIntOrNull() ?: 0
                if (currentSdk in 1..35) {
                    val setInt = androidExt.javaClass.methods.firstOrNull {
                        (it.name == "setCompileSdk" || it.name == "setCompileSdkVersion" || it.name == "compileSdkVersion") &&
                        it.parameterCount == 1 && (it.parameterTypes[0] == Int::class.java || it.parameterTypes[0] == java.lang.Integer::class.java)
                    }
                    if (setInt != null) {
                        setInt.invoke(androidExt, 36)
                    } else {
                        val setStr = androidExt.javaClass.methods.firstOrNull {
                            (it.name == "setCompileSdk" || it.name == "setCompileSdkVersion" || it.name == "compileSdkVersion") &&
                            it.parameterCount == 1 && it.parameterTypes[0] == String::class.java
                        }
                        setStr?.invoke(androidExt, "android-36")
                    }
                    println("Resonance AGP fix: Upgraded compileSdk to 36 for ${project.name}")
                }
            } catch (e: Throwable) {
                println("Could not upgrade compileSdk for ${project.name}: $e")
            }
        }
    }
    if (project != rootProject && project.name != "app") {
        afterEvaluate {
            val androidExt = project.extensions.findByName("android")
            if (androidExt != null) {
                try {
                    val setCompileSdk = androidExt.javaClass.methods.firstOrNull {
                        (it.name == "setCompileSdk" || it.name == "setCompileSdkVersion" || it.name == "compileSdkVersion") &&
                        it.parameterCount == 1 && (it.parameterTypes[0] == Int::class.java || it.parameterTypes[0] == java.lang.Integer::class.java)
                    }
                    setCompileSdk?.invoke(androidExt, 36)
                    println("Resonance AGP fix: afterEvaluate upgraded compileSdk to 36 for ${project.name}")
                } catch (e: Throwable) {
                    println("Failed to upgrade compileSdk in afterEvaluate for ${project.name}: $e")
                }
            }
        }
    }

    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }

    tasks.configureEach {
        if (name.contains("Kotlin") || name.startsWith("compile")) {
            try {
                val getCompilerOptions = this.javaClass.getMethod("getCompilerOptions")
                val compilerOptions = getCompilerOptions.invoke(this)
                val getJvmTarget = compilerOptions.javaClass.getMethod("getJvmTarget")
                val jvmTargetProp = getJvmTarget.invoke(compilerOptions)
                val setMethod = jvmTargetProp.javaClass.getMethod("set", Any::class.java)
                val jvm17 = Class.forName("org.jetbrains.kotlin.gradle.dsl.JvmTarget").getField("JVM_17").get(null)
                setMethod.invoke(jvmTargetProp, jvm17)
            } catch (_: Throwable) {
                try {
                    val getKotlinOptions = this.javaClass.getMethod("getKotlinOptions")
                    val kotlinOptions = getKotlinOptions.invoke(this)
                    val setJvmTarget = kotlinOptions.javaClass.getMethod("setJvmTarget", String::class.java)
                    setJvmTarget.invoke(kotlinOptions, "17")
                } catch (_: Throwable) {}
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
