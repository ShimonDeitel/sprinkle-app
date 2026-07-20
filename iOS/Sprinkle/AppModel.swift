import Foundation
import SwiftData
import SwiftUI

/// App state: owns the SwiftData store (kids + tooth log) and a few small
/// preferences persisted to UserDefaults. Fully offline — no CloudKit, no sync.
@MainActor
final class AppModel: ObservableObject {
    let container: ModelContainer
    weak var store: Store?

    /// Free tier: exactly one kid profile.
    static let freeKidLimit = 1

    @Published var selectedKidID: UUID? {
        didSet {
            if let id = selectedKidID { defaults.set(id.uuidString, forKey: Keys.selectedKid) }
        }
    }
    @Published var remindersEnabled: Bool {
        didSet { defaults.set(remindersEnabled, forKey: Keys.remindersEnabled) }
    }

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let selectedKid = "sprinkle.selectedKid"
        static let remindersEnabled = "sprinkle.remindersEnabled"
    }

    init(container: ModelContainer) {
        self.container = container
        let d = UserDefaults.standard
        if let raw = d.string(forKey: Keys.selectedKid), let uuid = UUID(uuidString: raw) {
            _selectedKidID = Published(initialValue: uuid)
        } else {
            _selectedKidID = Published(initialValue: nil)
        }
        _remindersEnabled = Published(initialValue: d.object(forKey: Keys.remindersEnabled) == nil ? true : d.bool(forKey: Keys.remindersEnabled))
        #if DEBUG
        if ProcessInfo.processInfo.environment["SPRINKLE_SEED_SCREENSHOTS"] == "1" {
            seedScreenshotData()
        }
        #endif
    }

    #if DEBUG
    private func seedScreenshotData() {
        guard kids().isEmpty else { return }
        let kid = addKid(name: "Ellie", colorIndex: 0)
        let now = Date()
        let records = [
            ToothRecord(kidID: kid.id, tooth: .upperLeftCentralIncisor, dateLost: now.addingTimeInterval(-40 * 86400), amount: 5.0),
            ToothRecord(kidID: kid.id, tooth: .upperRightCentralIncisor, dateLost: now.addingTimeInterval(-20 * 86400), amount: 5.0),
            ToothRecord(kidID: kid.id, tooth: .lowerLeftCentralIncisor, dateLost: now.addingTimeInterval(-2 * 86400), amount: 6.0),
        ]
        for r in records { container.mainContext.insert(r) }
        try? container.mainContext.save()
    }
    #endif

    static func makeContainer() -> ModelContainer {
        let schema = Schema([Kid.self, ToothRecord.self])
        let local = ModelConfiguration(schema: schema)
        if let c = try? ModelContainer(for: schema, configurations: local) { return c }
        let mem = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        return try! ModelContainer(for: schema, configurations: mem)
    }

    // MARK: Kids

    func kids() -> [Kid] {
        var descriptor = FetchDescriptor<Kid>()
        descriptor.sortBy = [SortDescriptor(\.createdAt)]
        return (try? container.mainContext.fetch(descriptor)) ?? []
    }

    @discardableResult
    func addKid(name: String, colorIndex: Int) -> Kid {
        let kid = Kid(name: name, colorIndex: colorIndex)
        container.mainContext.insert(kid)
        try? container.mainContext.save()
        if selectedKidID == nil { selectedKidID = kid.id }
        objectWillChange.send()
        return kid
    }

    func deleteKid(_ kid: Kid) {
        for record in records(for: kid.id) {
            if let photo = record.photoFileName { PhotoStore.delete(photo) }
            container.mainContext.delete(record)
        }
        container.mainContext.delete(kid)
        try? container.mainContext.save()
        if selectedKidID == kid.id { selectedKidID = kids().first?.id }
        objectWillChange.send()
    }

    // MARK: Tooth records

    func allRecords() -> [ToothRecord] {
        (try? container.mainContext.fetch(FetchDescriptor<ToothRecord>())) ?? []
    }

    func records(for kidID: UUID) -> [ToothRecord] {
        allRecords().filter { $0.kidID == kidID }
    }

    @discardableResult
    func logTooth(kidID: UUID, tooth: ToothSlot, dateLost: Date, amount: Double,
                   note: String, photoFileName: String?) -> ToothRecord {
        let record = ToothRecord(kidID: kidID, tooth: tooth, dateLost: dateLost, amount: amount,
                                  note: note, photoFileName: photoFileName)
        container.mainContext.insert(record)
        try? container.mainContext.save()
        objectWillChange.send()
        return record
    }

    func deleteRecord(_ record: ToothRecord) {
        if let photo = record.photoFileName { PhotoStore.delete(photo) }
        container.mainContext.delete(record)
        try? container.mainContext.save()
        objectWillChange.send()
    }

    func deleteAllData() {
        try? container.mainContext.delete(model: ToothRecord.self)
        try? container.mainContext.delete(model: Kid.self)
        try? container.mainContext.save()
        selectedKidID = nil
        remindersEnabled = true
    }
}
