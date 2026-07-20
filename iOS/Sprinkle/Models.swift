import Foundation
import SwiftData

/// One of the 20 primary ("baby") teeth, named in plain English rather than dental
/// notation. `order` fixes a stable left-to-right, upper-then-lower reading order
/// used by the mouth diagram and by any deterministic tie-break when sorting.
enum ToothSlot: String, CaseIterable, Codable, Identifiable {
    case upperRightSecondMolar, upperRightFirstMolar, upperRightCanine, upperRightLateralIncisor, upperRightCentralIncisor
    case upperLeftCentralIncisor, upperLeftLateralIncisor, upperLeftCanine, upperLeftFirstMolar, upperLeftSecondMolar
    case lowerLeftSecondMolar, lowerLeftFirstMolar, lowerLeftCanine, lowerLeftLateralIncisor, lowerLeftCentralIncisor
    case lowerRightCentralIncisor, lowerRightLateralIncisor, lowerRightCanine, lowerRightFirstMolar, lowerRightSecondMolar

    var id: String { rawValue }

    enum Arch { case upper, lower }
    enum Kind { case incisor, canine, molar }

    var arch: Arch {
        rawValue.hasPrefix("upper") ? .upper : .lower
    }

    var kind: Kind {
        if rawValue.contains("Molar") { return .molar }
        if rawValue.contains("Canine") { return .canine }
        return .incisor
    }

    var label: String {
        switch self {
        case .upperRightSecondMolar: return "Upper Right 2nd Molar"
        case .upperRightFirstMolar: return "Upper Right 1st Molar"
        case .upperRightCanine: return "Upper Right Canine"
        case .upperRightLateralIncisor: return "Upper Right Lateral Incisor"
        case .upperRightCentralIncisor: return "Upper Right Central Incisor"
        case .upperLeftCentralIncisor: return "Upper Left Central Incisor"
        case .upperLeftLateralIncisor: return "Upper Left Lateral Incisor"
        case .upperLeftCanine: return "Upper Left Canine"
        case .upperLeftFirstMolar: return "Upper Left 1st Molar"
        case .upperLeftSecondMolar: return "Upper Left 2nd Molar"
        case .lowerLeftSecondMolar: return "Lower Left 2nd Molar"
        case .lowerLeftFirstMolar: return "Lower Left 1st Molar"
        case .lowerLeftCanine: return "Lower Left Canine"
        case .lowerLeftLateralIncisor: return "Lower Left Lateral Incisor"
        case .lowerLeftCentralIncisor: return "Lower Left Central Incisor"
        case .lowerRightCentralIncisor: return "Lower Right Central Incisor"
        case .lowerRightLateralIncisor: return "Lower Right Lateral Incisor"
        case .lowerRightCanine: return "Lower Right Canine"
        case .lowerRightFirstMolar: return "Lower Right 1st Molar"
        case .lowerRightSecondMolar: return "Lower Right 2nd Molar"
        }
    }

    /// Stable reading order for the mouth diagram: upper arch right-to-left across
    /// the top row, lower arch left-to-right across the bottom row (mirrors how a
    /// dental chart is conventionally drawn as you face the patient).
    var order: Int { Self.allCases.firstIndex(of: self) ?? 0 }
}

/// A child profile. Free tier allows exactly one; Pro unlocks additional kids.
@Model
final class Kid {
    var id: UUID
    var name: String
    var colorIndex: Int
    var createdAt: Date

    init(id: UUID = UUID(), name: String, colorIndex: Int = 0, createdAt: Date = Date()) {
        self.id = id
        self.name = name
        self.colorIndex = colorIndex
        self.createdAt = createdAt
    }
}

/// One logged tooth: which kid, which tooth, when it was lost, what the tooth fairy
/// left, and an optional photo (stored on disk; only the filename is persisted here).
@Model
final class ToothRecord {
    var id: UUID
    var kidID: UUID
    var toothRaw: String
    var dateLost: Date
    var amount: Double
    var note: String
    var photoFileName: String?
    var createdAt: Date

    var tooth: ToothSlot { ToothSlot(rawValue: toothRaw) ?? .upperLeftCentralIncisor }

    init(id: UUID = UUID(), kidID: UUID, tooth: ToothSlot, dateLost: Date, amount: Double,
         note: String = "", photoFileName: String? = nil, createdAt: Date = Date()) {
        self.id = id
        self.kidID = kidID
        self.toothRaw = tooth.rawValue
        self.dateLost = dateLost
        self.amount = amount
        self.note = note
        self.photoFileName = photoFileName
        self.createdAt = createdAt
    }
}
