import ScreenSaver
import SwiftUI

@objc(SnowScreenSaverView)
final class SnowScreenSaverView: ScreenSaverView {
    private let snow = SnowSystem()
    private let motion = MotionManager()

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        setUp()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUp()
    }

    private func setUp() {
        // let hostingView = NSHostingView(rootView: SnowGlobeView(snow: snow, motion: motion))
        let hostingView = NSHostingView(rootView: ContentView())
        hostingView.frame = bounds
        hostingView.autoresizingMask = [.width, .height]
        addSubview(hostingView)
    }

    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
