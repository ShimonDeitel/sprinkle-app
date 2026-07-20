import Foundation

/// Pure, side-effect-free logic for the going-rate benchmark, payout totals, and
/// timeline ordering. No network, no persistence — every function takes plain
/// values and returns plain values so it can be hand-verified in tests.
enum PayoutCalculator {

    /// Going-rate benchmark, in US dollars, for what the tooth fairy typically
    /// leaves. See SPEC.md for how these figures were reasoned about — this is a
    /// rough, national-average-style estimate baked in at build time, not a live
    /// data feed. A first tooth (a kid's very first logged tooth) traditionally
    /// gets a small bonus; molars are conventionally valued slightly higher than
    /// incisors or canines since losing a molar is a bigger childhood milestone.
    static func benchmarkAmount(isFirstTooth: Bool, kind: ToothSlot.Kind) -> Double {
        if isFirstTooth { return 6.00 }
        switch kind {
        case .molar: return 5.50
        case .canine, .incisor: return 5.00
        }
    }

    /// Sum of every logged amount, rounded to the cent to avoid floating-point
    /// drift when displaying currency.
    static func total(_ records: [ToothRecord]) -> Double {
        (records.reduce(0) { $0 + $1.amount } * 100).rounded() / 100
    }

    /// Records for one kid, oldest lost tooth first — the chronological order the
    /// smile-map timeline is drawn in.
    static func timelineOrdered(_ records: [ToothRecord], for kidID: UUID) -> [ToothRecord] {
        records
            .filter { $0.kidID == kidID }
            .sorted { lhs, rhs in
                if lhs.dateLost != rhs.dateLost { return lhs.dateLost < rhs.dateLost }
                return lhs.tooth.order < rhs.tooth.order
            }
    }

    /// Records for one kid, most recently logged first — the order the payout
    /// history list is shown in.
    static func historyOrdered(_ records: [ToothRecord], for kidID: UUID) -> [ToothRecord] {
        records
            .filter { $0.kidID == kidID }
            .sorted { lhs, rhs in
                if lhs.dateLost != rhs.dateLost { return lhs.dateLost > rhs.dateLost }
                return lhs.createdAt > rhs.createdAt
            }
    }

    /// Whether the next tooth logged for this kid would be their first ever —
    /// used to decide if the first-tooth benchmark bonus applies.
    static func isFirstTooth(existingCount: Int) -> Bool { existingCount == 0 }
}
