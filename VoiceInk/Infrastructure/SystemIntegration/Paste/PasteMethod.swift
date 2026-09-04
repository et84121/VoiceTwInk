import Foundation

enum PasteMethod: String, CaseIterable, Identifiable {
    case standard = "default"
    case appleScript = "appleScript"
    case simulateTyping = "simulateTyping"

    static let userDefaultsKey = "pasteMethod"
    static let legacyAppleScriptPasteKey = "useAppleScriptPaste"
    static let legacySimulateTypingKey = "simulateTypingInsteadOfPaste"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .standard:
            return String(localized: "Default")
        case .appleScript:
            return String(localized: "AppleScript")
        case .simulateTyping:
            return String(localized: "Simulate Typing")
        }
    }

    static func current(in defaults: UserDefaults = .standard) -> PasteMethod {
        if let rawValue = defaults.string(forKey: userDefaultsKey),
            let method = PasteMethod(rawValue: rawValue)
        {
            return method
        }

        if defaults.bool(forKey: legacySimulateTypingKey) {
            return .simulateTyping
        }

        return defaults.bool(forKey: legacyAppleScriptPasteKey) ? .appleScript : .standard
    }

    static func setCurrent(_ method: PasteMethod, in defaults: UserDefaults = .standard) {
        defaults.set(method.rawValue, forKey: userDefaultsKey)
        defaults.set(method == .appleScript, forKey: legacyAppleScriptPasteKey)
        defaults.set(method == .simulateTyping, forKey: legacySimulateTypingKey)
    }

    static func migrateLegacyUserDefaultIfNeeded(in defaults: UserDefaults = .standard) {
        if let rawValue = defaults.string(forKey: userDefaultsKey),
            PasteMethod(rawValue: rawValue) != nil
        {
            return
        }

        if defaults.bool(forKey: legacySimulateTypingKey) {
            setCurrent(.simulateTyping, in: defaults)
            return
        }

        setCurrent(defaults.bool(forKey: legacyAppleScriptPasteKey) ? .appleScript : .standard, in: defaults)
    }
}
