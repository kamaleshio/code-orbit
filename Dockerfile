# syntax=docker/dockerfile:1.4

# ------------------------------------------------------------------------------
# Stage 1: Base image with OS tools, Java 17, Android SDK & Flutter SDK
# ------------------------------------------------------------------------------
FROM ubuntu:22.04 AS base

ARG FLUTTER_VERSION=3.27.3
ARG ANDROID_CMD_TOOLS_VERSION=11076708
ARG ANDROID_COMPILE_SDK=34
ARG ANDROID_BUILD_TOOLS=34.0.0

ENV DEBIAN_FRONTEND=noninteractive
ENV JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64
ENV ANDROID_HOME=/opt/android-sdk
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${JAVA_HOME}/bin:${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${ANDROID_HOME}/cmdline-tools/latest/bin:${ANDROID_HOME}/platform-tools:${PATH}"

RUN sed -i 's|http://archive.ubuntu.com/ubuntu/|http://mirrors.edge.kernel.org/ubuntu/|g' /etc/apt/sources.list && \
    sed -i 's|http://security.ubuntu.com/ubuntu/|http://mirrors.edge.kernel.org/ubuntu/|g' /etc/apt/sources.list && \
    apt-get update && apt-get install -y --no-install-recommends \
    bash \
    curl \
    git \
    unzip \
    xz-utils \
    zip \
    ca-certificates \
    openjdk-17-jdk-headless \
    libglu1-mesa \
    libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Android Command-Line Tools & Platform packages
RUN mkdir -p ${ANDROID_HOME}/cmdline-tools && \
    curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMD_TOOLS_VERSION}_latest.zip" -o /tmp/cmdline-tools.zip && \
    unzip -q /tmp/cmdline-tools.zip -d ${ANDROID_HOME}/cmdline-tools && \
    mv ${ANDROID_HOME}/cmdline-tools/cmdline-tools ${ANDROID_HOME}/cmdline-tools/latest && \
    rm /tmp/cmdline-tools.zip && \
    yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-${ANDROID_COMPILE_SDK}" "build-tools;${ANDROID_BUILD_TOOLS}"

# Install Flutter SDK from git shallow clone
RUN git clone -b ${FLUTTER_VERSION} --depth 1 https://github.com/flutter/flutter.git ${FLUTTER_HOME} && \
    git config --system --add safe.directory ${FLUTTER_HOME} && \
    flutter config --no-analytics && \
    dart --disable-analytics && \
    (flutter precache --universal || flutter precache || true)

# Create non-root developer user
RUN useradd -ms /bin/bash -u 1000 developer && \
    mkdir -p /home/developer/.pub-cache /home/developer/.gradle /app && \
    chown -R developer:developer ${FLUTTER_HOME} ${ANDROID_HOME} /home/developer /app

USER developer
WORKDIR /app
ENV PUB_CACHE=/home/developer/.pub-cache
ENV PATH="/home/developer/.pub-cache/bin:${PATH}"

RUN git config --global --add safe.directory ${FLUTTER_HOME} && \
    flutter config --no-analytics && \
    dart --disable-analytics

# ------------------------------------------------------------------------------
# Stage 2: Dependencies caching
# ------------------------------------------------------------------------------
FROM base AS deps

COPY --chown=developer:developer pubspec.yaml ./
COPY --chown=developer:developer pubspec.lock* ./

RUN flutter pub get

# ------------------------------------------------------------------------------
# Stage 3: CI (Codegen, format check, analyze, test)
# ------------------------------------------------------------------------------
FROM deps AS ci

COPY --chown=developer:developer . .

RUN flutter pub get && \
    dart run build_runner build --delete-conflicting-outputs && \
    dart format . && \
    dart format --output=none --set-exit-if-changed . && \
    flutter analyze && \
    flutter test

CMD ["bash", "-c", "dart run build_runner build --delete-conflicting-outputs && dart format --output=none --set-exit-if-changed . && flutter analyze && flutter test"]

# ------------------------------------------------------------------------------
# Stage 4: APK Build
# ------------------------------------------------------------------------------
FROM ci AS apk

USER root
RUN mkdir -p /out && chown -R developer:developer /out
USER developer

RUN flutter build apk --release && \
    cp build/app/outputs/flutter-apk/app-release.apk /out/app-release.apk

CMD ["cp", "/out/app-release.apk", "/dist/app-release.apk"]

# ------------------------------------------------------------------------------
# Stage 5: Web Build
# ------------------------------------------------------------------------------
FROM ci AS web-build

RUN flutter build web --release

# ------------------------------------------------------------------------------
# Stage 6: Web Nginx Server (Preview)
# ------------------------------------------------------------------------------
FROM nginx:alpine AS web

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=web-build /app/build/web /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
