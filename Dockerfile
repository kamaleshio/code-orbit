# ------------------------------------------------------------------------------
# Stage 1: Base image with OS tools, Java 17, Android SDK & Flutter SDK
# ------------------------------------------------------------------------------
FROM ubuntu:22.04 AS base

ARG FLUTTER_VERSION=3.27.3
ARG ANDROID_CMD_TOOLS_VERSION=11076708
ARG ANDROID_COMPILE_SDK=34
ARG ANDROID_BUILD_TOOLS=34.0.0

ENV DEBIAN_FRONTEND=noninteractive
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV ANDROID_HOME=/opt/android-sdk
ENV FLUTTER_HOME=/opt/flutter
ENV PATH="${PATH}:${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin:${ANDROID_SDK_ROOT}/platform-tools:${FLUTTER_HOME}/bin"

RUN printf '%s\n' \
        'Acquire::Retries "5";' \
        'Acquire::http::Timeout "30";' \
        'Acquire::https::Timeout "30";' \
        > /etc/apt/apt.conf.d/80-retries-timeouts && \
    apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates && \
    sed -i 's|http://archive.ubuntu.com/ubuntu/|https://archive.ubuntu.com/ubuntu/|g; s|http://security.ubuntu.com/ubuntu/|https://security.ubuntu.com/ubuntu/|g' /etc/apt/sources.list && \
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

RUN mkdir -p /opt/android-sdk/cmdline-tools && \
    curl -fsSL "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_CMD_TOOLS_VERSION}_latest.zip" -o /tmp/cmdline-tools.zip && \
    unzip -q /tmp/cmdline-tools.zip -d /opt/android-sdk/cmdline-tools && \
    mv /opt/android-sdk/cmdline-tools/cmdline-tools /opt/android-sdk/cmdline-tools/latest && \
    rm /tmp/cmdline-tools.zip && \
    yes | sdkmanager --licenses && \
    sdkmanager "platform-tools" "platforms;android-${ANDROID_COMPILE_SDK}" "build-tools;${ANDROID_BUILD_TOOLS}"

RUN git clone -b ${FLUTTER_VERSION} --depth 1 https://github.com/flutter/flutter.git /opt/flutter && \
    git config --system --add safe.directory /opt/flutter && \
    flutter config --no-analytics && \
    dart --disable-analytics && \
    (flutter precache --universal || flutter precache || true)

RUN useradd -ms /bin/bash -u 1000 developer && \
    mkdir -p /home/developer/.pub-cache /home/developer/.gradle /app && \
    chown -R developer:developer /opt/flutter /opt/android-sdk /home/developer /app

WORKDIR /app

USER developer

RUN git config --global --add safe.directory /opt/flutter && \
    flutter config --no-analytics && \
    dart --disable-analytics

# ------------------------------------------------------------------------------
# Stage 2: Dependencies caching
# ------------------------------------------------------------------------------
FROM base AS deps

COPY --chown=developer:developer pubspec.yaml ./
COPY --chown=developer:developer pubspec.lock* ./
COPY --chown=developer:developer l10n.yaml ./
COPY --chown=developer:developer lib/l10n ./lib/l10n

RUN flutter pub get && flutter gen-l10n

# ------------------------------------------------------------------------------
# Stage 3: CI (Codegen, format check, analyze, test)
# ------------------------------------------------------------------------------
FROM deps AS ci

COPY --chown=developer:developer . .

RUN flutter pub get && \
    flutter gen-l10n && \
    dart run build_runner build --delete-conflicting-outputs && \
    dart format . && \
    dart format --output=none --set-exit-if-changed . && \
    flutter analyze && \
    flutter test

CMD ["bash", "-c", "set -euo pipefail && flutter pub get && flutter gen-l10n && dart run build_runner build --delete-conflicting-outputs && dart format --output=none --set-exit-if-changed . && flutter analyze && flutter test"]

# ------------------------------------------------------------------------------
# Stage 4: APK Build (Minified, Obfuscated, Split-per-ABI + Universal)
# ------------------------------------------------------------------------------
FROM deps AS apk

USER root
RUN mkdir -p /out/symbols /dist && chown -R developer:developer /out /dist
USER developer

COPY --chown=developer:developer . .

RUN flutter pub get --offline && \
    flutter gen-l10n && \
    dart run build_runner build --delete-conflicting-outputs

CMD ["bash", "-c", "set -euo pipefail && flutter pub get && flutter gen-l10n && dart run build_runner build --delete-conflicting-outputs && flutter build apk --release --obfuscate --split-debug-info=/out/symbols --split-per-abi && flutter build apk --release --obfuscate --split-debug-info=/out/symbols && mkdir -p /dist && cp -f build/app/outputs/flutter-apk/*.apk /dist/"]

# ------------------------------------------------------------------------------
# Stage 5: Web Build
# ------------------------------------------------------------------------------
FROM ci AS web-build

RUN flutter build web --release --pwa-strategy=none

# ------------------------------------------------------------------------------
# Stage 6: Web Nginx Server (Preview) with Healthcheck
# ------------------------------------------------------------------------------
FROM nginx:alpine AS web

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=web-build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=15s --timeout=3s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://127.0.0.1/healthz || exit 1

CMD ["nginx", "-g", "daemon off;"]
