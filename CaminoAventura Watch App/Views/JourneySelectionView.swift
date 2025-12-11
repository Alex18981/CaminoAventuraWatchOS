import SwiftUI

struct JourneySelectionView: View {
    // Datos de ejemplo (luego cargarás del JSON)
    let sampleJourneys = [
        Journey(
            name: "Comarca → Mordor",
            theme: "lotr",
            totalDistance: 1779,
            checkpoints: [],
            description: "El épico viaje de Frodo",
            imageAsset: "mordor"
        ),
        Journey(
            name: "Orgrimmar → Stormwind",
            theme: "wow",
            totalDistance: 2400,
            checkpoints: [],
            description: "Atraviesa Azeroth",
            imageAsset: "wow"
        ),
        Journey(
            name: "Hogwarts → Ministerio",
            theme: "hp",
            totalDistance: 890,
            checkpoints: [],
            description: "Viaje mágico por Londres",
            imageAsset: "hp"
        )
    ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    // Header compacto
                    VStack(spacing: 4) {
                        Text("🗺️")
                            .font(.system(size: 40))
                        
                        Text("Aventuras")
                            .font(.headline)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 4)
                    
                    // Lista de aventuras
                    ForEach(sampleJourneys) { journey in
                        NavigationLink(destination: RunningView(journey: journey)) {
                            JourneyCard(journey: journey)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.bottom, 12)
            }
        }
    }
}

// Card individual de aventura
struct JourneyCard: View {
    let journey: Journey
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(themeEmoji)
                    .font(.title2)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(journey.name)
                        .font(.system(size: 14, weight: .semibold))
                        .lineLimit(2)
                        .minimumScaleFactor(0.8)
                    
                    Text("\(Int(journey.totalDistance)) km")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Text(journey.description)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
                .lineLimit(2)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(themeColor).opacity(0.15))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(themeColor).opacity(0.3), lineWidth: 1)
        )
    }
    
    // Emoji según el tema
    var themeEmoji: String {
        switch journey.theme {
        case "lotr": return "🗡️"
        case "wow": return "⚔️"
        case "hp": return "⚡"
        default: return "🗺️"
            
        }
    }
    
    // Color según el tema
    var themeColor: UIColor {
        switch journey.theme {
        case "lotr": return .green
        case "wow": return .blue
        default: return .gray
        }
    }
}

#Preview {
    JourneySelectionView()
}
