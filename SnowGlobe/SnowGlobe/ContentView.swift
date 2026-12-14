import SwiftUI

// Anchor class used to locate the bundle containing this code
// (the app, or the .saver when running as a screen saver).
private final class BundleToken {}

struct ContentView: View {
    @State private var snow = SnowSystem()
    @State private var motion = MotionManager()

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            SnowGlobeView(snow: snow, motion: motion)
                .onTapGesture { snow.shake(strength: 1.2) }

            HStack {
                VStack(alignment: .trailing) {
                    Text("HAPI Season Greeting")
                        .font(.largeTitle.bold())
                    Text("2026")
                        .font(.headline.bold())
                }
                .foregroundStyle(.red)
                .shadow(radius: 4)
                
                Image("RMIT-logo", bundle: Bundle(for: BundleToken.self))
                    .resizable()
                    .frame(width: 30, height: 30)
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    ContentView()
}
