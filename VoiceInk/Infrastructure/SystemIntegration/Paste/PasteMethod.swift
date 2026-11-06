import Foundation

enum PasteMethod: String, CaseIterable, Identifiable {
    case standard = "default"
    case appleScript = "appleScript"
    case directTyping = "directTyping"
    case remoteTyping = "remoteTyping"

    static let userDefaultsKey = "pasteMethod"
    static let legacyAppleScriptPasteKey = "useAppleScriptPaste"

    var id: String { rawValue }

    var usesClipboard: Bool {
        switch self {
        case .standard, .appleScript:
            return true
        case .directTyping, .remoteTyping:
            return false
        }
    }

    var displayName: String {
        switch self {
        case .standard:
            return String(localized: "Default")
        case .appleScript:
            return String(localized: "AppleScript")
        case .directTyping:
            return String(localized: "Direct Typing")
        case .remoteTyping:
            return String(localized: "Remote Desktop Typing")
        }
    }

    static func current(in defaults: UserDefaults = .standard) -> PasteMethod {
        if let rawValue = defaults.string(forKey: userDefaultsKey),
            let method = PasteMethod(rawValue: rawValue)
        {
            return method
        }

        return defaults.bool(forKey: legacyAppleScriptPasteKey) ? .appleScript : .standard
    }

    static func setCurrent(_ method: PasteMethod, in defaults: UserDefaults = .standard) {
        defaults.set(method.rawValue, forKey: userDefaultsKey)
        defaults.set(method == .appleScript, forKey: legacyAppleScriptPasteKey)
    }

    static func migrateLegacyUserDefaultIfNeeded(in defaults: UserDefaults = .standard) {
        migrateForkSimulateTypingIfNeeded(in: defaults)

        if let rawValue = defaults.string(forKey: userDefaultsKey),
            PasteMethod(rawValue: rawValue) != nil
        {
            return
        }

        setCurrent(defaults.bool(forKey: legacyAppleScriptPasteKey) ? .appleScript : .standard, in: defaults)
    }

    // VoiceTwInk: the fork's Simulate Typing (OPA-115) is superseded by upstream's
    // Direct Typing. Carry the old opt-in over once, then drop the fork-only key so
    // later choices in Settings are not overridden.
    static let forkLegacySimulateTypingKey = "simulateTypingInsteadOfPaste"
    private static let forkLegacySimulateTypingRawValue = "simulateTyping"

    private static func migrateForkSimulateTypingIfNeeded(in defaults: UserDefaults) {
        let hasLegacyFlag = defaults.bool(forKey: forkLegacySimulateTypingKey)
        let hasLegacyRawValue = defaults.string(forKey: userDefaultsKey) == forkLegacySimulateTypingRawValue
        defaults.removeObject(forKey: forkLegacySimulateTypingKey)
        guard hasLegacyFlag || hasLegacyRawValue else { return }

        setCurrent(.directTyping, in: defaults)
    }
}
