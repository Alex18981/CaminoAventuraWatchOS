import SwiftUI

struct StatsView: View {
    let session: RunSession
    let journey: Journey
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header de éxito
                successHeader
                
                // Estadísticas principales
                mainStats
                
                // Checkpoints alcanzados
                checkpointsSection
                
                // Botón de compartir/cerrar
                actionButtons
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 16)
        }
        .navigationTitle("Resumen")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Secciones
    
    private var successHeader: some View {
        VStack(spacing: 8) {
            Text("🎉")
                .font(.system(size: 50))
            
            Text("¡Carrera completada!")
                .font(.system(size: 18, weight: .bold))
            
            Text(journey.name)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 12)
    }
    
    private var mainStats: some View {
        VStack(spacing: 12) {
            // Distancia
            StatRow(
                icon: "figure.run",
                label: "Distancia",
                value: String(format: "%.2f km", session.distanceCovered),
                color: .green
            )
            
            // Tiempo
            StatRow(
                icon: "timer",
                label: "Tiempo total",
                value: formattedTime,
                color: .blue
            )
            
            // Ritmo promedio
            StatRow(
                icon: "speedometer",
                label: "Ritmo promedio",
                value: averagePace,
                color: .orange
            )
            
            // Progreso en la aventura
            StatRow(
                icon: "map",
                label: "Progreso total",
                value: String(format: "%.1f%%", progressPercentage),
                color: .purple
            )
        }
    }
    
    private var checkpointsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Checkpoints alcanzados")
                .font(.system(size: 14, weight: .semibold))
                .padding(.leading, 4)
            
            if checkpointsReached.isEmpty {
                Text("Aún no has alcanzado checkpoints")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.1))
                    )
            } else {
                ForEach(checkpointsReached) { checkpoint in
                    HStack {
                        Text("✓")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(checkpoint.name)
                                .font(.system(size: 13, weight: .medium))
                            
                            Text("\(Int(checkpoint.distanceFromStart)) km")
                                .font(.system(size: 11))
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Color.green.opacity(0.1))
                    )
                }
            }
        }
    }
    
    private var actionButtons: some View {
        VStack(spacing: 10) {
            Button(action: shareStats) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Compartir")
                }
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(25)
            }
            .buttonStyle(.plain)
            
            Button(action: {}) {
                Text("Cerrar")
                    .font(.system(size: 13))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - Propiedades Computadas
    
    private var formattedTime: String {
        let hours = Int(session.totalTime) / 3600
        let minutes = Int(session.totalTime) / 60 % 60
        let seconds = Int(session.totalTime) % 60
        
        if hours > 0 {
            return String(format: "%dh %dm %ds", hours, minutes, seconds)
        } else {
            return String(format: "%dm %ds", minutes, seconds)
        }
    }
    
    private var averagePace: String {
        guard session.distanceCovered > 0 else { return "--:--" }
        let paceMinutes = (session.totalTime / 60) / session.distanceCovered
        let minutes = Int(paceMinutes)
        let seconds = Int((paceMinutes - Double(minutes)) * 60)
        return String(format: "%d:%02d /km", minutes, seconds)
    }
    
    private var progressPercentage: Double {
        (session.distanceCovered / journey.totalDistance) * 100
    }
    
    private var checkpointsReached: [Checkpoint] {
        journey.checkpoints.filter { $0.distanceFromStart <= session.distanceCovered }
    }
    
    // MARK: - Acciones
    
    private func shareStats() {
        // Aquí implementarías el compartir
        print("Compartiendo estadísticas...")
    }
}

// MARK: - Componente de fila de estadística

struct StatRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundColor(color)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.system(size: 16, weight: .semibold))
            }
            
            Spacer()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.gray.opacity(0.05))
        )
    }
}

#Preview {
    NavigationStack {
        StatsView(
            session: RunSession(
                journeyID: UUID(),
                distanceCovered: 15.5,
                totalTime: 5400, // 1h 30m
                isActive: false
            ),
            journey: Journey(
                name: "Comarca → Mordor",
                theme: "lotr",
                totalDistance: 1779,
                checkpoints: [
                    Checkpoint(name: "Bree", distanceFromStart: 10, description: "Primera parada"),
                    Checkpoint(name: "Rivendel", distanceFromStart: 20, description: "Refugio")
                ],
                description: "Épico viaje",
                imageAsset: "mordor"
            )
        )
    }
}
