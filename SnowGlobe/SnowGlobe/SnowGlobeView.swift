import SwiftUI

struct SnowGlobeView: View {
    let snow: SnowSystem
    let motion: MotionManager

    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                snow.fillRectangle(aspect: size.height / size.width)
                snow.update(at: timeline.date, motion: motion.sample())

                let scale = size.width / 2
                let centre = CGPoint(x: size.width / 2, y: size.height / 2)

                for flake in snow.flakes {
                    let x = centre.x + flake.position.x * scale
                    let y = centre.y + flake.position.y * scale
                    let rect = CGRect(x: x - flake.radius, y: y - flake.radius,
                                      width: flake.radius * 2, height: flake.radius * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(.white.opacity(flake.opacity)))
                }
            }
        }
        .background { GlobeScene() }
        .ignoresSafeArea()
    }
}

struct GlobeScene: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let groundTop = h * 0.84
            let s = min(w, h * 0.6)

            ZStack {
                RadialGradient(colors: [Color(red: 0.28, green: 0.48, blue: 0.9),
                                        Color(red: 0.05, green: 0.1, blue: 0.32)],
                               center: .center, startRadius: 0, endRadius: max(w, h) * 0.7)

                tree(size: s * 0.32).position(x: w * 0.2, y: groundTop - s * 0.16)
                tree(size: s * 0.26).position(x: w * 0.82, y: groundTop - s * 0.13)
                tree(size: s * 0.6, star: true).position(x: w * 0.5, y: groundTop - s * 0.3)

                Rectangle()
                    .fill(.white)
                    .frame(width: w, height: h - groundTop)
                    .position(x: w / 2, y: groundTop + (h - groundTop) / 2)
            }
        }
        .ignoresSafeArea()
    }

    private func tree(size: CGFloat, star: Bool = false) -> some View {
        Image(systemName: "tree.fill")
            .resizable()
            .scaledToFit()
            .foregroundStyle(Color(red: 0.1, green: 0.55, blue: 0.3))
            .frame(width: size, height: size)
            .overlay(alignment: .top) {
                if star {
                    Image(systemName: "star.fill")
                        .font(.system(size: size * 0.25))
                        .foregroundStyle(.yellow)
                        .offset(y: -size * 0.15)
                }
            }
    }
}

#Preview {
    SnowGlobeView(snow: SnowSystem(), motion: MotionManager())
}
