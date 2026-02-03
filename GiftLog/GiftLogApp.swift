import SwiftUI

@main
struct GiftLogApp: App {
    @StateObject private var store = GiftStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
