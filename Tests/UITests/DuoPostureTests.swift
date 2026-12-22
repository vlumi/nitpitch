import XCTest

/// Not a test of the app: the one programmatic way to fold, unfold and turn
/// an iPhone Duo simulator. `Scripts/duo-posture.sh` runs it before a
/// capture; `make uitest` skips it wherever no posture is asked for.
final class DuoPostureTests: XCTestCase {
    @MainActor
    func testSetPosture() throws {
        // xcodebuild hands `TEST_RUNNER_DUO_POSTURE` over without its prefix.
        guard let posture = ProcessInfo.processInfo.environment["DUO_POSTURE"] else {
            throw XCTSkip("No DUO_POSTURE given.")
        }
        let device = XCUIDevice.shared
        guard let hinge = device.hinge else {
            throw XCTSkip("This device has no hinge.")
        }
        // Unfolded and upright the inner screen is WIDER than tall; turning
        // the device makes it the tall one.
        switch posture {
        case "folded":
            hinge.angle = 0
            device.orientation = .portrait
        case "folded-wide":
            hinge.angle = 0
            device.orientation = .landscapeLeft
        case "open":
            hinge.angle = .pi
            device.orientation = .portrait
        case "open-tall":
            hinge.angle = .pi
            device.orientation = .landscapeLeft
        default:
            XCTFail("Unknown DUO_POSTURE '\(posture)'.")
        }
    }
}
