// Ported from upstream AeroSpace (Sources/Common/util/TaskEx.swift).
//
// Swift 6.4 warns (NoUseUnstructuredThrowingTask) when a throwing `Task { }` is created and its value is never used,
// because errors thrown inside it are silently dropped. Fire-and-forget tasks are intentional here: the error they
// drop is almost always the session being cancelled. startUnstructured makes that explicit at the call site.
//
// _inheritActorContext is a private attribute that comes from Task init.
// To find the original, run:
// grep -H 'public init.*operation' "$(find /Applications/Xcode.app -path '*/MacOSX*/_Concurrency.swiftmodule/arm64e-apple-macos.swiftinterface')"
//
// https://github.com/swiftlang/swift/blob/main/docs/ReferenceGuides/UnderscoredAttributes.md
extension Task {
    @discardableResult
    public static func startUnstructured(
        @_inheritActorContext _ operation: sending @escaping @isolated(any) () async -> Success,
    ) -> Task<Success, Failure> where Failure == Never, Success == () {
        .init(operation: operation)
    }

    @discardableResult
    public static func startUnstructured(
        @_inheritActorContext _ operation: sending @escaping @isolated(any) () async throws -> Success,
    ) -> Task<Success, Failure> where Failure == any Error, Success == () {
        .init(operation: operation)
    }
}
