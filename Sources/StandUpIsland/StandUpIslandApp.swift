import AppKit
import SwiftUI

private final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        NSApp.applicationIconImage = AppAssets.appIcon
    }
}

@main
struct StandUpIslandApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var manager: ReminderManager

    init() {
        let settings = AppSettings()
        let manager = ReminderManager(settings: settings)
        _manager = StateObject(wrappedValue: manager)

        if CommandLine.arguments.contains("--show-test-reminder") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                manager.triggerNow()
            }
        }

        if CommandLine.arguments.contains("--show-catch-up-reminder") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                manager.triggerCatchUpPreview()
            }
        }

        if CommandLine.arguments.contains("--show-settings") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                manager.openSettings()
            }
        }
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(manager: manager)
                .preferredColorScheme(manager.settings.appearance.colorScheme)
        } label: {
            Image(systemName: manager.settings.isEnabled ? "drop.fill" : "drop")
        }
        .menuBarExtraStyle(.window)
    }
}
