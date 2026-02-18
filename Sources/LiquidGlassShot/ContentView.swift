import SwiftUI
import KeyboardShortcuts
#if canImport(AppKit)
import AppKit
#endif

struct ContentView: View {
    @EnvironmentObject var screenshotCoordinator: ScreenshotCoordinator
    @EnvironmentObject var projectPathStore: ProjectPathStore
    @State private var hasScreenRecordingPermission = false

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                Image(systemName: "camera.viewfinder")
                    .imageScale(.large)
                    .foregroundColor(.accentColor)
                    .font(.system(size: 50))

                Text("LiquidGlassShot")
                    .font(.title)
                    .fontWeight(.bold)
            }
            .padding(.top, 30)
            .padding(.bottom, 20)

            Divider()

            // Status Rows
            VStack(spacing: 0) {
                // Row 1: Connection Status
                StatusRow(
                    icon: projectPathStore.targetProjectPath != nil ? "checkmark.circle.fill" : "xmark.circle.fill",
                    iconColor: projectPathStore.targetProjectPath != nil ? .green : .red,
                    title: "Target Folder",
                    subtitle: projectPathStore.targetProjectPath?.path ?? "Not selected",
                    action: {
                        Button(projectPathStore.targetProjectPath != nil ? "Change" : "Select") {
                            selectProjectFolder()
                        }
                        .buttonStyle(.borderless)
                    }
                )

                Divider()
                    .padding(.leading, 60)

                // Row 2: Permission Status
                StatusRow(
                    icon: hasScreenRecordingPermission ? "checkmark.circle.fill" : "xmark.circle.fill",
                    iconColor: hasScreenRecordingPermission ? .green : .orange,
                    title: "Screen Recording Permission",
                    subtitle: hasScreenRecordingPermission ? "Granted" : "Not granted",
                    action: {
                        Group {
                            if !hasScreenRecordingPermission {
                                Button("Open System Settings") {
                                    openSystemSettings()
                                }
                                .buttonStyle(.borderless)
                            } else {
                                EmptyView()
                            }
                        }
                    }
                )

                Divider()
                    .padding(.leading, 60)

                // Row 3: Keyboard Shortcut
                StatusRow(
                    icon: "command.circle.fill",
                    iconColor: .blue,
                    title: "Capture Shortcut",
                    subtitle: shortcutDescription,
                    action: {
                        Group {
                            Button("Change") {
                                // Open settings to change shortcut
                                if let window = NSApp.windows.first(where: { $0.identifier?.rawValue == "settings" }) {
                                    window.makeKeyAndOrderFront(nil)
                                } else {
                                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                                }
                            }
                            .buttonStyle(.borderless)
                        }
                    }
                )
            }
            .padding(.vertical, 20)

            Spacer()
        }
        .frame(minWidth: 500, minHeight: 400)
        .onAppear {
            checkScreenRecordingPermission()
        }
    }

    private var shortcutDescription: String {
        if let shortcut = KeyboardShortcuts.getShortcut(for: .captureScreenshot) {
            return shortcut.description
        }
        return "⌘⇧6 (default)"
    }

    private func checkScreenRecordingPermission() {
        hasScreenRecordingPermission = CGPreflightScreenCaptureAccess()

        // If not granted, request it
        if !hasScreenRecordingPermission {
            CGRequestScreenCaptureAccess()
        }
    }

    private func openSystemSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    private func selectProjectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.message = "Select the project folder where screenshots will be saved"

        panel.begin { response in
            if response == .OK, let url = panel.url {
                projectPathStore.setTargetURL(url)
            }
        }
    }
}

// Reusable row component
struct StatusRow<Action: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let action: () -> Action

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(iconColor)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            action()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
    }
}

