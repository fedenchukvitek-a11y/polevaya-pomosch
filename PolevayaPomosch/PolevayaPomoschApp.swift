import SwiftUI

@main
struct PolevayaPomoschApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(store)
                .tint(Theme.accent)
        }
    }
}
