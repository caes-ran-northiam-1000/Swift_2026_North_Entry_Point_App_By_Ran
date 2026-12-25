import XCTest
@testable import North_Entry_Point

final class CalculatorTests: XCTestCase {
    func testOperatorPrecedence() {
        XCTAssertEqual(Calculator.evaluate("2+3*4"), "14")
        XCTAssertEqual(Calculator.evaluate("(2+3)*4"), "20")
    }

    func testPowerIsRightAssociative() {
        XCTAssertEqual(Calculator.evaluate("2^3^2"), "512")
    }

    func testUnaryMinusBindsLooserThanPower() {
        XCTAssertEqual(Calculator.evaluate("-2^2"), "-4")
    }

    func testDivisionProducesDecimals() {
        XCTAssertEqual(Calculator.evaluate("10/4"), "2.5")
    }

    func testDivisionByZeroIsNotAResult() {
        XCTAssertNil(Calculator.evaluate("1/0"))
    }

    func testPlainWordsAndNumbersAreNotCalculations() {
        XCTAssertNil(Calculator.evaluate("2024-report"))
        XCTAssertNil(Calculator.evaluate("42"))
        XCTAssertNil(Calculator.evaluate("Safari"))
    }

    func testLengthConversion() {
        let result = Calculator.evaluate("5 km in mi")
        XCTAssertNotNil(result)
        XCTAssertTrue(result?.hasPrefix("3.10685") ?? false)
        XCTAssertTrue(result?.hasSuffix(" mi") ?? false)
    }

    func testMassConversion() {
        XCTAssertTrue(Calculator.evaluate("10 kg in lb")?.hasPrefix("22.0462") ?? false)
    }

    func testTemperatureConversion() {
        XCTAssertEqual(Calculator.evaluate("100 c to f"), "212 f")
    }

    func testMismatchedUnitsAreRejected() {
        XCTAssertNil(Calculator.evaluate("5 km in kg"))
    }
}
