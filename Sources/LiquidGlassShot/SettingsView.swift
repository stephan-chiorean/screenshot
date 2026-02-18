
import SwiftUI
import KeyboardShortcuts

struct SettingsView: View {
    @EnvironmentObject var projectPathStore: ProjectPathStore
    @State private var showingFolderPicker = false

    var body: some View {
        Form {
            Section("Global Shortcut") {
                KeyboardShortcuts.Recorder("Capture Screen:", name: .captureScreenshot)
            }

            Section("Target Project") {
                HStack {
                    Text("Current Folder:")
                    Spacer()
                    if let path = projectPathStore.targetProjectPath?.path {
                        Text(path)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .foregroundColor(.secondary)
                    } else {
                        Text("Not Set")
                            .foregroundColor(.red)
                    }
                }

                Button("Choose Target Folder...") {
                    selectFolder()
                }
            }
            
            Section("About") {
                Text("LiquidGlassShot v1.0")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(width: 450, height: 250)
    }

    func selectFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "Select Target Project"
        
        if panel.runModal() == .OK {
            if let url = panel.url {
                projectPathStore.setTargetURL(url)
            }
        }
    }
}
