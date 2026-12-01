plugins {
    // Tự tải JDK theo toolchain (Java 25) nếu máy chưa có
    id("org.gradle.toolchains.foojay-resolver-convention") version "1.0.0"
}

rootProject.name = "backend"
