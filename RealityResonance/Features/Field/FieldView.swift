import SwiftUI

struct FieldView: View {
    @StateObject private var motion = MotionService.shared
    @StateObject private var bluetooth = BluetoothService.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    FieldVisualization()
                        .environmentObject(motion)
                        .frame(height: 260)
                        .liquidGlass(cornerRadius: 24)
                        .padding(.horizontal, 20)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("CHAMP MAGNÉTIQUE")
                                .font(Theme.sectionFont)
                                .foregroundStyle(Theme.dim)
                            metricRow("X", String(format: "%+7.1f µT", motion.magneticField.x))
                            metricRow("Y", String(format: "%+7.1f µT", motion.magneticField.y))
                            metricRow("Z", String(format: "%+7.1f µT", motion.magneticField.z))
                            metricRow("‖B‖", String(format: "%7.1f µT", motion.magneticMagnitude))
                        }
                    }
                    .padding(.horizontal, 20)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("ENVIRONNEMENT")
                                .font(Theme.sectionFont)
                                .foregroundStyle(Theme.dim)
                            metricRow("Pression", String(format: "%.1f hPa", motion.pressure * 10))
                            metricRow("Altitude rel.", String(format: "%+.2f m", motion.relativeAltitude))
                            metricRow("Stabilité", String(format: "%.0f %%", motion.stability * 100))
                        }
                    }
                    .padding(.horizontal, 20)

                    GlassCard {
                        VStack(alignment: .leading, spacing: 14) {
                            HStack {
                                Text("CHAMP BLE")
                                    .font(Theme.sectionFont)
                                    .foregroundStyle(Theme.dim)
                                Spacer()
                                Button(bluetooth.isScanning ? "Stop" : "Scanner") {
                                    if bluetooth.isScanning {
                                        bluetooth.stopScanning()
                                    } else {
                                        bluetooth.startScanning()
                                    }
                                }
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(Theme.gold)
                            }
                            metricRow("Appareils", String(bluetooth.nearbyDeviceCount))
                            metricRow("RSSI moyen", String(format: "%.0f dBm", bluetooth.ambientSignalStrengthDb))
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 16)
            }
            .navigationTitle("Champ")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            motion.start()
        }
    }

    private func metricRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(Theme.sectionFont).foregroundStyle(Theme.dim)
            Spacer()
            Text(value).font(Theme.monoFont).foregroundStyle(Theme.starlight)
        }
    }
}

private struct FieldVisualization: View {
    @EnvironmentObject var motion: MotionService

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { ctx in
            Canvas { gctx, size in
                let t = ctx.date.timeIntervalSinceReferenceDate
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let mag = motion.magneticMagnitude
                let normalized = max(0, min(1, (mag - 25) / 75))
                let baseRadius = min(size.width, size.height) / 2 - 16
                let rings = 8
                for r in 0..<rings {
                    let progress = CGFloat(r) / CGFloat(rings)
                    let radius = baseRadius * progress + CGFloat(sin(t + Double(r))) * 6
                    let hue = 0.55 + normalized * 0.2
                    let color = Color(hue: hue, saturation: 0.6, brightness: 0.95, opacity: 0.10 + Double(progress) * 0.15)
                    let rect = CGRect(
                        x: center.x - radius,
                        y: center.y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )
                    gctx.stroke(Path(ellipseIn: rect), with: .color(color), lineWidth: 1.2)
                }
                // Compass needle from magneticField xy
                let angle = atan2(motion.magneticField.y, motion.magneticField.x)
                let needleEnd = CGPoint(
                    x: center.x + baseRadius * 0.7 * CGFloat(cos(angle)),
                    y: center.y + baseRadius * 0.7 * CGFloat(sin(angle))
                )
                var path = Path()
                path.move(to: center)
                path.addLine(to: needleEnd)
                gctx.stroke(path, with: .color(Theme.gold), lineWidth: 1.5)
                gctx.fill(Path(ellipseIn: CGRect(x: needleEnd.x - 3, y: needleEnd.y - 3, width: 6, height: 6)),
                          with: .color(Theme.gold))
            }
        }
    }
}
