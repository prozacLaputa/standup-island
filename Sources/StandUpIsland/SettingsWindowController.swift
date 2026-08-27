import AppKit
import SwiftUI

@MainActor
final class SettingsWindowController: NSObject, NSWindowDelegate {
    private var window: NSWindow?

    func show(manager: ReminderManager) {
        manager.settings.onAppearanceChange = { [weak self] appearance in
            self?.window?.appearance = appearance.nsAppearance
        }
        let window = window ?? makeWindow(manager: manager)
        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func makeWindow(manager: ReminderManager) -> NSWindow {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 600, height: 750),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.title = "起身岛设置"
        window.isReleasedWhenClosed = false
        window.center()
        window.contentView = NSHostingView(rootView: SettingsView(manager: manager))
        window.appearance = manager.settings.appearance.nsAppearance
        window.titlebarAppearsTransparent = true
        window.toolbarStyle = .unified
        window.delegate = self
        return window
    }
}
