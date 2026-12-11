@testable import AppBundle
import XCTest

@MainActor
final class DefaultMfactTest: XCTestCase {
    func testParseDefaultMfact() {
        let (config, errors) = parseConfig(
            """
            default-mfact = 0.7
            """,
        )
        assertEquals(errors, [])
        assertEquals(config.defaultMfact, 0.7)
    }

    func testParseDefaultMfactDefault() {
        let (config, errors) = parseConfig("")
        assertEquals(errors, [])
        assertEquals(config.defaultMfact, 0.5)
    }

    // Outside the range the mfact command clamps to, master or the stack got a negative size
    func testParseDefaultMfactOutOfRange() {
        let (tooBig, tooBigErrors) = parseConfig(
            """
            default-mfact = 1.5
            """,
        )
        assertEquals(tooBigErrors.descriptions, ["default-mfact: Must be between 0.05 and 0.95, got 1.5"])
        assertEquals(tooBig.defaultMfact, 0.5)

        let (_, negativeErrors) = parseConfig(
            """
            default-mfact = -0.2
            """,
        )
        assertEquals(negativeErrors.descriptions, ["default-mfact: Must be between 0.05 and 0.95, got -0.2"])
    }
}
