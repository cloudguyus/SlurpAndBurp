import AVFoundation
import Foundation
import SlurpAndBurpCore

/// Plays synthesized burps and slurps. Long clips are built off the main actor before they start.
@MainActor
final class SoundSynth {
    private let engine = AVAudioEngine()
    private let sfx = AVAudioPlayerNode()
    private let burpPlayer = AVAudioPlayerNode()
    private let format: AVAudioFormat
    private var started = false
    private let cache = SynthCache()

    init() {
        format = AVAudioFormat(standardFormatWithSampleRate: OrganicSynth.sampleRate, channels: 1)!
        engine.attach(sfx)
        engine.attach(burpPlayer)
        engine.connect(sfx, to: engine.mainMixerNode, format: format)
        engine.connect(burpPlayer, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.9
        let cache = cache
        Task.detached(priority: .utility) {
            await cache.prepare()
        }
    }

    func warmUp() {
        guard !started else { return }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif
        started = (try? engine.start()) != nil
        if started {
            sfx.play()
            burpPlayer.play()
        }
    }

    func playSlurp(radius: Float) {
        warmUp()
        let cache = cache
        let radius = radius
        Task.detached(priority: .userInitiated) { [weak self] in
            let samples = await cache.slurp(radius: radius)
            await MainActor.run {
                guard let self else { return }
                self.schedule(samples, on: self.sfx, interrupt: true)
            }
        }
    }

    func playBurp(_ tier: BurpTier) {
        warmUp()
        let cache = cache
        Task.detached(priority: .userInitiated) { [weak self] in
            let samples = await cache.burp(tier)
            await MainActor.run {
                guard let self else { return }
                self.schedule(samples, on: self.burpPlayer, interrupt: true)
            }
        }
    }

    private func schedule(_ samples: [Float], on player: AVAudioPlayerNode, interrupt: Bool) {
        guard started, !samples.isEmpty,
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(samples.count))
        else { return }
        buffer.frameLength = AVAudioFrameCount(samples.count)
        guard let channel = buffer.floatChannelData?[0] else { return }
        for index in samples.indices {
            channel[index] = samples[index]
        }
        let options: AVAudioPlayerNodeBufferOptions = interrupt ? .interrupts : []
        player.scheduleBuffer(buffer, at: nil, options: options, completionHandler: nil)
        if !player.isPlaying { player.play() }
    }
}

/// Pre-rendered burp variants, plus slurps built off the main actor when something is swallowed.
private actor SynthCache {
    private var burps: [BurpTier: [[Float]]] = [:]
    private var prepared = false
    private var slurpCursor: UInt64 = 1

    func prepare() {
        guard !prepared else { return }
        for tier in BurpTier.allCases {
            var variants: [[Float]] = []
            for index in 0..<4 {
                let seed = 0xB0BA_0000 &+ UInt64(tier.rawValue) &* 97 &+ UInt64(index) &* 13
                variants.append(OrganicSynth.burp(tier: tier, seed: seed).samples)
            }
            burps[tier] = variants
        }
        prepared = true
    }

    func burp(_ tier: BurpTier) -> [Float] {
        if !prepared { prepare() }
        guard let variants = burps[tier], !variants.isEmpty else { return [] }
        slurpCursor &+= 1
        return variants[Int(slurpCursor % UInt64(variants.count))]
    }

    func slurp(radius: Float) -> [Float] {
        slurpCursor &+= 1
        return OrganicSynth.slurp(radius: radius, seed: 0x51C0_0000 &+ slurpCursor &* 17).samples
    }
}
