import Foundation
import HealthKit

/// Registra el partido como entrenamiento de pickleball en Salud.
/// Además, mientras hay un entrenamiento activo el reloj mantiene la app
/// en pantalla al girar la muñeca. Sin permiso, el marcador funciona igual.
@MainActor
final class Entrenamiento {
    private let salud = HKHealthStore()
    private var sesion: HKWorkoutSession?
    private var registro: HKLiveWorkoutBuilder?
    private var debeEstarActivo = false

    func empezar() async {
        #if DEBUG
        // Las capturas automáticas no pueden responder al permiso de Salud.
        if ProcessInfo.processInfo.environment["SIN_SALUD"] != nil { return }
        #endif
        guard HKHealthStore.isHealthDataAvailable(), !debeEstarActivo else { return }
        debeEstarActivo = true

        do {
            let energia = HKQuantityType(.activeEnergyBurned)
            try await salud.requestAuthorization(
                toShare: [HKObjectType.workoutType(), energia],
                read: [HKQuantityType(.heartRate), energia]
            )
            // El partido pudo terminar mientras se pedía el permiso.
            guard debeEstarActivo else { return }

            let configuracion = HKWorkoutConfiguration()
            configuracion.activityType = .pickleball
            configuracion.locationType = .unknown

            let nueva = try HKWorkoutSession(healthStore: salud, configuration: configuracion)
            let registro = nueva.associatedWorkoutBuilder()
            registro.dataSource = HKLiveWorkoutDataSource(
                healthStore: salud,
                workoutConfiguration: configuracion
            )
            sesion = nueva
            self.registro = registro

            let inicio = Date.now
            nueva.startActivity(with: inicio)
            try await registro.beginCollection(at: inicio)
        } catch {
            print("Sin entrenamiento: \(error)")
            sesion?.end()
            sesion = nil
            registro = nil
            debeEstarActivo = false
        }
    }

    func terminar() async {
        debeEstarActivo = false
        guard let sesion, let registro else { return }
        self.sesion = nil
        self.registro = nil

        sesion.end()
        do {
            try await registro.endCollection(at: .now)
            _ = try await registro.finishWorkout()
        } catch {
            print("No se pudo guardar el entrenamiento: \(error)")
        }
    }
}
