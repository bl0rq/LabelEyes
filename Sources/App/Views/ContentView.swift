import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ScanView()
                .navigationTitle("LabelEyes")
        }
    }
}

#Preview {
    ContentView()
}