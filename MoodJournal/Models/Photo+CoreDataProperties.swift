import Foundation
import CoreData

extension Photo {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Photo> {
        return NSFetchRequest<Photo>(entityName: "Photo")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var localFilePath: String?
    @NSManaged public var takenAt: Date?
    @NSManaged public var entry: Entry?
}

extension Photo: Identifiable {}
