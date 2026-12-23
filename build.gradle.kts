plugins {
    java
    id("org.springframework.boot") version "3.5.10"
}
group = "io.github.bl-g.nplusone"
repositories { mavenCentral() }
java { toolchain { languageVersion.set(JavaLanguageVersion.of(17)) } }
tasks.withType<JavaCompile>().configureEach {
    options.release.set(17)
    options.encoding = "UTF-8"
    options.compilerArgs.add("-parameters")
}
dependencies {
    implementation(platform("org.springframework.boot:spring-boot-dependencies:3.5.10"))
    implementation("org.springframework.boot:spring-boot-starter-web")
    implementation("org.springframework.boot:spring-boot-starter-thymeleaf")
}
