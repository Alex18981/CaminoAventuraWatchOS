import Foundation
import HealthKit
import CoreLocation
import Combine

class WorkoutManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties (actualiza la UI automáticamente)
    
    @Published var isRunning = false
    @Published var distance: Double = 0.0 // en kilómetros
    @Published var elapsedTime: TimeInterval = 0
    @Published var currentPace: Double = 0 // minutos por km
    @Published var heartRate: Double = 0 // latidos por minuto
    @Published var calories: Double = 0
    
    @Published var authorizationStatus: HKAuthorizationStatus = .notDetermined
    @Published var locationStatus: CLAuthorizationStatus = .notDetermined
    
    // MARK: - HealthKit Properties
    
    let healthStore = HKHealthStore()
    var session: HKWorkoutSession?
    var builder: HKLiveWorkoutBuilder?
    
    // MARK: - Location Properties
    
    let locationManager = CLLocationManager()
    private var lastLocation: CLLocation?
    private var routeLocations: [CLLocation] = []
    
    // MARK: - Timer
    
    private var timer: Timer?
    private var startDate: Date?
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.activityType = .fitness
        locationManager.distanceFilter = 5 // actualizar cada 5 metros
    }
    
    // MARK: - Authorization
    
    /// Solicita todos los permisos necesarios
    func requestAuthorization() async {
        // 1. Permisos de HealthKit
        let typesToShare: Set<HKSampleType> = [
            HKObjectType.workoutType()
        ]
        
        let typesToRead: Set<HKObjectType> = [
            HKObjectType.quantityType(forIdentifier: .heartRate)!,
            HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKObjectType.workoutType()
        ]
        
        do {
            try await healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead)
            await MainActor.run {
                self.authorizationStatus = .sharingAuthorized
            }
            print("✅ HealthKit autorizado")
        } catch {
            print("❌ Error en autorización HealthKit: \(error)")
        }
        
        // 2. Permisos de ubicación
        await MainActor.run {
            locationManager.requestWhenInUseAuthorization()
        }
    }
    
    // MARK: - Workout Control
    
    /// Inicia la sesión de entrenamiento
    func startWorkout() {
        Task {
            // Configurar el tipo de workout
            let configuration = HKWorkoutConfiguration()
            configuration.activityType = .running
            configuration.locationType = .outdoor
            
            do {
                // Crear sesión de workout
                session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
                builder = session?.associatedWorkoutBuilder()
                
                // Configurar el builder
                builder?.dataSource = HKLiveWorkoutDataSource(
                    healthStore: healthStore,
                    workoutConfiguration: configuration
                )
                
                // Delegates
                session?.delegate = self
                builder?.delegate = self
                
                // Iniciar la sesión
                let startDate = Date()
                session?.startActivity(with: startDate)
                await builder?.beginCollection(withStart: startDate) { success, error in
                    if let error = error {
                        print("❌ Error al comenzar colección: \(error)")
                    }
                }
                
                // Actualizar estado
                await MainActor.run {
                    self.isRunning = true
                    self.startDate = startDate
                    self.distance = 0
                    self.elapsedTime = 0
                    self.routeLocations = []
                }
                
                // Iniciar GPS
                startLocationUpdates()
                
                // Iniciar timer para tiempo transcurrido
                startTimer()
                
                print("✅ Workout iniciado")
                
            } catch {
                print("❌ Error al iniciar workout: \(error)")
            }
        }
    }
    
    /// Pausa el entrenamiento
    func pauseWorkout() {
        session?.pause()
        stopLocationUpdates()
        stopTimer()
        
        Task { @MainActor in
            isRunning = false
        }
        
        print("⏸️ Workout pausado")
    }
    
    /// Reanuda el entrenamiento
    func resumeWorkout() {
        session?.resume()
        startLocationUpdates()
        startTimer()
        
        Task { @MainActor in
            isRunning = true
        }
        
        print("▶️ Workout reanudado")
    }
    
    /// Finaliza el entrenamiento
    func endWorkout() {
        session?.end()
        stopLocationUpdates()
        stopTimer()
        
        Task { @MainActor in
            isRunning = false
        }
        
        print("🏁 Workout finalizado")
    }
    
    // MARK: - Location Tracking
    
    private func startLocationUpdates() {
        locationManager.startUpdatingLocation()
        print("📍 GPS iniciado")
    }
    
    private func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        print("📍 GPS detenido")
    }
    
    // MARK: - Timer
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self, let startDate = self.startDate else { return }
            
            Task { @MainActor in
                self.elapsedTime = Date().timeIntervalSince(startDate)
                
                // Calcular pace (min/km)
                if self.distance > 0 {
                    self.currentPace = (self.elapsedTime / 60) / self.distance
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Helper Methods
    
    /// Formatea el tiempo transcurrido
    func formattedTime() -> String {
        let hours = Int(elapsedTime) / 3600
        let minutes = Int(elapsedTime) / 60 % 60
        let seconds = Int(elapsedTime) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    /// Formatea el pace
    func formattedPace() -> String {
        guard distance > 0 && currentPace.isFinite else { return "--:--" }
        let minutes = Int(currentPace)
        let seconds = Int((currentPace - Double(minutes)) * 60)
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    /// Limpia la sesión
    func reset() {
        distance = 0
        elapsedTime = 0
        currentPace = 0
        heartRate = 0
        calories = 0
        routeLocations = []
        lastLocation = nil
        startDate = nil
    }
}

// MARK: - HKWorkoutSessionDelegate

extension WorkoutManager: HKWorkoutSessionDelegate {
    
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didChangeTo toState: HKWorkoutSessionState,
                       from fromState: HKWorkoutSessionState,
                       date: Date) {
        
        Task { @MainActor in
            switch toState {
            case .running:
                print("🏃 Estado: Corriendo")
            case .paused:
                print("⏸️ Estado: Pausado")
            case .ended:
                print("🏁 Estado: Finalizado")
                // Guardar el workout
                self.builder?.endCollection(withEnd: date) { success, error in
                    self.builder?.finishWorkout { workout, error in
                        if let error = error {
                            print("❌ Error al guardar workout: \(error)")
                        } else {
                            print("✅ Workout guardado en Health")
                        }
                    }
                }
            default:
                break
            }
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didFailWithError error: Error) {
        print("❌ Error en sesión: \(error)")
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate

extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                       didCollectDataOf collectedTypes: Set<HKSampleType>) {
        
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            
            let statistics = workoutBuilder.statistics(for: quantityType)
            
            Task { @MainActor in
                switch quantityType {
                case HKQuantityType.quantityType(forIdentifier: .heartRate):
                    let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
                    self.heartRate = statistics?.mostRecentQuantity()?.doubleValue(for: heartRateUnit) ?? 0
                    
                case HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned):
                    let energyUnit = HKUnit.kilocalorie()
                    self.calories = statistics?.sumQuantity()?.doubleValue(for: energyUnit) ?? 0
                    
                case HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning):
                    let meterUnit = HKUnit.meter()
                    let meters = statistics?.sumQuantity()?.doubleValue(for: meterUnit) ?? 0
                    // Nota: Usaremos la distancia del GPS, pero esto es un backup
                    
                default:
                    break
                }
            }
        }
    }
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // Eventos del workout
    }
}

// MARK: - CLLocationManagerDelegate

extension WorkoutManager: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager,
                        didUpdateLocations locations: [CLLocation]) {
        
        guard let location = locations.last else { return }
        
        // Filtrar ubicaciones con baja precisión
        guard location.horizontalAccuracy < 50 else {
            print("⚠️ Ubicación con baja precisión: \(location.horizontalAccuracy)m")
            return
        }
        
        // Calcular distancia si hay ubicación previa
        if let lastLocation = lastLocation {
            let distanceInMeters = location.distance(from: lastLocation)
            
            Task { @MainActor in
                // Convertir a kilómetros y sumar
                self.distance += distanceInMeters / 1000.0
            }
        }
        
        // Guardar ubicación
        lastLocation = location
        routeLocations.append(location)
        
        print("📍 Nueva ubicación - Precisión: \(location.horizontalAccuracy)m, Distancia total: \(String(format: "%.2f", distance))km")
    }
    
    func locationManager(_ manager: CLLocationManager,
                        didChangeAuthorization status: CLAuthorizationStatus) {
        Task { @MainActor in
            self.locationStatus = status
            
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                print("✅ Ubicación autorizada")
            case .denied, .restricted:
                print("❌ Ubicación denegada")
            case .notDetermined:
                print("⏳ Ubicación no determinada")
            @unknown default:
                break
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager,
                        didFailWithError error: Error) {
        print("❌ Error de ubicación: \(error)")
    }
}
