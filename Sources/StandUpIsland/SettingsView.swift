import SwiftUI

struct SettingsView: View {
    @ObservedObject var manager: ReminderManager
    @ObservedObject private var settings: AppSettings

    private let weekdays: [(value: Int, title: String)] = [
        (2, "一"), (3, "二"), (4, "三"), (5, "四"),
        (6, "五"), (7, "六"), (1, "日")
    ]

    init(manager: ReminderManager) {
        self.manager = manager
        _settings = ObservedObject(wrappedValue: manager.settings)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                hero

                SettingsCard(
                    title: "外观",
                    subtitle: "灵动岛和设置界面会一起切换"
                ) {
                    Picker("外观", selection: $settings.appearance) {
                        ForEach(AppAppearance.allCases) { appearance in
                            Text(appearance.title).tag(appearance)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                }

                SettingsCard(
                    title: "提醒节奏",
                    subtitle: manager.nextReminderText
                ) {
                    VStack(alignment: .leading, spacing: 14) {
                        Toggle("启用定时提醒", isOn: $settings.isEnabled)

                        Divider()

                        HStack {
                            Label("提醒间隔", systemImage: "timer")
                            Spacer()
                            Stepper(
                                "\(settings.intervalMinutes) 分钟",
                                value: $settings.intervalMinutes,
                                in: 5...240,
                                step: 5
                            )
                            .frame(width: 164)
                        }

                        Divider()

                        Toggle(
                            "保持显示，直到点击按钮",
                            isOn: $settings.staysVisibleUntilAction
                        )

                        if !settings.staysVisibleUntilAction {
                            HStack {
                                Label("停留时间", systemImage: "hourglass")
                                Spacer()
                                Stepper(
                                    "\(settings.reminderDisplaySeconds) 秒",
                                    value: $settings.reminderDisplaySeconds,
                                    in: 15...300,
                                    step: 15
                                )
                                .frame(width: 164)
                            }
                        }

                        Text(settings.staysVisibleUntilAction
                            ? "提醒会一直停留，点击完成或“10 分钟后”才会收起。"
                            : "默认停留 60 秒；可在 15–300 秒之间调整。")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                SettingsCard(
                    title: "生效时间",
                    subtitle: "默认工作日 09:00–21:00"
                ) {
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 8) {
                            ForEach(weekdays, id: \.value) { weekday in
                                weekdayButton(weekday)
                            }
                        }

                        Divider()

                        HStack(spacing: 12) {
                            timePicker(
                                title: "开始",
                                systemImage: "sunrise.fill",
                                keyPath: \AppSettings.startMinuteOfDay
                            )
                            timePicker(
                                title: "结束",
                                systemImage: "moon.stars.fill",
                                keyPath: \AppSettings.endMinuteOfDay
                            )
                        }
                    }
                }

                reminderPreview
            }
            .padding(24)
        }
        .frame(width: 600, height: 720)
        .background(Color(nsColor: .windowBackgroundColor))
        .tint(Color(red: 0.13, green: 0.64, blue: 0.82))
    }

    private var hero: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.86))
                    .frame(width: 88, height: 88)
                    .shadow(color: Color.cyan.opacity(0.18), radius: 14, y: 5)
                MascotImage(size: 82)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text("起身岛")
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                    Text(settings.isEnabled ? "运行中" : "已暂停")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(settings.isEnabled ? Color.teal : .secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            (settings.isEnabled ? Color.teal : Color.secondary)
                                .opacity(0.12),
                            in: Capsule()
                        )
                }

                Text("让小滴住在 Mac 顶部，温柔提醒你喝水、走动和放松。")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.67, green: 0.94, blue: 0.96).opacity(0.34),
                            Color(red: 0.62, green: 0.87, blue: 1).opacity(0.16)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.white.opacity(0.28), lineWidth: 0.8)
        }
    }

    private var reminderPreview: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Color.cyan.opacity(0.12))
                    .frame(width: 48, height: 48)
                MascotImage(size: 45)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 5) {
                    Image(systemName: "heart.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.pink)
                    Text("少坐多动，也别忘了补水")
                        .font(.callout.weight(.semibold))
                }
                Text("用短暂活动替代一部分久坐，喝水帮助身体正常运转")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()

            Button("测试灵动岛") {
                manager.triggerNow()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func weekdayButton(_ weekday: (value: Int, title: String)) -> some View {
        let isSelected = settings.activeWeekdays.contains(weekday.value)
        return Button {
            settings.toggleWeekday(weekday.value)
        } label: {
            Text(weekday.title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .frame(maxWidth: .infinity)
                .frame(height: 32)
                .background(
                    isSelected ? Color.accentColor : Color.secondary.opacity(0.1),
                    in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                )
                .foregroundStyle(isSelected ? Color.white : Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("星期\(weekday.title)")
        .accessibilityValue(isSelected ? "已启用" : "未启用")
    }

    private func timePicker(
        title: String,
        systemImage: String,
        keyPath: ReferenceWritableKeyPath<AppSettings, Int>
    ) -> some View {
        HStack {
            Label(title, systemImage: systemImage)
                .foregroundStyle(.secondary)
            Spacer()
            DatePicker(
                title,
                selection: timeBinding(for: keyPath),
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
        }
        .padding(12)
        .background(Color.secondary.opacity(0.07), in: RoundedRectangle(cornerRadius: 12))
    }

    private func timeBinding(for keyPath: ReferenceWritableKeyPath<AppSettings, Int>) -> Binding<Date> {
        Binding(
            get: {
                let minutes = settings[keyPath: keyPath]
                return Calendar.current.date(
                    from: DateComponents(hour: minutes / 60, minute: minutes % 60)
                ) ?? .now
            },
            set: { date in
                let components = Calendar.current.dateComponents([.hour, .minute], from: date)
                settings[keyPath: keyPath] =
                    (components.hour ?? 0) * 60 + (components.minute ?? 0)
            }
        )
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            content
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06), lineWidth: 0.8)
        }
    }
}
