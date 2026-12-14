import CoreGraphics
import Foundation

struct Snowflake {
    var position: CGPoint
    var velocity: CGVector
    var radius: CGFloat
    var opacity: Double
}

final class SnowSystem {
    static let glassRadius: CGFloat = 0.96
    static let groundLevel: CGFloat = 0.6
    static let maxSpeed: CGFloat = 3
    static let idleEnergy: CGFloat = 0.05
    static let idleFlakesPerSecond: CGFloat = 8
    static let idleFall: CGFloat = 0.7
    static let idleSway: CGFloat = 0.15

    private(set) var flakes: [Snowflake]
    private(set) var energy: CGFloat = 0
    private var lastUpdate: Date?
    private var idleSpawnBudget: CGFloat = 0
    var idleSnowfall = true

    private(set) var halfExtent: CGSize?
    private(set) var groundY: CGFloat = SnowSystem.groundLevel

    func fillRectangle(aspect: CGFloat) {
        let extent = CGSize(width: 1, height: aspect)
        guard extent != halfExtent else { return }
        halfExtent = extent
        groundY = aspect * 0.68
        for i in flakes.indices {
            flakes[i].position = CGPoint(x: .random(in: -0.95...0.95),
                                         y: groundY - .random(in: 0...0.05))
            flakes[i].velocity = .zero
        }
    }

    init(count: Int = 250) {
        flakes = (0..<count).map { _ in
            Snowflake(
                position: CGPoint(x: .random(in: -0.75...0.75),
                                  y: Self.groundLevel - .random(in: 0...0.05)),
                velocity: .zero,
                radius: .random(in: 1.2...3.8),
                opacity: .random(in: 0.65...1)
            )
        }
    }

    func shake(strength: CGFloat, direction: CGVector = .zero) {
        energy = min(1, energy + strength * 0.4)
        for i in flakes.indices {
            flakes[i].velocity.dx += (direction.dx + .random(in: -1...1)) * strength
            flakes[i].velocity.dy += (direction.dy + .random(in: -1.5...0.5)) * strength
        }
    }

    private func releaseIdleSnow(dt: CGFloat) {
        idleSpawnBudget += dt * Self.idleFlakesPerSecond
        while idleSpawnBudget >= 1 {
            idleSpawnBudget -= 1
            let i = Int.random(in: flakes.indices)
            guard flakes[i].position.y >= groundY - 0.05 else { continue }

            let x: CGFloat
            let top: CGFloat
            if let extent = halfExtent {
                x = .random(in: -extent.width...extent.width) * Self.glassRadius
                top = -extent.height * Self.glassRadius
            } else {
                x = .random(in: -0.8...0.8)
                top = -sqrt(max(0, Self.glassRadius * Self.glassRadius - x * x))
            }
            flakes[i].position = CGPoint(x: x, y: top)
            flakes[i].velocity = CGVector(dx: .random(in: -0.05...0.05), dy: .random(in: 0...0.2))
        }
    }

    func update(at date: Date, motion: MotionSample) {
        let dt = CGFloat(min(date.timeIntervalSince(lastUpdate ?? date), 1.0 / 30.0))
        lastUpdate = date
        guard dt > 0 else { return }

        if motion.shake > 0.25 {
            shake(strength: motion.shake * dt * 5, direction: motion.push)
        }
        energy = max(0, energy - dt * 0.2)

        let drag = pow(0.2, dt)
        let isIdle = idleSnowfall && energy < Self.idleEnergy
        let swirl = isIdle ? Self.idleSway : energy * 0.8

        if isIdle { releaseIdleSnow(dt: dt) }

        for i in flakes.indices {
            var flake = flakes[i]
            let weight = flake.radius / 3

            flake.velocity.dx += (motion.gravity.dx * 0.35 * weight + .random(in: -1...1) * swirl) * dt
            flake.velocity.dy += (motion.gravity.dy * 0.35 * weight + .random(in: -1...1) * swirl) * dt
            if isIdle { flake.velocity.dy += Self.idleFall * weight * dt }
            flake.velocity.dx *= drag
            flake.velocity.dy *= drag

            let speed = hypot(flake.velocity.dx, flake.velocity.dy)
            if speed > Self.maxSpeed {
                flake.velocity.dx *= Self.maxSpeed / speed
                flake.velocity.dy *= Self.maxSpeed / speed
            }

            flake.position.x += flake.velocity.dx * dt
            flake.position.y += flake.velocity.dy * dt

            if flake.position.y > groundY {
                flake.position.y = groundY
                flake.velocity.dy = min(0, flake.velocity.dy)
                flake.velocity.dx *= 0.5
            }

            if let extent = halfExtent {
                let limitX = extent.width * Self.glassRadius
                let limitY = extent.height * Self.glassRadius
                if abs(flake.position.x) > limitX {
                    flake.position.x = limitX * (flake.position.x < 0 ? -1 : 1)
                    flake.velocity.dx *= -0.5
                }
                if flake.position.y < -limitY {
                    flake.position.y = -limitY
                    flake.velocity.dy *= -0.5
                }
                flakes[i] = flake
                continue
            }
            let distance = hypot(flake.position.x, flake.position.y)
            if distance > Self.glassRadius {
                let normal = CGVector(dx: flake.position.x / distance, dy: flake.position.y / distance)
                flake.position = CGPoint(x: normal.dx * Self.glassRadius, y: normal.dy * Self.glassRadius)
                let outward = flake.velocity.dx * normal.dx + flake.velocity.dy * normal.dy
                if outward > 0 {
                    flake.velocity.dx -= 1.5 * outward * normal.dx
                    flake.velocity.dy -= 1.5 * outward * normal.dy
                }
            }

            flakes[i] = flake
        }
    }
}
