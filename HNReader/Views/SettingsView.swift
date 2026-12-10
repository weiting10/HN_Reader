import SwiftUI
import UIKit

/// Interstitial view 3: four persisted settings.
/// Appearance and "Show website" have visible effects.
struct SettingsView: View {
    @AppStorage(SettingsKeys.appearance) private var appearanceRaw = AppAppearance.system.rawValue
    @AppStorage(SettingsKeys.storyCount) private var storyCount = 20
    @AppStorage(SettingsKeys.showDomain) private var showDomain = true
    @AppStorage(SettingsKeys.digestReminder) private var reminderOn = false

    @State private var permissionDenied = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        Form {
            Section("Display") {
                Picker("Appearance", selection: $appearanceRaw) {
                    ForEach(AppAppearance.allCases) { option in
                        Text(option.title).tag(option.rawValue)
                    }
                }
                .accessibilityIdentifier("appearancePicker")

                Toggle("Show website under titles", isOn: $showDomain)
            }

            Section {
                Picker("Stories to load", selection: $storyCount) {
                    ForEach(StoryCountOption.all, id: \.self) { count in
                        Text(String(count)).tag(count)
                    }
                }
            } header: {
                Text("Feeds")
            } footer: {
                Text("Fewer stories load faster.")
            }

            Section {
                Toggle("Daily digest reminder", isOn: $reminderOn)
                    .accessibilityIdentifier("reminderToggle")
                Button("Send test notification in 5 seconds") {
                    Task { await NotificationManager.sendTestNotification() }
                }
                .disabled(!reminderOn)
            } header: {
                Text("Notifications")
            } footer: {
                Text("Reminds you every day at 9 AM. You can turn this off any time.")
            }
        }
        .navigationTitle("Settings")
        .onChange(of: reminderOn) { _, isOn in
            Task { await handleReminderChange(isOn) }
        }
        .alert("Notifications Are Off", isPresented: $permissionDenied) {
            Button("Open Settings") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Allow notifications for HN Reader in the Settings app to get reminders.")
        }
    }

    private func handleReminderChange(_ isOn: Bool) async {
        if isOn {
            if await NotificationManager.requestPermission() {
                await NotificationManager.scheduleDailyReminder()
            } else {
                reminderOn = false
                permissionDenied = true
            }
        } else {
            NotificationManager.cancelReminder()
        }
    }
}

#Preview {
    NavigationStack { SettingsView() }
}
