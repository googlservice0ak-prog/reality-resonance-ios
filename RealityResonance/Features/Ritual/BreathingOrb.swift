import SwiftUI

struct BreathingOrb: View {
    var breathPeriod: Double = 12 // seconds for full in+out

    @State private var animate = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Theme.aqua.opacity(0.55),
                            Theme.aqua.opacity(0.15),
                            .clear
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 200
                    )
                )
                .blur(radius: 20)
                .scaleEffect(animate ? 1.0 : 0.7)
                .opacity(animate ? 1.0 : 0.6)

            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: [Theme.gold.opacity(0.6), Theme.aqua.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
                .scaleEffect(animate ? 1.0 : 0.7)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: breathPeriod / 2).repeatForever(autoreverses: true)) {
                animate.toggle()
            }
        }
    }
}

struct CymaticView: View {
    let preset: FrequencyPreset

    @State private var phase: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
            Canvas { ctx, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let baseRadius = min(size.width, size.height) / 2 - 8
                let t = context.date.timeIntervalSinceReferenceDate

                // Modes derived from the preset frequency for visual variety
                let modeA = primaryFrequency(of: preset)
                let modeB = secondaryFrequency(of: preset)

                ctx.opacity = 0.85
                for i in 0..<200 {
                    let theta = Double(i) / 200.0 * 2 * .pi
                    let r = baseRadius + cos(theta * modeA + t * 1.6) * 6 + sin(theta * modeB + t * 1.1) * 6
                    let x = center.x + CGFloat(cos(theta) * r)
                    let y = center.y + CGFloat(sin(theta) * r)
                    let rect = CGRect(x: x - 1.2, y: y - 1.2, width: 2.4, height: 2.4)
                    ctx.fill(Path(ellipseIn: rect), with: .color(Theme.gold.opacity(0.6)))
                }

                // Interior rosace
                ctx.opacity = 0.5
                var path = Path()
                let petals = max(3, Int(round(modeA)))
                for i in 0...360 {
                    let theta = Double(i) / 360.0 * 2 * .pi
                    let r = CGFloat(0.55) * baseRadius * CGFloat(sin(Double(petals) * theta + t * 0.7))
                    let x = center.x + r * CGFloat(cos(theta))
                    let y = center.y + r * CGFloat(sin(theta))
                    if i == 0 { path.move(to: CGPoint(x: x, y: y)) }
                    else { path.addLine(to: CGPoint(x: x, y: y)) }
                }
                ctx.stroke(path, with: .color(Theme.aqua.opacity(0.7)), lineWidth: 0.6)
            }
        }
        .background(Color.black.opacity(0.001)) // tap area
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    private func primaryFrequency(of preset: FrequencyPreset) -> Double {
        switch preset.kind {
        case .single(let f): return min(12, max(3, f / 60))
        case .binaural(let l, let r): return min(12, max(3, abs(r - l) + 4))
        case .isochronic(_, let pulse): return min(12, max(3, pulse / 5))
        case .schumann: return 5
        }
    }

    private func secondaryFrequency(of preset: FrequencyPreset) -> Double {
        switch preset.kind {
        case .single(let f): return min(8, max(2, f / 90))
        case .binaural(let l, _): return min(8, max(2, l / 80))
        case .isochronic(let carrier, _): return min(8, max(2, carrier / 60))
        case .schumann: return 3
        }
    }
}
