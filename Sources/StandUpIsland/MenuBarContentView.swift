import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var manager: ReminderManager
    @ObservedObject private var settings: AppSettings

    init(manager: ReminderManager) {
        self.manager = manager
        _settings = ObservedObject(wrappedValue: manager.settings)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.cyan.opacity(0.12))
                        .frame(width: 54, height: 54)
                    MascotImage(size: 52)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("起身岛")
                            .font(.headline)
                        Circle()
                            .fill(settings.isEnabled ? Color.green : Color.secondary)
                            .frame(width: 7, height: 7)
                    }
                    Text(settings.isEnabled ? "小滴正在照看你的久坐时间" : "提醒暂时休息中")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("下一次")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                Text(manager.nextReminderText.replacingOccurrences(of: "下次提醒：", with: ""))
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(Color.cyan.opacity(0.08), in: RoundedRectangle(cornerRadius: 13))

            Toggle("启用定时提醒", isOn: $settings.isEnabled)

            Divider()

            VStack(spacing: 4) {
                MenuActionRow(title: "立即测试灵动岛", systemImage: "sparkles") {
                    manager.triggerNow()
                }

                MenuActionRow(title: "打开设置", systemImage: "gearshape") {
                    manager.openSettings()
                }
                .keyboardShortcut(",")
            }

            Divider()

            Button {
                NSApp.terminate(nil)
            } label: {
                HStack {
                    Text("退出起身岛")
                    Spacer()
                    Text("⌘Q")
                        .foregroundStyle(.tertiary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q")
        }
        .padding(14)
        .frame(width: 300)
        .tint(Color(red: 0.13, green: 0.64, blue: 0.82))
        .preferredColorScheme(settings.appearance.colorScheme)
    }
}

private struct MenuActionRow: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: systemImage)
                    .frame(width: 18)
                    .foregroundStyle(.tint)
                Text(title)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 8)
            .frame(height: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
