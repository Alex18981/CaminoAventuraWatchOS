import Foundation

struct Journey: Identifiable, Codable {
    let id: UUID
    let name: String
    let theme: String
    let totalDistance: Double // en km
    let checkpoints: [Checkpoint]
    let musicPlaylistID: String?
    let description: String
    let imageAsset: String
    
    // Inicializador por defecto
    init(id: UUID = UUID(),
         name: String,
         theme: String,
         totalDistance: Double,
         checkpoints: [Checkpoint],
         musicPlaylistID: String? = nil,
         description: String,
         imageAsset: String) {
        self.id = id
        self.name = name
        self.theme = theme
        self.totalDistance = totalDistance
        self.checkpoints = checkpoints
        self.musicPlaylistID = musicPlaylistID
        self.description = description
        self.imageAsset = imageAsset
    }
}
