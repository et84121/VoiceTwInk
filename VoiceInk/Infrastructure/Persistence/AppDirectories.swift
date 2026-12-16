import Foundation

enum AppDirectories {
    private static let applicationSupport =
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
        ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(
            "Library/Application Support", isDirectory: true)

    // Model downloads, shared by every build.
    static let downloads = applicationSupport.appendingPathComponent("com.prakashjoshipax.VoiceInk", isDirectory: true)

    // Separate in Debug so dev schema changes never reach release data.
    // VoiceTwInk: `make local` deploys the Debug build as the daily driver, and LOCAL_BUILD
    // has no release counterpart on this machine, so keep it on the shared directory. Without
    // this the LOCAL_BUILD app silently switches to an empty store and the user's history and
    // custom dictionary look lost (upstream introduced the split in 56cb2d38).
    static let data: URL = {
        #if DEBUG && !LOCAL_BUILD
            return applicationSupport.appendingPathComponent("com.prakashjoshipax.VoiceInk.dev", isDirectory: true)
        #else
            return downloads
        #endif
    }()

    static let recordings = data.appendingPathComponent("Recordings", isDirectory: true)
}
