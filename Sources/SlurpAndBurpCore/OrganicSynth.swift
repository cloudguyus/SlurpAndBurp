import Foundation

/// A synthesized clip. Same seed always rebuilds the same samples.
public struct SynthBuffer: Equatable, Sendable {
    public let sampleRate: Double
    public let samples: [Float]

    public var duration: TimeInterval {
        Double(samples.count) / sampleRate
    }

    public var peak: Float {
        samples.reduce(Float(0)) { max($0, abs($1)) }
    }
}

/// Burps and slurps built from glottal pulses and filtered noise. No recorded audio.
public enum OrganicSynth {
    public static let sampleRate: Double = 44_100

    public static func burp(tier: BurpTier, seed: UInt64) -> SynthBuffer {
        var rng = SplitMix(seed: seed == 0 ? 0xA11CE : seed)
        let duration = tier.duration
        let count = max(1, Int(sampleRate * duration))
        let basePitch = tier.fundamentalHz
        let loudness = loudness(tier)
        var formantA = Biquad.bandpass(frequency: 520, q: 7, sampleRate: sampleRate)
        var formantB = Biquad.bandpass(frequency: 1050, q: 8, sampleRate: sampleRate)
        var formantC = Biquad.bandpass(frequency: 2400, q: 9, sampleRate: sampleRate)
        var wet = Biquad.bandpass(frequency: 1400, q: 1.6, sampleRate: sampleRate)
        var flutter = Biquad.bandpass(frequency: 1800, q: 2.2, sampleRate: sampleRate)
        var phase = rng.unit()
        var pulse = 0
        let pulseWidth = 18
        var samples = [Float](repeating: 0, count: count)

        for index in 0..<count {
            let time = Double(index) / sampleRate
            let progress = time / duration
            if index % 48 == 0 {
                let open = sin(.pi * min(1, progress * 1.15))
                let f1 = 420 + open * 180 + rng.bipolar() * 12
                let f2 = 780 + (1 - open) * 420
                let f3 = 2100 + open * 500
                formantA = Biquad.bandpass(frequency: f1, q: 6.5, sampleRate: sampleRate)
                formantB = Biquad.bandpass(frequency: f2, q: 7.5, sampleRate: sampleRate)
                formantC = Biquad.bandpass(frequency: f3, q: 8, sampleRate: sampleRate)
                wet = Biquad.bandpass(frequency: 900 + open * 900, q: 1.4, sampleRate: sampleRate)
            }
            let wobble = sin(2 * .pi * (4.5 + Double(tier.rawValue)) * time)
            let jitter = rng.bipolar() * 0.035
            let pitch = basePitch * (1 + 0.07 * wobble + jitter) * (1 - 0.18 * progress)
            phase += pitch / sampleRate
            if phase >= 1 {
                phase -= 1
                pulse = pulseWidth
            }
            var glottal = 0.0
            if pulse > 0 {
                let u = 1 - Double(pulse) / Double(pulseWidth)
                glottal = exp(-u * 5.5) * (1 - u)
                pulse -= 1
            }
            let voiced = formantA.process(glottal)
                + 0.72 * formantB.process(glottal)
                + 0.28 * formantC.process(glottal)
            let rasp = wet.process(rng.bipolar()) * (0.22 + 0.35 * Double(tier.rawValue) / 4)
            let bubble = flutter.process(rng.bipolar()) * 0.08 * sin(2 * .pi * 23 * time)
            let attack = min(1, time / (tier == .hic ? 0.012 : 0.035))
            let release = min(1, (duration - time) / (duration * (tier == .hic ? 0.45 : 0.28)))
            let flutterAmp = 0.72 + 0.28 * sin(2 * .pi * (7 + Double(tier.rawValue) * 1.4) * time + rng.unit())
            var envelope = attack * release * flutterAmp
            if tier == .hic {
                let first = exp(-pow((time - 0.035) / 0.02, 2))
                let second = 0.55 * exp(-pow((time - 0.11) / 0.018, 2))
                envelope = max(envelope * 0.4, first + second)
            }
            let mixed = (voiced * 1.4 + rasp + bubble) * envelope * loudness
            samples[index] = Float(max(-1, min(1, mixed)))
        }
        return SynthBuffer(sampleRate: sampleRate, samples: samples)
    }

    public static func slurp(radius: Float, seed: UInt64) -> SynthBuffer {
        var rng = SplitMix(seed: seed == 0 ? 0x51C0 : seed)
        let size = Double(min(max(radius, 0.15), 3.2))
        let duration = 0.12 + size * 0.07
        let count = max(1, Int(sampleRate * duration))
        let startHz = 2400 - size * 280 + rng.bipolar() * 80
        let endHz = 260 + rng.bipolar() * 30
        var band = Biquad.bandpass(frequency: startHz, q: 2.4, sampleRate: sampleRate)
        var low = Biquad.bandpass(frequency: 180 + size * 20, q: 1.2, sampleRate: sampleRate)
        var samples = [Float](repeating: 0, count: count)
        let loudness = 0.32 + size * 0.12
        for index in 0..<count {
            let time = Double(index) / sampleRate
            let progress = time / duration
            if index % 32 == 0 {
                let center = startHz + (endHz - startHz) * progress + sin(progress * 18) * 40
                band = Biquad.bandpass(frequency: max(80, center), q: 2.2 + progress, sampleRate: sampleRate)
            }
            let noise = band.process(rng.bipolar())
            let gurgle = low.process(rng.bipolar()) * (0.35 + 0.4 * progress)
            let attack = min(1, time / 0.018)
            let release = min(1, (duration - time) / (duration * 0.3))
            let suck = sin(.pi * progress)
            let mixed = (noise * 0.85 + gurgle) * attack * release * suck * loudness
            samples[index] = Float(max(-1, min(1, mixed)))
        }
        return SynthBuffer(sampleRate: sampleRate, samples: samples)
    }

    private static func loudness(_ tier: BurpTier) -> Double {
        switch tier {
        case .hic: return 0.55
        case .polite: return 0.7
        case .hearty: return 0.85
        case .rumbling: return 1.05
        case .legendary: return 1.25
        }
    }
}

struct Biquad {
    var b0 = 0.0
    var b1 = 0.0
    var b2 = 0.0
    var a1 = 0.0
    var a2 = 0.0
    var x1 = 0.0
    var x2 = 0.0
    var y1 = 0.0
    var y2 = 0.0

    static func bandpass(frequency: Double, q: Double, sampleRate: Double) -> Biquad {
        let freq = min(max(frequency, 40), sampleRate * 0.45)
        let w0 = 2 * Double.pi * freq / sampleRate
        let alpha = sin(w0) / (2 * max(0.2, q))
        let a0 = 1 + alpha
        var filter = Biquad()
        filter.b0 = alpha / a0
        filter.b1 = 0
        filter.b2 = -alpha / a0
        filter.a1 = -2 * cos(w0) / a0
        filter.a2 = (1 - alpha) / a0
        return filter
    }

    mutating func process(_ input: Double) -> Double {
        let output = b0 * input + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        x2 = x1
        x1 = input
        y2 = y1
        y1 = output
        if output.isNaN || abs(output) > 8 {
            x1 = 0
            x2 = 0
            y1 = 0
            y2 = 0
            return 0
        }
        return output
    }
}

struct SplitMix {
    var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 0x9E3779B97F4A7C15 : seed
    }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    mutating func unit() -> Double {
        Double(next() >> 11) / Double(1 << 53)
    }

    mutating func bipolar() -> Double {
        unit() * 2 - 1
    }
}
