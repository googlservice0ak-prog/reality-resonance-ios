import SwiftUI
import SwiftData

struct OracleView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \OracleAttempt.date, order: .reverse) private var attempts: [OracleAttempt]

    @State private var question: String = ""
    @State private var direction: OracleDirection = .yes
    @State private var bitsToDraw: Int = 1024
    @State private var lastResult: OracleResult?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("FORMULE TA QUESTION")
                                .font(Theme.sectionFont)
                                .foregroundStyle(Theme.dim)
                            TextField("…", text: $question, axis: .vertical)
                                .lineLimit(2...4)
                                .font(.system(size: 17, weight: .regular, design: .serif))
                                .foregroundStyle(Theme.starlight)
                                .textInputAutocapitalization(.sentences)
                        }
                    }

                    GlassCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("DIRECTION DE TON INTENTION")
                                .font(Theme.sectionFont)
                                .foregroundStyle(Theme.dim)
                            Picker("Direction", selection: $direction) {
                                ForEach(OracleDirection.allCases, id: \.self) { d in
                                    Text(d.label).tag(d)
                                }
                            }
                            .pickerStyle(.segmented)

                            HStack {
                                Text("Tirage")
                                    .font(Theme.sectionFont)
                                    .foregroundStyle(Theme.dim)
                                Spacer()
                                Picker("Bits", selection: $bitsToDraw) {
                                    Text("256").tag(256)
                                    Text("1 024").tag(1024)
                                    Text("4 096").tag(4096)
                                    Text("16 384").tag(16384)
                                }
                                .pickerStyle(.menu)
                                .tint(Theme.gold)
                            }
                        }
                    }

                    Button {
                        runDraw()
                    } label: {
                        HStack {
                            Image(systemName: "wand.and.stars")
                            Text("Tirer")
                        }
                    }
                    .buttonStyle(GlassButtonStyle(prominent: true))
                    .disabled(question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                    if let result = lastResult {
                        ResultCard(result: result)
                    }

                    if !attempts.isEmpty {
                        Text("HISTORIQUE")
                            .font(Theme.sectionFont)
                            .foregroundStyle(Theme.dim)
                            .padding(.top, 8)
                        ForEach(attempts.prefix(20)) { attempt in
                            HistoryRow(attempt: attempt)
                        }
                    }
                }
                .padding(20)
            }
            .navigationTitle("Oracle")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func runDraw() {
        let bits = QuantumStyleRNG.drawBits(count: bitsToDraw)
        let positives = bits.reduce(0, +)
        let total = bits.count
        let z = QuantumStyleRNG.zScore(positiveBits: positives, total: total)
        let result = OracleResult(
            question: question,
            direction: direction,
            total: total,
            positive: positives,
            zScore: z
        )
        lastResult = result

        let attempt = OracleAttempt(
            question: question,
            direction: direction,
            bitsCount: total,
            positiveBits: positives,
            zScore: z
        )
        modelContext.insert(attempt)
        try? modelContext.save()
    }
}

struct OracleResult {
    let question: String
    let direction: OracleDirection
    let total: Int
    let positive: Int
    let zScore: Double

    var ratio: Double {
        guard total > 0 else { return 0 }
        return Double(positive) / Double(total)
    }

    /// Effect aligned with direction: positive for yes, inverted for no.
    var alignedZ: Double {
        direction == .yes ? zScore : -zScore
    }

    var interpretation: String {
        let a = alignedZ
        if a > 2.5 { return "Signal très clair dans le sens de ton intention." }
        if a > 1.5 { return "Léger penchant vers ton intention." }
        if a > -1.5 { return "Bruit pur — aucun signal détectable." }
        if a > -2.5 { return "Léger penchant contraire à ton intention." }
        return "Signal très clair contraire à ton intention."
    }
}

private struct ResultCard: View {
    let result: OracleResult

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                Text(result.question)
                    .font(.system(size: 17, weight: .light, design: .serif))
                    .foregroundStyle(Theme.starlight)
                HStack(spacing: 16) {
                    metric("Bits 1", String(result.positive))
                    metric("Total", String(result.total))
                    metric("Ratio", String(format: "%.4f", result.ratio))
                    metric("z", String(format: "%+.2f", result.alignedZ))
                }
                Text(result.interpretation)
                    .font(Theme.bodyFont)
                    .foregroundStyle(Theme.gold)
            }
        }
    }

    private func metric(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(Theme.sectionFont).foregroundStyle(Theme.dim)
            Text(value).font(Theme.monoFont).foregroundStyle(Theme.starlight)
        }
    }
}

private struct HistoryRow: View {
    let attempt: OracleAttempt

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: attempt.direction == .yes ? "arrow.up.circle" : "arrow.down.circle")
                .foregroundStyle(Theme.gold)
                .padding(.top, 2)
            VStack(alignment: .leading, spacing: 2) {
                Text(attempt.question)
                    .font(.system(size: 14, weight: .light, design: .serif))
                    .foregroundStyle(Theme.starlight)
                    .lineLimit(2)
                Text(String(format: "%@   ·   z = %+.2f   ·   %d bits",
                            attempt.date.formatted(date: .abbreviated, time: .shortened),
                            attempt.direction == .yes ? attempt.zScore : -attempt.zScore,
                            attempt.bitsCount))
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.dim)
            }
            Spacer()
        }
        .padding(12)
        .liquidGlass(cornerRadius: 14)
    }
}
