#!/bin/bash -eu

cd "$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

KEYSTORE="${HOME}/key.jks"
KS_PASS="<password>"
PLAT_JAR="android.jar"

BUILD_RES="build/resources.zip"
APK_UNSIG="build/app-unsigned.apk"
APK_FINAL="build/app.apk"

# Load config to allow overrides
source .config.sh

mkdir -p build

aapt2 compile --dir res -o "${BUILD_RES}"
aapt2 link -I "${PLAT_JAR}" --manifest "AndroidManifest.xml" -o "${APK_UNSIG}" --java "build/gen" "${BUILD_RES}" \
	--version-code 1 --version-name 1.0 \
	--min-sdk-version 21 --target-sdk-version 35

javac $(find build/gen java -name "*.java") -d build/obj -classpath "${PLAT_JAR}" --release 11

d8 $(find build/obj -name "*.class") --output build --lib "${PLAT_JAR}"

zip -j "${APK_UNSIG}" build/classes.dex
# zip -r "${APK_UNSIG}" assets
# zip -r "${APK_UNSIG}" lib

zipalign -f 4 "${APK_UNSIG}" build/app-aligned.apk
apksigner sign --ks "${KEYSTORE}" --ks-pass "pass:${KS_PASS}" --out "${APK_FINAL}" build/app-aligned.apk
