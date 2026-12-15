#!/usr/bin/env bash
# Builds the Android APK from the web app in the repository root.
# Usage: android-app/build.sh <versionCode> <versionName>
set -euo pipefail
cd "$(dirname "$0")"
VC="${1:-1}"; VN="${2:-1.0.$VC}"
ROOT=..
rm -rf www android
mkdir -p www
cp "$ROOT"/index.html "$ROOT"/manifest.webmanifest "$ROOT"/d3.min.js "$ROOT"/topojson-client.min.js "$ROOT"/world-110m.json "$ROOT"/world.json "$ROOT"/japan-pref.json www/
cp -r "$ROOT"/fonts "$ROOT"/icons www/
npm ci --no-audit --no-fund
npx cap add android
RES=android/app/src/main/res
# app icon and splash
find "$RES" -name 'splash.png' -delete
cp -r res/. "$RES"/
# window colour behind the status bar matches the app's header
sed -i 's#<item name="android:background">@null</item>#<item name="android:background">@null</item>\n        <item name="android:windowBackground">@color/bj_window</item>#' "$RES/values/styles.xml"
# version and signing
G=android/app/build.gradle
sed -i "s/versionCode 1$/versionCode $VC/; s/versionName \"1.0\"/versionName \"$VN\"/" "$G"
cat >> "$G" <<'GRADLE'

android {
    signingConfigs {
        bj {
            storeFile file(System.getenv("BJ_KEYSTORE"))
            storePassword System.getenv("BJ_STORE_PASS")
            keyAlias System.getenv("BJ_KEY_ALIAS")
            keyPassword System.getenv("BJ_KEY_PASS")
        }
    }
    buildTypes { release { signingConfig signingConfigs.bj } }
}
GRADLE
npx cap sync android
(cd android && ./gradlew --no-daemon assembleRelease)
mkdir -p out
cp android/app/build/outputs/apk/release/app-release.apk out/bijutsushi-hakuchizu.apk
echo "APK: $(pwd)/out/bijutsushi-hakuchizu.apk"
