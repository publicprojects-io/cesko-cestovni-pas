import Foundation
import XCTest
import PublicProjectsCeskoCestovniPas

final class CeskoCestovniPasTests: XCTestCase {
    /// Every worked example in spec/index.md, with its documented result (nil when valid).
    let worked: [(String, ErrorKind?)] = [
        ("12345678", nil),
        ("1234567", .length),
        ("§2345678", .characters),
    ]

    /// Asserts the result of `validate` for one value; nil means valid.
    func expect(_ value: String, _ want: ErrorKind?, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(CeskoCestovniPas.validate(value), want, "validate(\(value.debugDescription))", file: file, line: line)
    }

    /// Asserts that two strings have the same UTF-8 bytes (String == would allow canonical
    /// equivalents).
    func sameBytes(_ a: String, _ b: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(Array(a.utf8), Array(b.utf8), "\(a.debugDescription) != \(b.debugDescription)", file: file, line: line)
    }

    func testExampleIsValidAndEveryConstructorAgrees() throws {
        expect("12345678", nil)
        XCTAssertTrue(CeskoCestovniPas.isValid("12345678"))
        let id = try CeskoCestovniPas.parse("12345678")
        sameBytes(id.value, CeskoCestovniPas.compact("12345678"))
        sameBytes(id.value, "12345678")
        sameBytes(id.description, id.value)
        XCTAssertEqual(CeskoCestovniPas("12345678"), id)
        XCTAssertEqual(CeskoCestovniPas(id.description), id)
        XCTAssertEqual(try CeskoCestovniPas.parse(CeskoCestovniPas.compact("12345678")), id, "two spellings of one identifier differ")
        XCTAssertEqual(Set([id, try CeskoCestovniPas.parse(CeskoCestovniPas.compact("12345678"))]).count, 1)
        XCTAssertFalse(id < id)
        let data = try JSONEncoder().encode([id])
        let encoder = JSONEncoder()
        encoder.outputFormatting = .withoutEscapingSlashes
        XCTAssertEqual(String(decoding: try encoder.encode([id]), as: UTF8.self), "[\"12345678\"]")
        XCTAssertEqual(try JSONDecoder().decode([CeskoCestovniPas].self, from: data), [id])
        XCTAssertThrowsError(try JSONDecoder().decode([CeskoCestovniPas].self, from: Data("[\"§2345678\"]".utf8)))
    }

    func testWorkedExamples() {
        for (value, want) in worked {
            expect(value, want)
            XCTAssertEqual(CeskoCestovniPas.isValid(value), want == nil, "isValid(\(value.debugDescription)) disagrees with validate")
            XCTAssertEqual(CeskoCestovniPas(value) == nil, want != nil)
            do {
                let id = try CeskoCestovniPas.parse(value)
                XCTAssertNil(want, "parse(\(value.debugDescription)) accepted")
                sameBytes(id.value, CeskoCestovniPas.compact(value))
            } catch {
                XCTAssertEqual(error as? ErrorKind, want, "parse(\(value.debugDescription)) threw \(error)")
            }
        }
    }

    func testCompactIsIdempotent() {
        for (value, want) in worked {
            let once = CeskoCestovniPas.compact(value)
            sameBytes(CeskoCestovniPas.compact(once), once)
            expect(once, want)
        }
    }

    func testValidationIsTotal() {
        let scalars = Array("12345678".unicodeScalars)
        let replacements: [Unicode.Scalar] = ["é", "€", "𝟘", "\u{0}", "a", "Z", "-", " ", "\u{301}"]
        for i in scalars.indices {
            for r in replacements {
                var copied = scalars
                copied[i] = r
                let value = String(String.UnicodeScalarView(copied))
                _ = CeskoCestovniPas.validate(value)
                _ = CeskoCestovniPas.compact(value)
                _ = CeskoCestovniPas(value)
            }
        }
        for i in 0..<max(scalars.count - 1, 0) {
            for r in ["é", "ß", "Ñ", "𝟘", "e\u{301}", "🇬🇧"] {
                let value = String(String.UnicodeScalarView(scalars[..<i])) + r + String(String.UnicodeScalarView(scalars[(i + 2)...]))
                _ = CeskoCestovniPas.validate(value)
            }
        }
        for n in 0..<40 {
            for c in ["0", "9", "A", "é", "€", "§"] {
                _ = CeskoCestovniPas.validate(String(repeating: c, count: n))
            }
        }
        // Swift strings are always valid Unicode; decoding invalid UTF-8 gives U+FFFD.
        _ = CeskoCestovniPas.validate(String(decoding: [0xFF, 0xFE], as: UTF8.self))
    }

    func testErrorsNameTheRuleAndNeverEchoTheInput() {
        let error = CeskoCestovniPas.validate("§2345678")
        XCTAssertEqual(error, .characters)
        XCTAssertEqual(error?.description, "characters that cannot appear in this identifier")
        XCTAssertFalse(String(describing: error).contains("§"))
        XCTAssertEqual(ErrorKind.checksum.description, "the check digit or check letter does not match")
        XCTAssertEqual(ErrorKind.allCases.map(\.rawValue), ["Characters", "Length", "Checksum", "Date", "Structure"])
    }

    // Scheme-specific cases, ported from the Rust crate's tests.

    func testCoversWorkedCases() {
        expect("1234567", .length)
    }
}
