#!/usr/bin/env bash
# Fold, unfold or turn an iPhone Duo simulator. simctl has no command for the
# hinge, so this runs the one UI test that moves it (DuoPostureTests).
#   Usage: duo-posture.sh <udid> <folded|folded-wide|open|open-tall>
# Upright, the folded screen is tall (1398×2034) and the unfolded one wide
# (2853×2007); folded-wide and open-tall are the same screens with the device
# turned.
# Needs the UI test bundle built once: any `make uitest`, or the first call here.
set -euo pipefail
cd "$(dirname "$0")/.."

udid="${1:?usage: duo-posture.sh <udid> <posture>}"
posture="${2:?usage: duo-posture.sh <udid> <posture>}"

run() {  # $1 = test | test-without-building
    TEST_RUNNER_DUO_POSTURE="$posture" xcodebuild -project Nitpitch.xcodeproj \
        -scheme Nitpitch-iOS -destination "platform=iOS Simulator,id=${udid}" \
        -derivedDataPath .build-xcode \
        -only-testing:Nitpitch-iOSUITests/DuoPostureTests/testSetPosture "$1"
}

log="$(mktemp)"
run test-without-building >"$log" 2>&1 || run test >"$log" 2>&1 || {
    cat "$log" >&2
    rm -f "$log"
    echo "error: couldn't set the Duo to '$posture'." >&2
    exit 1
}
rm -f "$log"
