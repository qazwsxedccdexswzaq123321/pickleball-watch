import SwiftUI

/// Apple exige que la política de privacidad se pueda leer dentro de la app.
/// El texto completo está en PRIVACIDAD.md: si cambias uno, cambia el otro.
struct PrivacidadView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("No recogemos ningún dato.").font(.headline)
                Text("Tus partidos y ajustes se guardan solo en este reloj. La app no se conecta a internet y no tiene cuentas, anuncios ni seguimiento.")
                Text("Si das permiso, guarda cada partido como entrenamiento en Salud, con tu pulso y tus calorías. Nadie más los recibe. Puedes quitar el permiso cuando quieras en los ajustes de Salud.")
                Text("Si borras la app, se borran sus partidos. Los entrenamientos se quedan en Salud hasta que los borres allí.")
                Text("Texto completo en github.com/qazwsxedccdexswzaq123321/pickleball-watch")
                    .foregroundStyle(.secondary)
            }
            .font(.footnote)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6)
        }
        .containerBackground(for: .navigation) { Fondo() }
        .navigationTitle("Privacidad")
    }
}
