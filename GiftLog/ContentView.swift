import SwiftUI

struct ContentView: View {
    var body: some View {
        GiftListView()
    }
}

#Preview {
    ContentView()
        .environmentObject(GiftStore())
}
