# Nitpitch — command-line build/run/test, so you never have to open Xcode.
#
# The shared targets — generate, build, test, lint, the release lane, the App
# Store listing and screenshot sync — come from slipway (Scripts/slipway,
# configured by slipway.yml; see its README.md). This Makefile adds Nitpitch's
# own: running, the demo and the detector diagnostics, the UI tests and
# screenshot capture. Run `make` (or `make help`) to list them all.

include Scripts/slipway/slipway.mk

##@ Run

.PHONY: run-mac
run-mac: $(SLIPWAY_XCODEPROJ)  ## Build + launch the macOS app
	@Scripts/run.sh

.PHONY: run-iphone
run-iphone: $(SLIPWAY_XCODEPROJ)  ## Build + launch on an iPhone simulator (DEVICE="SE" / "17 Pro" to pick)
	@Scripts/run-ios.sh iphone "$(DEVICE)"

.PHONY: run-duo
run-duo: $(SLIPWAY_XCODEPROJ)  ## Build + launch on an iPhone Duo simulator (fold it with Scripts/duo-posture.sh)
	@Scripts/run-ios.sh iphone Duo

.PHONY: run-ipad
run-ipad: $(SLIPWAY_XCODEPROJ)  ## Build + launch on an iPad simulator (DEVICE="Air" / "13-inch" to pick)
	@Scripts/run-ios.sh ipad "$(DEVICE)"

.PHONY: demo-iphone
demo-iphone: $(SLIPWAY_XCODEPROJ)  ## Build + launch on a simulator with a synthetic reading (no mic needed)
	@LAUNCH_ARGS=-demo Scripts/run-ios.sh iphone "$(DEVICE)"

.PHONY: demo-mac
demo-mac: $(SLIPWAY_XCODEPROJ)  ## Build + launch the Mac app with a synthetic reading
	@LAUNCH_ARGS=-demo Scripts/run.sh

# To run on YOUR watch: open the project in Xcode, pick the Nitpitch-watchOS
# scheme, choose your watch as the destination (it appears via the paired
# iPhone; enable Developer Mode on the watch under Settings ▸ Privacy &
# Security), and Run. First install asks to trust the developer profile on
# the watch. There is no make target for this: device installs need Xcode's
# signing + pairing dance.
.PHONY: demo-watch
demo-watch: $(SLIPWAY_XCODEPROJ)  ## Build + launch a watch simulator with the synthesized instrument
	@Scripts/run-watch.sh

.PHONY: debug-iphone
debug-iphone: $(SLIPWAY_XCODEPROJ)  ## Build + launch on a simulator with the detector diagnostics screen
	@LAUNCH_ARGS=-debug Scripts/run-ios.sh iphone "$(DEVICE)"

.PHONY: debug-mac
debug-mac: $(SLIPWAY_XCODEPROJ)  ## Build + launch the Mac app with the detector diagnostics screen
	@LAUNCH_ARGS=-debug Scripts/run.sh

# UI tests are local-only (CI never runs `xcodebuild test`); they drive the
# built iOS app in a simulator.
.PHONY: uitest
uitest: $(SLIPWAY_XCODEPROJ)  ## Run the local-only iOS UI tests (simulator)
	@Scripts/uitest.sh

##@ Screenshot capture
##~ Screenshot refresh: make shots-all → make asc-screenshots → make asc-screenshots-apply

# See Scripts/asc/SCREENSHOTS.md. Captures land in shots/, which slipway's
# asc-screenshots uploads in Scripts/asc/shots.json's store order.
# `filter-out all`: the release lane defaults PLATFORM=all, which is not a
# screenshot platform; stripped here so shoot.sh's own default (iphone) wins.
.PHONY: shots
shots: $(SLIPWAY_XCODEPROJ)  ## Screenshot capture: PLATFORM=iphone|duo|ipad|mac [AUTO=1] [OUT=shots]
	@PLATFORM="$(filter-out all,$(PLATFORM))" OUT="$(OUT)" AUTO="$(AUTO)" Scripts/shoot.sh

.PHONY: shots-all
shots-all: $(SLIPWAY_XCODEPROJ)  ## Every image the project publishes: ASC set + the guide's watch shots
	@for p in iphone duo ipad mac; do \
		echo "── $$p ──"; \
		PLATFORM=$$p OUT="$(OUT)" AUTO=1 Scripts/shoot.sh || exit 1; \
	done
	@echo "── watch ──"
	@SET=asc OUT="$(OUT)" Scripts/watch-shots.sh || exit 1
	@echo ""
	@echo "All five sets captured. Review, then:"
	@echo "  make asc-screenshots        # dry run"
	@echo "  make asc-screenshots-apply  # upload"

.PHONY: guide-shots
guide-shots: $(SLIPWAY_XCODEPROJ)  ## Capture the site guide's shots: PLATFORM=iphone|mac [OUT=guide-shots]
	@PLATFORM="$(filter-out all,$(PLATFORM))" OUT="$(or $(OUT),guide-shots)" SET=guide Scripts/shoot.sh

.PHONY: watch-shots
watch-shots: $(SLIPWAY_XCODEPROJ)  ## The guide's watch shots: SET=asc for the store set instead
	@SET="$(SET)" OUT="$(OUT)" Scripts/watch-shots.sh

.PHONY: shots-organize
shots-organize:  ## Rename freehand captures: PLATFORM=iphone|duo|ipad|mac DIR=<folder>
	@python3 Scripts/asc/organize-shots.py "$(or $(filter-out all,$(PLATFORM)),iphone)" $(if $(DIR),"$(DIR)",--list)
