import XCTest
import ShotTimecode

final class TimecodeTests: XCTestCase {
    func testMinuteBoundaries() {
        let rate = TimecodeRate.drop2997
        XCTAssertEqual(rate.label(for: 1799), "00:00:59;29")
        XCTAssertEqual(rate.label(for: 1800), "00:01:00;02")
        XCTAssertEqual(rate.label(for: 17982), "00:10:00;00")
        XCTAssertEqual(rate.frame(for: "01:00:00;00"), 107892)
        XCTAssertEqual(TimecodeRate.drop5994.label(for: 3600), "00:01:00;04")
        XCTAssertEqual(TimecodeRate.drop5994.label(for: 35964), "00:10:00;00")
        XCTAssertEqual(TimecodeRate.fps24.label(for: 48), "00:00:02:00")
    }

    func testInvalidInput() {
        for label in ["00:01:00;00", "00:01:00;01", "24:00:00;00", "00:60:00;00",
                      "00:00:60;00", "00:00:00;30", "00:00:00:00", "00:a0:00;00", ""] {
            XCTAssertNil(TimecodeRate.drop2997.frame(for: label))
        }
        XCTAssertNil(TimecodeRate.drop5994.frame(for: "00:59:00;03"))
        XCTAssertNil(TimecodeRate.fps24.frame(for: "00:00:00:24"))
        XCTAssertNil(TimecodeRate.fps25.frame(for: "00:10:00;00"))
    }

    func testRoundTrips() throws {
        for rate in TimecodeRate.allCases {
            XCTAssertNil(rate.label(for: -1))
            XCTAssertNil(rate.label(for: rate.framesPerDay))
            for index in stride(from: 0, to: rate.framesPerDay, by: 137) {
                let label = try XCTUnwrap(rate.label(for: index))
                XCTAssertEqual(rate.frame(for: label), index)
            }
            let last = try XCTUnwrap(rate.label(for: rate.framesPerDay - 1))
            XCTAssertEqual(rate.frame(for: last), rate.framesPerDay - 1)
        }
    }
}
