import SwiftData
import SwiftUI

@main
struct HangulGOApp: App {
    var body: some Scene {
        WindowGroup {
            SetupVerificationView()
        }
        .modelContainer(for: HangulGOSchema.models)
    }
}
