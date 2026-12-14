import CoreGraphics

struct MotionSample {
    var gravity: CGVector
    var shake: CGFloat
    var push: CGVector

    static let resting = MotionSample(gravity: CGVector(dx: 0, dy: 1), shake: 0, push: .zero)
}

final class MotionManager {
    func sample() -> MotionSample { .resting }
}
