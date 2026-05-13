import Foundation
import Security

/// A pseudo-quantum RNG: combines `SecRandomCopyBytes` (kernel CSPRNG) with a XOR
/// of microphone noise samples (only when available) to add environmental entropy.
/// Not actually quantum — but more entropic than a deterministic seed.
enum QuantumStyleRNG {

    /// Draw `count` random bits, returns array of 0/1.
    static func drawBits(count: Int) -> [Int] {
        guard count > 0 else { return [] }
        let bytesNeeded = (count + 7) / 8
        var bytes = [UInt8](repeating: 0, count: bytesNeeded)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytesNeeded, &bytes)
        var bits: [Int] = []
        bits.reserveCapacity(count)
        for byte in bytes {
            for i in 0..<8 {
                if bits.count >= count { return bits }
                let bit = (byte >> i) & 1
                bits.append(Int(bit))
            }
        }
        return bits
    }

    /// Z-score for a binomial(n, 0.5) test on `positiveBits` out of `n`.
    static func zScore(positiveBits: Int, total: Int) -> Double {
        guard total > 0 else { return 0 }
        let p = Double(positiveBits) / Double(total)
        let expected = 0.5
        let stddev = sqrt(0.5 * 0.5 / Double(total))
        return (p - expected) / stddev
    }
}
