#!/usr/bin/env bash
# Builds the iPhone app: the Rust core as apps/ios/Frameworks/BibleFFI.xcframework (device and
# simulator) with its Swift bindings, the Xcode project from apps/ios/project.yml, then the app.
#
#   scripts/build-ios.sh              # simulator build; needs no signing
#   scripts/build-ios.sh --run        # …then install and launch it in a simulator
#   scripts/build-ios.sh --test       # …then run the UI tests in a simulator
#   scripts/build-ios.sh --device     # device build, signed if Config/Local.xcconfig names a team
#   scripts/build-ios.sh --framework  # only the framework and project; then open apps/ios/Bible.xcodeproj
#   scripts/build-ios.sh --store      # App Store Connect archive and export; store bundle ID; never uploads
#   scripts/build-ios.sh --store --upload   # …and upload it (needs an App Store Connect API key)
#
#   SIMULATOR="iPhone 17 Pro"  the simulator to use (default: one of its own, "Bible iPhone")
#   TESTS="BibleUITests/testSwitchesTranslation Screenshots"  only these tests
#   CONFIGURATION=Debug        Swift build configuration (default Release; the core is always release)
#   STORE_ID / STORE_TEAM      the store bundle ID and signing team (defaults below)
set -euo pipefail

usage() { sed -n '2,17s/^# \{0,1\}//p' "$0" >&2; }

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "build-ios.sh must run on macOS with Xcode" >&2
  exit 1
fi

RUN=0
TEST=0
DEVICE=0
FRAMEWORK_ONLY=0
STORE=0
UPLOAD=0
for arg in "$@"; do
  case "$arg" in
    --run) RUN=1 ;;
    --test) TEST=1 ;;
    --device) DEVICE=1 ;;
    --framework) FRAMEWORK_ONLY=1 ;;
    --store) STORE=1 ;;
    --upload) UPLOAD=1 ;;
    -h | --help) usage; exit 0 ;;
    *) usage; exit 1 ;;
  esac
done
if [[ "$DEVICE" == 1 && ("$RUN" == 1 || "$TEST" == 1) ]]; then
  echo "--run and --test use a simulator; install device builds from Xcode" >&2
  exit 1
fi
if [[ "$STORE" == 1 && ("$RUN" == 1 || "$TEST" == 1 || "$DEVICE" == 1 || "$FRAMEWORK_ONLY" == 1) ]]; then
  echo "--store archives on its own: no --run, --test, --device or --framework with it" >&2
  exit 1
fi
if [[ "$UPLOAD" == 1 && "$STORE" != 1 ]]; then
  echo "--upload uploads what --store built: pass both" >&2
  exit 1
fi

if ! command -v xcodegen >/dev/null; then
  echo "build-ios.sh needs XcodeGen: brew install xcodegen" >&2
  exit 1
fi

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
IOS="apps/ios"
GENERATED="$IOS/Generated"
VERSION="$(sed -n 's/^version = "\(.*\)"/\1/p' Cargo.toml | head -1)"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "workspace version '$VERSION' is not MAJOR.MINOR.PATCH" >&2
  exit 1
fi

# Also reaches the C code cc builds (SQLite, zstd), which would otherwise target the SDK's newest
# iOS.
export IPHONEOS_DEPLOYMENT_TARGET=17.0

# The core as a static library per platform. Apple Silicon simulators only: an Intel Mac would
# need x86_64-apple-ios too, lipo'd into the simulator slice.
TARGETS=(aarch64-apple-ios aarch64-apple-ios-sim)
rustup target add "${TARGETS[@]}" >/dev/null 2>&1 || rustup target add "${TARGETS[@]}"
for target in "${TARGETS[@]}"; do
  cargo rustc --quiet --release -p bible-ffi --lib --target "$target" --crate-type staticlib
done

# The Info.plist tells the App Store the app uses no encryption (ITSAppUsesNonExemptEncryption).
# That holds only while bible-ffi builds bible-core without its "tls" feature.
if cargo tree --quiet -p bible-ffi --target aarch64-apple-ios -e normal --prefix none | grep -q '^rustls '; then
  echo "bible-ffi links rustls now: revisit ITSAppUsesNonExemptEncryption in apps/ios/project.yml" >&2
  exit 1
fi

# Swift bindings, read from the library's own metadata.
mkdir -p "$GENERATED"
BINDINGS="$(mktemp -d)"
trap 'rm -rf "$BINDINGS"' EXIT
cargo run --quiet -p bible-ffi --features bindgen --bin uniffi-bindgen -- \
  generate --library "target/aarch64-apple-ios-sim/release/libbible_ffi.a" \
  --language swift --out-dir "$BINDINGS"
cp "$BINDINGS/bible_ffi.swift" "$GENERATED/BibleFFI.swift"
mkdir -p "$BINDINGS/include"
cp "$BINDINGS/bible_ffiFFI.h" "$BINDINGS/include/"
cp "$BINDINGS/bible_ffiFFI.modulemap" "$BINDINGS/include/module.modulemap"

rm -rf "$IOS/Frameworks/BibleFFI.xcframework"
xcodebuild -quiet -create-xcframework \
  -library target/aarch64-apple-ios/release/libbible_ffi.a -headers "$BINDINGS/include" \
  -library target/aarch64-apple-ios-sim/release/libbible_ffi.a -headers "$BINDINGS/include" \
  -output "$IOS/Frameworks/BibleFFI.xcframework" >/dev/null

BUILD_NUMBER="${BUILD_NUMBER:-$(git rev-list --count HEAD 2>/dev/null || echo 1)}"
cat > "$GENERATED/Version.xcconfig" <<EOF
// Written by scripts/build-ios.sh from Cargo.toml and the commit count.
MARKETING_VERSION = $VERSION
CURRENT_PROJECT_VERSION = $BUILD_NUMBER
EOF

# The voice ships inside the app, and only the pinned files: xtask copies exactly
# bible_core::speak::bundle::FILES, checks each SHA-256 while it copies, drops anything else that is
# sitting in the folder, and fails the build on a mismatch. A stray model can never reach the App
# Store build this way.
cargo run --quiet -p xtask -- stage-speech --dest "$IOS/Voice"

xcodegen generate --quiet --spec "$IOS/project.yml" --project "$IOS"
if [[ "$FRAMEWORK_ONLY" == 1 ]]; then
  echo "$IOS/Bible.xcodeproj"
  exit 0
fi

CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED="target/ios/DerivedData"
XCODEBUILD=(xcodebuild -quiet -project "$IOS/Bible.xcodeproj" -scheme Bible
  -configuration "$CONFIGURATION" -derivedDataPath "$DERIVED")

if [[ "$STORE" == 1 ]]; then
  # The build number is the commit count, so an uncommitted change would ship a number pointing at a
  # commit whose content is not what was built. Untracked files are let through: nothing untracked
  # can enter the app — the voice is staged from a pinned, checksummed list, and the rest of the
  # source is the tree itself.
  if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
    echo "--store needs a clean working tree: commit or stash these first" >&2
    git status --short --untracked-files=no >&2
    exit 1
  fi
  STORE_ID="${STORE_ID:-au.com.onyxit.lamplens}"
  STORE_TEAM="${STORE_TEAM:-455NL7N7V3}"
  ARCHIVE="target/ios/Lamplens.xcarchive"
  EXPORT_DIR="target/ios/store"
  EXPORT_PLIST="target/ios/ExportOptions.plist"
  rm -rf "$ARCHIVE" "$EXPORT_DIR"
  mkdir -p "$EXPORT_DIR"
  cat > "$EXPORT_PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>method</key>
	<string>app-store-connect</string>
	<key>destination</key>
	<string>export</string>
	<key>signingStyle</key>
	<string>automatic</string>
	<key>teamID</key>
	<string>$STORE_TEAM</string>
	<key>uploadSymbols</key>
	<true/>
	<key>manageAppVersionAndBuildNumber</key>
	<false/>
</dict>
</plist>
PLIST
  # Deliberately not -quiet: a signing or export failure has to be readable in the log.
  xcodebuild -project "$IOS/Bible.xcodeproj" -scheme Bible -configuration Release \
    -derivedDataPath "$DERIVED" -destination "generic/platform=iOS" \
    -archivePath "$ARCHIVE" \
    BIBLE_BUNDLE_ID="$STORE_ID" DEVELOPMENT_TEAM="$STORE_TEAM" \
    -allowProvisioningUpdates archive
  xcodebuild -exportArchive -archivePath "$ARCHIVE" -exportOptionsPlist "$EXPORT_PLIST" \
    -exportPath "$EXPORT_DIR" -allowProvisioningUpdates

  IPA="$(find "$EXPORT_DIR" -maxdepth 1 -name '*.ipa' | head -1)"
  if [[ -z "$IPA" ]]; then
    echo "no .ipa came out of the export; see $EXPORT_DIR" >&2
    exit 1
  fi
  # The test bundles belong to the test action; one inside the archive means the shipping build
  # carries code no reader can reach.
  STRAY="$(find "$ARCHIVE" -name '*.xctest' | head -3)"
  if [[ -n "$STRAY" ]]; then
    echo "test bundles inside the archive, refusing to ship it:" >&2
    echo "$STRAY" >&2
    exit 1
  fi

  PLIST="$ARCHIVE/Products/Applications/Bible.app/Info.plist"
  echo
  echo "archive:  $ARCHIVE"
  echo "ipa:      $IPA"
  echo "bundle:   $(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$PLIST")"
  echo "version:  $(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST") ($(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$PLIST"))"
  echo "name:     $(/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' "$PLIST")"
  echo "family:   $(/usr/libexec/PlistBuddy -c 'Print :UIDeviceFamily' "$PLIST" | tr -d ' \n')"
  echo "export:   ITSAppUsesNonExemptEncryption = $(/usr/libexec/PlistBuddy -c 'Print :ITSAppUsesNonExemptEncryption' "$PLIST")"
  echo "signed:   $(codesign -dv --verbose=2 "$ARCHIVE/Products/Applications/Bible.app" 2>&1 | sed -n 's/^Authority=//p' | paste -sd, -)"
  echo "profile:  $(/usr/libexec/PlistBuddy -c 'Print :TeamIdentifier:0' "$ARCHIVE/Products/Applications/Bible.app/embedded.mobileprovision" 2>/dev/null || codesign -d --entitlements - "$ARCHIVE/Products/Applications/Bible.app" 2>/dev/null | sed -n 's/.*<key>com.apple.developer.team-identifier<\/key>.*<string>\([^<]*\)<.*/\1/p')"

  if [[ "$UPLOAD" == 1 ]]; then
    if [[ -z "${ASC_KEY_ID:-}" || -z "${ASC_ISSUER_ID:-}" ]]; then
      echo "--upload needs an App Store Connect API key: set ASC_KEY_ID and ASC_ISSUER_ID," >&2
      echo "with the private key at ~/.appstoreconnect/private_keys/AuthKey_\$ASC_KEY_ID.p8" >&2
      echo "The archive and its .ipa are ready; nothing was uploaded." >&2
      exit 1
    fi
    xcrun altool --upload-app -f "$IPA" -t ios \
      --apiKey "$ASC_KEY_ID" --apiIssuer "$ASC_ISSUER_ID"
  else
    echo
    echo "Nothing uploaded. Upload when Mark says go: scripts/build-ios.sh --store --upload"
  fi
  exit 0
fi
if [[ "$DEVICE" == 1 ]]; then
  if grep -qs '^ *DEVELOPMENT_TEAM *= *[A-Z0-9]' "$IOS/Config/Local.xcconfig"; then
    # -allowProvisioningUpdates lets xcodebuild create the development certificate and profile
    # from the signed-in account, which Xcode's UI does for you but the command line does not.
    "${XCODEBUILD[@]}" -destination "generic/platform=iOS" -allowProvisioningUpdates build
  else
    echo "No DEVELOPMENT_TEAM in $IOS/Config/Local.xcconfig: building unsigned" >&2
    "${XCODEBUILD[@]}" -destination "generic/platform=iOS" CODE_SIGNING_ALLOWED=NO build
  fi
  echo "$DERIVED/Build/Products/$CONFIGURATION-iphoneos/Bible.app"
  exit 0
fi

"${XCODEBUILD[@]}" -destination "generic/platform=iOS Simulator" build
APP="$DERIVED/Build/Products/$CONFIGURATION-iphonesimulator/Bible.app"
echo "$APP"
[[ "$RUN" == 1 || "$TEST" == 1 ]] || exit 0

SIMULATOR="${SIMULATOR:-Bible iPhone}"
udid() {
  xcrun simctl list devices available |
    sed -n "s/^ *$(printf '%s' "$SIMULATOR" | sed 's/[]\/$*.^[]/\\&/g') (\([0-9A-F-]\{36\}\)).*/\1/p" | head -1
}
UDID="$(udid)"
if [[ -z "$UDID" ]]; then
  RUNTIME="$(xcrun simctl list runtimes available | sed -n 's/.*\(com\.apple\.CoreSimulator\.SimRuntime\.iOS-[0-9-]*\).*/\1/p' | tail -1)"
  UDID="$(xcrun simctl create "$SIMULATOR" "${DEVICE_TYPE:-iPhone 17 Pro}" "$RUNTIME")"
fi
xcrun simctl boot "$UDID" 2>/dev/null || true

if [[ "$TEST" == 1 ]]; then
  xcrun simctl bootstatus "$UDID" >/dev/null
  # The same status bar in every run, for the screenshots.
  xcrun simctl status_bar "$UDID" override --time 9:41 --dataNetwork wifi --wifiMode active \
    --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
  # Leave no simulator running: a booted one holds gigabytes for hours after the run has finished,
  # and this machine is shared. Booting again next run costs seconds; that does not.
  trap 'xcrun simctl status_bar "$UDID" clear; xcrun simctl shutdown "$UDID" 2>/dev/null || true' EXIT
  ONLY=()
  for test in ${TESTS:-}; do
    # A unit test names its bundle ("BibleTests/VerseSkipTests"); a bare name means a UI test, which
    # is what every earlier caller meant. Getting this wrong runs zero tests and still exits green.
    case "$test" in
      BibleTests/* | BibleUITests/*) ONLY+=("-only-testing:$test") ;;
      *) ONLY+=("-only-testing:BibleUITests/$test") ;;
    esac
  done
  RESULTS="target/ios/Tests.xcresult"
  rm -rf "$RESULTS"
  "${XCODEBUILD[@]}" -destination "id=$UDID" -resultBundlePath "$RESULTS" ${ONLY[@]+"${ONLY[@]}"} test
  echo "$RESULTS"
  exit 0
fi

open -a Simulator --args -CurrentDeviceUDID "$UDID"
xcrun simctl bootstatus "$UDID" >/dev/null
xcrun simctl install "$UDID" "$APP"
xcrun simctl launch "$UDID" "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$APP/Info.plist")"
