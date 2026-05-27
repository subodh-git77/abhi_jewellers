import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 🔥 Fix build directory location
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

// 🔥 Apply same build dir to subprojects
subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// 🔥 Ensure app builds first
subprojects {
    project.evaluationDependsOn(":app")
}

// 🔥 Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
