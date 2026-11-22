import AppKit
import Foundation

/// Hides the "Store in iCloud" recommendation in System Settings → General → Storage.
///
/// macOS skips that recommendation when the iCloud restrictions below are set in the
/// `com.apple.icloud.managed` preferences domain, the same keys MDM profiles use.
/// Writing them at user level is enough for the Storage pane to respect them.
enum ICloudCard {
    static let domain = "com.apple.icloud.managed" as CFString
    static let keys = [
        "DisableDesktopAndDocumentsSetting",
        "DisablePhotosiCloudSetting",
    ]

    static let settingsBundleID = "com.apple.systempreferences"
    static let storagePaneURL = URL(string: "x-apple.systempreferences:com.apple.settings.Storage")!

    /// True when every key is set to true.
    static var isHidden: Bool {
        keys.allSatisfy { key in
            (CFPreferencesCopyAppValue(key as CFString, domain) as? Bool) == true
        }
    }

    /// True when a configuration profile (MDM) controls these keys, so changing them here has no effect.
    static var isManagedByProfile: Bool {
        keys.contains { CFPreferencesAppValueIsForced($0 as CFString, domain) }
    }

    static func setHidden(_ hidden: Bool) {
        for key in keys {
            CFPreferencesSetAppValue(key as CFString, hidden ? kCFBooleanTrue : nil, domain)
        }
        CFPreferencesAppSynchronize(domain)
    }

    /// Quits System Settings and the storage helpers so the Storage pane rebuilds its
    /// recommendations, then reopens Storage if System Settings was open.
    @MainActor
    static func refreshStoragePane() async {
        let running = NSRunningApplication.runningApplications(withBundleIdentifier: settingsBundleID)
        running.forEach { $0.terminate() }

        for name in ["StorageManagementService", "CloudStorageHelper"] {
            let pkill = Process()
            pkill.executableURL = URL(fileURLWithPath: "/usr/bin/pkill")
            pkill.arguments = ["-x", name]
            try? pkill.run()
            pkill.waitUntilExit()
        }

        guard !running.isEmpty else { return }
        // Wait for System Settings to finish quitting, otherwise reopening it fails.
        for _ in 0..<30 where running.contains(where: { !$0.isTerminated }) {
            try? await Task.sleep(nanoseconds: 100_000_000)
        }
        openStoragePane()
    }

    static func openStoragePane() {
        NSWorkspace.shared.open(storagePaneURL)
    }
}
