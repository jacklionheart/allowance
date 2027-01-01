import SwiftUI

@main
struct AllowanceApp: App {
    @State private var store = AllowanceStore()

    var body: some Scene {
        WindowGroup {
            RootSplitView()
                .environment(store)
                .environment(\.palette, store.state.settings.isEveningMode ? .cozyEvening : .sunnyDay)
                .preferredColorScheme(store.state.settings.isEveningMode ? .dark : .light)
        }
    }
}
