import Foundation

struct RunSession: Identifiable, Codable {
    let id: UUID
    let journeyID: UUID
    let startDate: Date
    var endDate: Date?
    var distanceCovered: Double // en km
    var totalTime: TimeInterval // en segundos
    var isActive: Bool
    
    init(id: UUID = UUID(),
         journeyID: UUID,
         startDate: Date = Date(),
         endDate: Date? = nil,
         distanceCovered: Double = 0,
         totalTime: TimeInterval = 0,
         isActive: Bool = true) {
        self.id = id
        self.journeyID = journeyID
        self.startDate = startDate
        self.endDate = endDate
        self.distanceCovered = distanceCovered
        self.totalTime = totalTime
        self.isActive = isActive
    }
}
