import SwiftUI

struct RunningView: View {
    let journey: Journey
    
    // Estado de la carrera
    @State private var isRunning = false
    @State private var distance: Double = 0.0 // km
    @State private var elapsedTime: TimeInterval = 0
    @State private var currentCheckpointIndex = 0
    
    // Timer para simular el progreso (luego lo conectarás con GPS real)
    @State private var timer: Timer?
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                // 1. Destino y progreso
                destinationSection
                
                // 2. Barra de progreso visual
                progressBar
                
                // 3. Estadísticas principales
                statsSection
                
                // 4. Checkpoint actual
                checkpointSection
                
                // 5. Controles
                controlsSection
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 12)
        }
        .navigationTitle(journey.theme.uppercased())
        .navigationBarTitleDisplayMode(.inline)
        .onDisappear {
            stopRunning()
        }
    }
    
    // MARK: - Secciones de la UI
    
    private var destinationSection: some View {
        VStack(spacing: 4) {
            Text(journey.name)
                .font(.system(size: 16, weight: .bold))
                .multilineTextAlignment(.center)
                .lineLimit(2)
            
            Text("\(Int(distance)) / \(Int(journey.totalDistance)) km")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }
    
    private var progressBar: some View {
        VStack(spacing: 4) {
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Fondo
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 12)
                    
                    // Progreso
                    RoundedRectangle(cornerRadius: 8)
                        .fill(themeColor)
                        .frame(width: geometry.size.width * progressPercentage, height: 12)
                }
            }
            .frame(height: 12)
            
            Text("\(Int(progressPercentage * 100))%")
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
    }
    
    private var statsSection: some View {
        HStack(spacing: 16) {
            // Tiempo
            StatCard(
                icon: "timer",
                value: formattedTime,
                label: "Tiempo"
            )
            
            // Ritmo (min/km) - calculado
            StatCard(
                icon: "speedometer",
                value: formattedPace,
                label: "Ritmo"
            )
        }
    }
    
    private var checkpointSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let checkpoint = nextCheckpoint {
                HStack {
                    Text("📍")
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Próximo: \(checkpoint.name)")
                            .font(.system(size: 13, weight: .semibold))
                        
                        let remaining = checkpoint.distanceFromStart - distance
                        Text("Faltan \(Int(max(0, remaining))) km")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(themeColor.opacity(0.15))
                )
            } else {
                HStack {
                    Text("🎉")
                        .font(.title2)
                    
                    Text("¡Meta alcanzada!")
                        .font(.system(size: 13, weight: .semibold))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.green.opacity(0.2))
                )
            }
        }
    }
    
    private var controlsSection: some View {
        VStack(spacing: 10) {
            // Botón principal: Iniciar/Pausar
            Button(action: toggleRunning) {
                HStack {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    Text(isRunning ? "Pausar" : "Iniciar")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(isRunning ? Color.orange : themeColor)
                .foregroundColor(.white)
                .cornerRadius(25)
            }
            .buttonStyle(.plain)
            
            // Botón secundario: Finalizar
            if isRunning || distance > 0 {
                Button(action: finishRun) {
                    HStack {
                        Image(systemName: "flag.checkered")
                        Text("Finalizar")
                    }
                    .font(.system(size: 13))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.2))
                    .foregroundColor(.red)
                    .cornerRadius(20)
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    // MARK: - Propiedades Computadas
    
    private var progressPercentage: Double {
        guard journey.totalDistance > 0 else { return 0 }
        return min(distance / journey.totalDistance, 1.0)
    }
    
    private var formattedTime: String {
        let hours = Int(elapsedTime) / 3600
        let minutes = Int(elapsedTime) / 60 % 60
        let seconds = Int(elapsedTime) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    private var formattedPace: String {
        guard distance > 0 && elapsedTime > 0 else { return "--:--" }
        let paceMinutes = (elapsedTime / 60) / distance
        let minutes = Int(paceMinutes)
        let seconds = Int((paceMinutes - Double(minutes)) * 60)
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    private var nextCheckpoint: Checkpoint? {
        journey.checkpoints.first { $0.distanceFromStart > distance }
    }
    
    private var themeColor: Color {
        switch journey.theme {
        case "lotr": return .green
        case "wow": return .blue
        default: return .cyan
        }
    }
    
    // MARK: - Acciones
    
    private func toggleRunning() {
        isRunning.toggle()
        
        if isRunning {
            startRunning()
        } else {
            pauseRunning()
        }
    }
    
    private func startRunning() {
        // Simulación: incrementa 0.05 km cada segundo (~3 km/h = caminata rápida)
        // Luego reemplazarás esto con GPS real
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            elapsedTime += 1
            distance += 0.05 // ~180 km/h simulados (ajusta para pruebas)
            
            // Verificar si alcanzó un checkpoint
            checkForCheckpointReached()
        }
    }
    
    private func pauseRunning() {
        timer?.invalidate()
        timer = nil
    }
    
    private func stopRunning() {
        timer?.invalidate()
        timer = nil
    }
    
    private func finishRun() {
        stopRunning()
        // Aquí guardarías la sesión y navegarías a StatsView
        // Por ahora solo reseteamos
        isRunning = false
    }
    
    private func checkForCheckpointReached() {
        if let checkpoint = journey.checkpoints.first(where: {
            $0.distanceFromStart <= distance && $0.distanceFromStart > (distance - 0.05)
        }) {
            // ¡Checkpoint alcanzado! Podrías mostrar una notificación
            print("🎉 Checkpoint alcanzado: \(checkpoint.name)")
            // Aquí podrías agregar una notificación o animación
        }
    }
}

// MARK: - Componente de Estadística

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(.blue)
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .monospacedDigit() // Para que los números no salten
            
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.gray.opacity(0.1))
        )
    }
}

#Preview {
    NavigationStack {
        RunningView(journey: Journey(
            name: "Comarca → Mordor",
            theme: "lotr",
            totalDistance: 1779,
            checkpoints: [
                Checkpoint(name: "Bree", distanceFromStart: 177, description: "Primera parada"),
                Checkpoint(name: "Rivendel", distanceFromStart: 445, description: "Refugio élfico")
            ],
            description: "El épico viaje",
            imageAsset: "mordor"
        ))
    }
}
