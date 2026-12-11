import AppKit
import Common

/// The master's share of the workspace. The mfact command clamps to it and the default-mfact config option must be in it
let mfactRange: ClosedRange<Double> = 0.05 ... 0.95

struct MfactCommand: Command {
    let args: MfactCmdArgs
    /*conforms*/ var shouldResetClosedWindowsCache = false

    func run(_ env: CmdEnv, _ io: CmdIo) async throws -> Bool {
        guard let window = focus.windowOrNil else { return false }
        guard let workspace = window.nodeWorkspace else { return false }

        if workspace.layout != .masterStack { return false }

        switch args.amount.val {
            case .set(let value): workspace.mfact = CGFloat(value)
            case .add(let value): workspace.mfact += CGFloat(value)
            case .subtract(let value): workspace.mfact -= CGFloat(value)
        }

        if workspace.mfact < mfactRange.lowerBound { workspace.mfact = mfactRange.lowerBound }
        if workspace.mfact > mfactRange.upperBound { workspace.mfact = mfactRange.upperBound }

        return true
    }
}
