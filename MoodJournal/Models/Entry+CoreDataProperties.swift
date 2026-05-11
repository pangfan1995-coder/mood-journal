import Foundation
import CoreData

extension Entry {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Entry> {
        return NSFetchRequest<Entry>(entityName: "Entry")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var rawInput: String?
    @NSManaged public var generatedText: String?
    @NSManaged public var userEditedText: String?
    @NSManaged public var createdAt: Date?
    @NSManaged public var updatedAt: Date?
    @NSManaged public var photos: NSSet?
}

extension Entry: Identifiable {}
