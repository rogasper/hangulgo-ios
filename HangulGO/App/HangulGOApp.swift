import SwiftData
import SwiftUI

@main
struct HangulGOApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabShellView()
        }
        .modelContainer(for: HangulGOSchema.models)
    }
}
