import XCTest
@testable import WatchpostCore

final class TokenizerTests: XCTestCase {
    func testLowercasesSplitsOnPunctuationAndDropsStopwords() {
        XCTAssertEqual(
            Tokenizer.tokens(in: "The VPN-tunnel is down!"),
            ["vpn", "tunnel", "down"]
        )
    }

    func testDropsSingleCharacterTokens() {
        XCTAssertEqual(Tokenizer.tokens(in: "a b cd"), ["cd"])
    }

    func testEmptyTextHasNoTokens() {
        XCTAssertTrue(Tokenizer.tokens(in: "").isEmpty)
    }
}

final class TriageScoringEdgeTests: XCTestCase {
    let now = Date(timeIntervalSince1970: 1_800_000_000)

    func incident(_ title: String, severity: Severity = .medium) -> IncidentSnapshot {
        IncidentSnapshot(
            title: title,
            severity: severity,
            createdAt: now.addingTimeInterval(-48 * 3_600)
        )
    }

    func testRecurrenceBonusIsCappedAtTwo() {
        let two = TriageEngine.priority(for: incident("Alert"), recurrences: 2, now: now)
        let ten = TriageEngine.priority(for: incident("Alert"), recurrences: 10, now: now)
        XCTAssertEqual(two, ten)
        XCTAssertEqual(two, 50) // 40 base + 10 recurrence
    }

    func testIndicatorBonusIsCappedAtTwo() {
        let score = TriageEngine.priority(
            for: incident("Ransomware phishing malware"),
            recurrences: 0,
            now: now
        )
        XCTAssertEqual(score, 50) // 40 base + 10 (3 indicators, capped at 2)
    }

    func testIndicatorsFollowRuleOrderNotTextOrder() {
        let found = TriageEngine.matchedIndicators(in: incident("Phishing email led to ransomware"))
        XCTAssertEqual(found, ["ransomware", "phishing"])
    }

    func testSeverityOrdering() {
        XCTAssertTrue(Severity.critical > Severity.high)
        XCTAssertTrue(Severity.low < Severity.medium)
    }
}
