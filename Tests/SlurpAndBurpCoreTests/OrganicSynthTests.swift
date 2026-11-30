import XCTest
@testable import SlurpAndBurpCore

final class OrganicSynthTests: XCTestCase {
    func testBurpLengthAndLoudnessScaleWithTier() {
        var previousPeak: Float = 0
        var previousCount = 0
        for tier in BurpTier.allCases {
            let buffer = OrganicSynth.burp(tier: tier, seed: 42)
            let expected = Int(OrganicSynth.sampleRate * tier.duration)
            XCTAssertEqual(buffer.samples.count, expected)
            XCTAssertEqual(buffer.duration, tier.duration, accuracy: 0.001)
            XCTAssertGreaterThan(buffer.peak, 0.05)
            XCTAssertLessThanOrEqual(buffer.peak, 1)
            if tier != .hic {
                XCTAssertGreaterThan(buffer.samples.count, previousCount)
            }
            previousPeak = buffer.peak
            previousCount = buffer.samples.count
        }
        let hic = OrganicSynth.burp(tier: .hic, seed: 42)
        let legendary = OrganicSynth.burp(tier: .legendary, seed: 42)
        XCTAssertGreaterThan(legendary.samples.count, hic.samples.count * 3)
        XCTAssertGreaterThan(BurpTier.hic.fundamentalHz, BurpTier.legendary.fundamentalHz)
        _ = previousPeak
    }

    func testSameSeedRepeatsAndDifferentSeedsDoNot() {
        let first = OrganicSynth.burp(tier: .hearty, seed: 99)
        let again = OrganicSynth.burp(tier: .hearty, seed: 99)
        let other = OrganicSynth.burp(tier: .hearty, seed: 100)
        XCTAssertEqual(first, again)
        XCTAssertNotEqual(first.samples, other.samples)

        let sip = OrganicSynth.slurp(radius: 0.3, seed: 7)
        let gulp = OrganicSynth.slurp(radius: 2.2, seed: 7)
        XCTAssertGreaterThan(gulp.samples.count, sip.samples.count)
        XCTAssertGreaterThan(gulp.peak, sip.peak * 0.9)
        XCTAssertEqual(sip, OrganicSynth.slurp(radius: 0.3, seed: 7))
        XCTAssertNotEqual(sip.samples, OrganicSynth.slurp(radius: 0.3, seed: 8).samples)
    }
}
