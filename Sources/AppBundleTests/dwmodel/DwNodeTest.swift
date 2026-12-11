@testable import AppBundle
import XCTest

@MainActor
final class DwNodeTest: XCTestCase {
    override func setUp() async throws { setUpWorkspacesForTests() }

    func testIsEffectivelyEmpty() {
        let workspace = Workspace.get(byName: name)

        XCTAssertTrue(workspace.isEffectivelyEmpty)
        weak var window: TestWindow? = .new(id: 1, parent: workspace)
        XCTAssertNotEqual(window, nil)
        XCTAssertTrue(!workspace.isEffectivelyEmpty)
        window!.unbindFromParent()
        XCTAssertTrue(workspace.isEffectivelyEmpty)

        window = nil

        // Don't save to local variable
        TestWindow.new(id: 2, parent: workspace)
        XCTAssertTrue(!workspace.isEffectivelyEmpty)
    }

    // https://github.com/nikitabobko/AeroSpace/issues/2444
    func testMostRecentWindowRecursive_skipsEmptyFullscreenContainer() {
        let workspace = Workspace.get(byName: name)
        TestWindow.new(id: 1, parent: workspace)
        let window2 = TestWindow.new(id: 2, parent: workspace)
        TestWindow.new(id: 3, parent: workspace)
        window2.markAsMostRecentChild()
        // A window enters native fullscreen, then closes: its container stays as the most recent child, but empty
        TestWindow.new(id: 4, parent: workspace.macOsNativeFullscreenWindowsContainer).unbindFromParent()

        XCTAssertEqual(workspace.mostRecentWindowRecursive, window2)
        XCTAssertEqual(workspace.toLiveFocus().windowOrNil, window2)
    }
}
