
import Foundation
import SwiftUI

class ProjectPathStore: ObservableObject {
    @Published var targetProjectPath: URL?

    private let kTargetProjectPathKey = "targetProjectPathBookmark"

    init() {
        loadProjectPath()
    }

    func setTargetURL(_ url: URL) {
        do {
            let bookmarkData = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
            UserDefaults.standard.set(bookmarkData, forKey: kTargetProjectPathKey)
            self.targetProjectPath = url
            startAccessing(url)
        } catch {
            print("Failed to create bookmark: \(error)")
        }
    }

    private func loadProjectPath() {
        guard let bookmarkData = UserDefaults.standard.data(forKey: kTargetProjectPathKey) else { return }
        
        var isStale = false
        do {
            let url = try URL(resolvingBookmarkData: bookmarkData, options: .withSecurityScope, relativeTo: nil, bookmarkDataIsStale: &isStale)
            
            if isStale {
                // If stale, we might need to recreate it, but for now just use it.
                // ideally we would re-save it.
            }
            
            self.targetProjectPath = url
            startAccessing(url)
        } catch {
            print("Failed to resolve bookmark: \(error)")
        }
    }

    private func startAccessing(_ url: URL) {
        if !url.startAccessingSecurityScopedResource() {
            print("Failed to access security scoped resource: \(url)")
        }
    }
    
    deinit {
        targetProjectPath?.stopAccessingSecurityScopedResource()
    }
}
