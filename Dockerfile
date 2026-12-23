# syntax=docker/dockerfile:1
# Compile and test on the builder's native CPU; the JAR is shared by both runtime images.
FROM --platform=$BUILDPLATFORM eclipse-temurin:17-jdk-jammy AS java17

FROM --platform=$BUILDPLATFORM eclipse-temurin:25-jdk-jammy AS build
COPY --from=java17 /opt/java/openjdk /opt/java/java17
WORKDIR /workspace
COPY . .
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew \
    && ./gradlew --no-daemon -Porg.gradle.java.installations.paths=/opt/java/java17 \
       test bootJar \
    && cp build/libs/*.jar /tmp/app.jar

FROM eclipse-temurin:25-jre-jammy AS runtime
LABEL org.opencontainers.image.source="https://github.com/bl-g/NPlusOneFrontendAI"
RUN groupadd --gid 10001 nplusone \
    && useradd --uid 10001 --gid nplusone --no-create-home nplusone
WORKDIR /app
USER nplusone
EXPOSE 8082
ENTRYPOINT ["java", "-jar", "/app/app.jar"]

# CI packages the JAR already built and tested by the workflow.
FROM runtime AS prebuilt
COPY --chown=nplusone:nplusone .docker-artifacts/*.jar app.jar

# Keep the default local Docker build compiling and testing from source.
FROM runtime AS local
COPY --from=build --chown=nplusone:nplusone /tmp/app.jar app.jar
