import Foundation

struct Checkpoint: Identifiable, Codable {
    let id: UUID
    let name: String
    let distanceFromStart: Double // km desde el inicio
    let description: String
    let funFact: String? // Dato curioso del lugar
    
    init(id: UUID = UUID(),
         name: String,
         distanceFromStart: Double,
         description: String,
         funFact: String? = nil) {
        self.id = id
        self.name = name
        self.distanceFromStart = distanceFromStart
        self.description = description
        self.funFact = funFact
    }
}
