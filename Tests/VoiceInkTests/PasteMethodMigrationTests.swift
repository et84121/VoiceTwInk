import Testing
import Foundation
@testable import VoiceInk

@Suite("PasteMethod fork migration") struct PasteMethodMigrationTests {
    private func makeDefaults() -> UserDefaults {
        let suiteName = "PasteMethodMigrationTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }

    @Test("Legacy Simulate Typing flag wins over a stored default method")
    func legacyFlagMigratesToDirectTyping() {
        let defaults = makeDefaults()
        defaults.set(PasteMethod.standard.rawValue, forKey: PasteMethod.userDefaultsKey)
        defaults.set(true, forKey: PasteMethod.forkLegacySimulateTypingKey)

        PasteMethod.migrateLegacyUserDefaultIfNeeded(in: defaults)

        #expect(PasteMethod.current(in: defaults) == .directTyping)
        #expect(defaults.object(forKey: PasteMethod.forkLegacySimulateTypingKey) == nil)
    }

    @Test("Legacy simulateTyping raw value migrates to Direct Typing")
    func legacyRawValueMigratesToDirectTyping() {
        let defaults = makeDefaults()
        defaults.set("simulateTyping", forKey: PasteMethod.userDefaultsKey)

        PasteMethod.migrateLegacyUserDefaultIfNeeded(in: defaults)

        #expect(PasteMethod.current(in: defaults) == .directTyping)
    }

    @Test("A later Settings choice survives the next launch")
    func laterChoiceIsNotOverridden() {
        let defaults = makeDefaults()
        defaults.set(true, forKey: PasteMethod.forkLegacySimulateTypingKey)
        PasteMethod.migrateLegacyUserDefaultIfNeeded(in: defaults)

        PasteMethod.setCurrent(.standard, in: defaults)
        PasteMethod.migrateLegacyUserDefaultIfNeeded(in: defaults)

        #expect(PasteMethod.current(in: defaults) == .standard)
    }
}
