import AppKit
import SwiftUI

@main
struct QuietStorageApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        Window("Quiet Storage", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

struct ContentView: View {
    @State private var hidden = ICloudCard.isHidden
    @State private var managed = ICloudCard.isManagedByProfile
    @State private var working = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Label("Hide “Store in iCloud”", systemImage: "icloud.slash")
                    .font(.headline)
                Spacer()
                Toggle("", isOn: Binding(get: { hidden }, set: apply))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(managed || working)
            }

            Text("Removes the “Store in iCloud” recommendation from System Settings → General → Storage.")
                .fixedSize(horizontal: false, vertical: true)

            Text("While this is on, the iCloud Drive “Desktop & Documents Folders” switch and the iCloud Photos switch are greyed out. Don't use it if you rely on either.")
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if managed {
                Text("A configuration profile manages these settings on this Mac, so they can't be changed here.")
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack {
                Button("Open Storage Settings") { ICloudCard.openStoragePane() }
                Spacer()
                if working { ProgressView().controlSize(.small) }
            }
        }
        .padding(20)
        .frame(width: 420)
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            hidden = ICloudCard.isHidden
            managed = ICloudCard.isManagedByProfile
        }
    }

    private func apply(_ newValue: Bool) {
        ICloudCard.setHidden(newValue)
        hidden = ICloudCard.isHidden
        working = true
        Task {
            await ICloudCard.refreshStoragePane()
            working = false
        }
    }
}
