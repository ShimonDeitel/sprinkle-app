import XCTest
@testable import Sprinkle

final class SprinkleLogicTests: XCTestCase {

    // MARK: PayoutCalculator.benchmarkAmount

    func testBenchmarkAmount_FirstToothAlwaysSixDollars() {
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: true, kind: .incisor), 6.00)
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: true, kind: .molar), 6.00)
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: true, kind: .canine), 6.00)
    }

    func testBenchmarkAmount_MolarPaysMoreThanIncisorOrCanine() {
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: false, kind: .molar), 5.50)
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: false, kind: .incisor), 5.00)
        XCTAssertEqual(PayoutCalculator.benchmarkAmount(isFirstTooth: false, kind: .canine), 5.00)
    }

    func testIsFirstTooth_OnlyTrueWhenNoExistingRecords() {
        XCTAssertTrue(PayoutCalculator.isFirstTooth(existingCount: 0))
        XCTAssertFalse(PayoutCalculator.isFirstTooth(existingCount: 1))
        XCTAssertFalse(PayoutCalculator.isFirstTooth(existingCount: 5))
    }

    // MARK: PayoutCalculator.total

    func testTotal_SumsAllAmountsAcrossKids() {
        let kidA = UUID(), kidB = UUID()
        let records = [
            ToothRecord(kidID: kidA, tooth: .upperLeftCentralIncisor, dateLost: Date(), amount: 5.00),
            ToothRecord(kidID: kidA, tooth: .upperRightFirstMolar, dateLost: Date(), amount: 5.50),
            ToothRecord(kidID: kidB, tooth: .lowerLeftCanine, dateLost: Date(), amount: 6.00),
        ]
        XCTAssertEqual(PayoutCalculator.total(records), 16.50, accuracy: 0.001)
    }

    func testTotal_EmptyIsZero() {
        XCTAssertEqual(PayoutCalculator.total([]), 0)
    }

    func testTotal_RoundsToTheCent() {
        let kid = UUID()
        let records = [
            ToothRecord(kidID: kid, tooth: .upperLeftCentralIncisor, dateLost: Date(), amount: 0.1),
            ToothRecord(kidID: kid, tooth: .upperRightFirstMolar, dateLost: Date(), amount: 0.2),
        ]
        // 0.1 + 0.2 is 0.30000000000000004 in raw floating point; the calculator
        // must round this to a clean 0.30 for currency display.
        XCTAssertEqual(PayoutCalculator.total(records), 0.30)
    }

    // MARK: PayoutCalculator.timelineOrdered / historyOrdered

    func testTimelineOrdered_OldestLostToothFirst() throws {
        let kid = UUID()
        let calendar = Calendar(identifier: .gregorian)
        let day1 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2020, month: 1, day: 1)))
        let day2 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2021, month: 6, day: 15)))
        let day3 = try XCTUnwrap(calendar.date(from: DateComponents(year: 2022, month: 3, day: 10)))

        let recent = ToothRecord(kidID: kid, tooth: .upperLeftCentralIncisor, dateLost: day3, amount: 5.50)
        let oldest = ToothRecord(kidID: kid, tooth: .lowerLeftCentralIncisor, dateLost: day1, amount: 6.00)
        let middle = ToothRecord(kidID: kid, tooth: .upperRightCanine, dateLost: day2, amount: 5.00)

        let ordered = PayoutCalculator.timelineOrdered([recent, oldest, middle], for: kid)

        XCTAssertEqual(ordered.map(\.dateLost), [day1, day2, day3])
        XCTAssertEqual(ordered[0].tooth, .lowerLeftCentralIncisor)
        XCTAssertEqual(ordered[2].tooth, .upperLeftCentralIncisor)
    }

    func testTimelineOrdered_FiltersToOnlyTheRequestedKid() {
        let kidA = UUID(), kidB = UUID()
        let a = ToothRecord(kidID: kidA, tooth: .upperLeftCentralIncisor, dateLost: Date(), amount: 5.00)
        let b = ToothRecord(kidID: kidB, tooth: .upperRightCanine, dateLost: Date(), amount: 5.00)

        let ordered = PayoutCalculator.timelineOrdered([a, b], for: kidA)

        XCTAssertEqual(ordered.count, 1)
        XCTAssertEqual(ordered[0].kidID, kidA)
    }

    func testHistoryOrdered_MostRecentlyLoggedFirst() throws {
        let kid = UUID()
        let calendar = Calendar(identifier: .gregorian)
        let older = try XCTUnwrap(calendar.date(from: DateComponents(year: 2023, month: 1, day: 1)))
        let newer = try XCTUnwrap(calendar.date(from: DateComponents(year: 2024, month: 5, day: 5)))

        let a = ToothRecord(kidID: kid, tooth: .upperLeftCentralIncisor, dateLost: older, amount: 5.00)
        let b = ToothRecord(kidID: kid, tooth: .upperRightCanine, dateLost: newer, amount: 5.00)

        let ordered = PayoutCalculator.historyOrdered([a, b], for: kid)

        XCTAssertEqual(ordered[0].tooth, .upperRightCanine)
        XCTAssertEqual(ordered[1].tooth, .upperLeftCentralIncisor)
    }

    // MARK: ToothSlot

    func testToothSlot_ArchAndKindClassification() {
        XCTAssertEqual(ToothSlot.upperLeftCentralIncisor.arch, .upper)
        XCTAssertEqual(ToothSlot.lowerRightSecondMolar.arch, .lower)
        XCTAssertEqual(ToothSlot.upperRightFirstMolar.kind, .molar)
        XCTAssertEqual(ToothSlot.lowerLeftCanine.kind, .canine)
        XCTAssertEqual(ToothSlot.upperLeftLateralIncisor.kind, .incisor)
    }

    func testToothSlot_AllTwentyPrimaryTeethAreUnique() {
        let allRaw = Set(ToothSlot.allCases.map(\.rawValue))
        XCTAssertEqual(allRaw.count, 20)
    }

    // MARK: NotificationService.fireDate (pure date math)

    func testFireDate_UsesReminderHourWhenStillAheadToday() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 7, day: 19, hour: 14, minute: 0)))

        let fireDate = NotificationService.fireDate(now: now, reminderHour: 20)

        let comps = calendar.dateComponents([.year, .month, .day, .hour], from: fireDate)
        XCTAssertEqual(comps.day, 19)
        XCTAssertEqual(comps.hour, 20)
    }

    func testFireDate_FallsBackToOneHourLaterWhenReminderHourAlreadyPassed() throws {
        let calendar = Calendar(identifier: .gregorian)
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 7, day: 19, hour: 21, minute: 30)))

        let fireDate = NotificationService.fireDate(now: now, reminderHour: 20)

        XCTAssertEqual(fireDate.timeIntervalSince(now), 3600, accuracy: 0.001)
    }
}
