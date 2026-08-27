import AppKit
import StandUpIslandCore
import SwiftUI

@MainActor
final class IslandPanelController {
    private final class IslandPanel: NSPanel {
        override var canBecomeKey: Bool { true }
        override var canBecomeMain: Bool { false }
    }

    private var panel: NSPanel?
    private var autoDismissWorkItem: DispatchWorkItem?

    func present(
        message: ReminderMessage,
        appearance: AppAppearance,
        isPreview: Bool,
        autoDismissAfter: TimeInterval?,
        onComplete: @escaping () -> Void,
        onSnooze: @escaping () -> Void
    ) {
        autoDismissWorkItem?.cancel()

        let view = IslandReminderView(
            message: message,
            isPreview: isPreview,
            onComplete: { [weak self] in
                self?.dismiss()
                onComplete()
            },
            onSnooze: { [weak self] in
                self?.dismiss()
                onSnooze()
            }
        )
        .preferredColorScheme(appearance.colorScheme)

        let panel = panel ?? makePanel()
        self.panel = panel
        panel.appearance = appearance.nsAppearance
        panel.contentView = NSHostingView(rootView: view)

        let expandedSize = NSSize(width: 488, height: 138)
        let compactSize = NSSize(width: 156, height: 31)
        let expandedFrame = frame(for: expandedSize)
        let compactFrame = NSRect(
            x: expandedFrame.midX - compactSize.width / 2,
            y: expandedFrame.maxY - compactSize.height,
            width: compactSize.width,
            height: compactSize.height
        )

        panel.setFrame(compactFrame, display: false)
        panel.alphaValue = 0
        panel.orderFrontRegardless()

        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.38
            context.timingFunction = CAMediaTimingFunction(controlPoints: 0.18, 0.86, 0.28, 1)
            panel.animator().setFrame(expandedFrame, display: true)
            panel.animator().alphaValue = 1
        }

        if let autoDismissAfter {
            let workItem = DispatchWorkItem { [weak self] in
                Task { @MainActor in self?.dismiss() }
            }
            autoDismissWorkItem = workItem
            DispatchQueue.main.asyncAfter(
                deadline: .now() + autoDismissAfter,
                execute: workItem
            )
        }
    }

    func dismiss() {
        autoDismissWorkItem?.cancel()
        autoDismissWorkItem = nil

        guard let panel else { return }
        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.2
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            panel.animator().alphaValue = 0
            let compactSize = NSSize(width: 156, height: 31)
            panel.animator().setFrame(frame(for: compactSize), display: true)
        }, completionHandler: {
            panel.orderOut(nil)
        })
    }

    private func makePanel() -> NSPanel {
        let panel = IslandPanel(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel, .fullSizeContentView],
            backing: .buffered,
            defer: false
        )
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovable = false
        panel.isReleasedWhenClosed = false
        return panel
    }

    private func frame(for size: NSSize) -> NSRect {
        let screen = NSScreen.main ?? NSScreen.screens.first
        let screenFrame = screen?.frame ?? .zero
        return NSRect(
            x: screenFrame.midX - size.width / 2,
            y: screenFrame.maxY - size.height - 5,
            width: size.width,
            height: size.height
        )
    }
}

private struct IslandReminderView: View {
    let message: ReminderMessage
    let isPreview: Bool
    let onComplete: () -> Void
    let onSnooze: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @State private var mascotOffset: CGFloat = 6
    @State private var glowScale: CGFloat = 0.92

    private var accent: Color {
        switch message.kind {
        case .hydrate: return Color(red: 0.18, green: 0.69, blue: 0.94)
        case .move: return Color(red: 0.26, green: 0.78, blue: 0.58)
        case .relax: return Color(red: 0.57, green: 0.48, blue: 0.94)
        }
    }

    private var category: String {
        switch message.kind {
        case .hydrate: return "补水时刻"
        case .move: return "起身走走"
        case .relax: return "放松一下"
        }
    }

    private var completionTitle: String {
        message.kind == .hydrate ? "喝到水啦" : "我动起来了"
    }

    private var primaryText: Color {
        colorScheme == .dark ? Color.white.opacity(0.96) : Color.primary
    }

    private var secondaryText: Color {
        colorScheme == .dark ? Color.white.opacity(0.64) : Color.secondary
    }

    var body: some View {
        ZStack(alignment: .top) {
            Capsule(style: .continuous)
                .fill(Color.black)
                .frame(width: 156, height: 31)
                .shadow(color: .black.opacity(0.22), radius: 8, y: 3)
                .zIndex(2)

            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(colorScheme == .dark ? Color.white.opacity(0.045) : accent.opacity(0.14))
                        .frame(width: 78, height: 78)
                        .scaleEffect(glowScale)
                        .blur(radius: colorScheme == .dark ? 0 : 1)

                    MascotImage(size: 76)
                        .offset(y: mascotOffset)
                }
                .frame(width: 82, height: 82)

                VStack(alignment: .leading, spacing: 4) {
                    Text(category.uppercased())
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(0.8)
                        .foregroundStyle(accent)

                    Text(message.title)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(primaryText)
                        .lineLimit(1)

                    Text(message.detail)
                        .font(.system(size: 12.5))
                        .foregroundStyle(secondaryText)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                VStack(spacing: 7) {
                    if isPreview {
                        Button(action: onComplete) {
                            Text("关闭预览")
                                .frame(minWidth: 92)
                        }
                            .buttonStyle(.borderedProminent)
                            .tint(accent)
                            .controlSize(.regular)

                        Text("不改变正式排期")
                            .font(.system(size: 9.5, weight: .medium))
                            .foregroundStyle(secondaryText)
                    } else {
                        Button(action: onComplete) {
                            Text(completionTitle)
                                .frame(minWidth: 92)
                        }
                            .buttonStyle(.borderedProminent)
                            .tint(accent)
                            .controlSize(.regular)

                        Button(action: onSnooze) {
                            Label("10 分钟后", systemImage: "clock.arrow.circlepath")
                                .font(.system(size: 12, weight: .medium))
                                .frame(minWidth: 92)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.regular)
                        .tint(secondaryText)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(width: 480, height: 116)
            .background {
                if colorScheme == .dark {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.10, green: 0.11, blue: 0.14),
                                    Color(red: 0.055, green: 0.06, blue: 0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                } else {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(.regularMaterial)
                }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: colorScheme == .dark
                                ? [accent.opacity(0.34), Color.white.opacity(0.09)]
                                : [accent.opacity(0.34), Color.primary.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.8
                    )
            }
            .padding(.top, 14)
        }
        .frame(width: 488, height: 138, alignment: .top)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.58).delay(0.14)) {
                mascotOffset = 0
            }
            withAnimation(.easeInOut(duration: 1.35).repeatForever(autoreverses: true)) {
                glowScale = 1.04
            }
        }
    }
}
