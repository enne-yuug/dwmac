@testable import AppBundle
import XCTest

@MainActor
final class WorkspaceLayoutTest: XCTestCase {
    override func setUp() async throws {
        setUpWorkspacesForTests()
    }

    func testLayoutMasterStackWithInnerGaps() async throws {
        // Setup config with inner gaps
        config.gaps = Gaps(
            inner: .init(vertical: 10, horizontal: 10),
            outer: .zero,
        )

        let workspace = Workspace.get(byName: "test")
        workspace.layout = .masterStack
        workspace.orientation = .h

        // Add 2 windows with initial rects
        let initialRect = Rect(topLeftX: 0, topLeftY: 0, width: 100, height: 100)
        let w1 = TestWindow.new(id: 1, parent: workspace, rect: initialRect)
        let w2 = TestWindow.new(id: 2, parent: workspace, rect: initialRect)

        // Layout
        try await workspace.layoutWorkspace()

        // Monitor is 1920x1080. Outer gaps 0.
        // Available width = 1920. Available height = 1080 (passed as 1079 in layoutWorkspace)
        // Master width = (1920 - 10) * 0.5 = 955.
        // Master height = 1079.

        // Note: Floating point comparisons might require accuracy, but using Integers here
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.width, 955)
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.height, 1079)
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.topLeftX, 0)
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.topLeftY, 0)

        // Stack X = 955 + 10 = 965.
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.topLeftX, 965)
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.width, 955)
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.height, 1079)
    }

    func testLayoutMasterStackWithInnerGaps_Vertical() async throws {
        config.gaps = Gaps(
            inner: .init(vertical: 10, horizontal: 10),
            outer: .zero,
        )
        let workspace = Workspace.get(byName: "testV")
        workspace.layout = .masterStack
        workspace.orientation = .v

        let initialRect = Rect(topLeftX: 0, topLeftY: 0, width: 100, height: 100)
        let w1 = TestWindow.new(id: 1, parent: workspace, rect: initialRect)
        let w2 = TestWindow.new(id: 2, parent: workspace, rect: initialRect)

        try await workspace.layoutWorkspace()

        // Master Height = (1079 - 10) * 0.5 = 1069 * 0.5 = 534.5
        // Master Width = 1920

        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.width, 1920)
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.height, 534.5)

        // Stack Y = 534.5 + 10 = 544.5
        // Stack Height = 534.5
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.topLeftY, 544.5)
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.height, 534.5)
    }

    func testLayoutMasterStackRightMaster() async throws {
        config.gaps = Gaps(
            inner: .init(vertical: 10, horizontal: 10),
            outer: .zero,
        )
        config.masterPosition = .right
        defer { config.masterPosition = .left } // Reset after test

        let workspace = Workspace.get(byName: "testRightMaster")
        workspace.layout = .masterStack
        workspace.orientation = .h

        let initialRect = Rect(topLeftX: 0, topLeftY: 0, width: 100, height: 100)
        let w1 = TestWindow.new(id: 1, parent: workspace, rect: initialRect)
        let w2 = TestWindow.new(id: 2, parent: workspace, rect: initialRect)

        try await workspace.layoutWorkspace()

        // Available width = 1920. Gaps = 10.
        // Master Width = 955. Stack Width = 955.

        // Master (w1) should be on the RIGHT.
        // X = 0 + StackWidth (955) + Gap (10) = 965.
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.topLeftX, 965)
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.width, 955)

        // Stack (w2) should be on the LEFT.
        // X = 0.
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.topLeftX, 0)
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.width, 955)
    }

    // https://github.com/hillyu/dwmac/issues/4
    func testStackGapsThatDontFitAreDropped() async throws {
        config.gaps = Gaps(
            inner: .init(vertical: 570, horizontal: 10),
            outer: .zero,
        )
        let workspace = Workspace.get(byName: "testHugeVerticalGap")
        workspace.layout = .masterStack
        workspace.orientation = .h

        let initialRect = Rect(topLeftX: 0, topLeftY: 0, width: 100, height: 100)
        let w1 = TestWindow.new(id: 1, parent: workspace, rect: initialRect)
        let w2 = TestWindow.new(id: 2, parent: workspace, rect: initialRect)
        let w3 = TestWindow.new(id: 3, parent: workspace, rect: initialRect)

        // 2 stack rows, 1 gap: 570 < 1079 fits, so it is kept. Stack height = (1079 - 570) / 2 = 254.5
        try await workspace.layoutWorkspace()
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.height, 254.5)
        XCTAssertEqual(w3.lastAppliedLayoutPhysicalRect?.topLeftY, 254.5 + 570)

        // 3 stack rows, 2 gaps: 1140 > 1079 doesn't fit. Used to give each row (1079 - 1140) / 3 ≈ -20.3. Now the gaps are dropped
        let w4 = TestWindow.new(id: 4, parent: workspace, rect: initialRect)
        try await workspace.layoutWorkspace()
        let rows = [w2, w3, w4].map { $0.lastAppliedLayoutPhysicalRect }
        for (i, row) in rows.enumerated() {
            XCTAssertEqual(row?.height ?? 0, 1079.0 / 3, accuracy: 0.001)
            XCTAssertEqual(row?.topLeftY ?? 0, CGFloat(i) * 1079.0 / 3, accuracy: 0.001)
        }
        // The gap between master and stack still fits, so it is kept
        XCTAssertEqual(w1.lastAppliedLayoutPhysicalRect?.width, 955)
        XCTAssertEqual(w2.lastAppliedLayoutPhysicalRect?.topLeftX, 965)
    }

    // https://github.com/hillyu/dwmac/issues/4, vertical orientation
    func testStackGapsThatDontFitAreDropped_Vertical() async throws {
        config.gaps = Gaps(
            inner: .init(vertical: 10, horizontal: 1000),
            outer: .zero,
        )
        let workspace = Workspace.get(byName: "testHugeHorizontalGapV")
        workspace.layout = .masterStack
        workspace.orientation = .v

        let initialRect = Rect(topLeftX: 0, topLeftY: 0, width: 100, height: 100)
        _ = TestWindow.new(id: 1, parent: workspace, rect: initialRect)
        let stack = (2 ... 4).map { TestWindow.new(id: UInt32($0), parent: workspace, rect: initialRect) }

        // 3 stack columns, 2 gaps: 2000 > 1920 doesn't fit, so the gaps are dropped
        try await workspace.layoutWorkspace()
        for (i, column) in stack.map({ $0.lastAppliedLayoutPhysicalRect }).enumerated() {
            XCTAssertEqual(column?.width, 640)
            XCTAssertEqual(column?.topLeftX, CGFloat(i) * 640)
        }
    }

    func testEffectiveGap() {
        XCTAssertEqual(effectiveGap(10, total: 100, tiles: 1), 10) // no gap between a single tile anyway
        XCTAssertEqual(effectiveGap(10, total: 100, tiles: 2), 10)
        XCTAssertEqual(effectiveGap(50, total: 100, tiles: 3), 0) // the gaps would take everything
        XCTAssertEqual(effectiveGap(60, total: 100, tiles: 3), 0)
        XCTAssertEqual(effectiveGap(49, total: 100, tiles: 3), 49)
    }
}
