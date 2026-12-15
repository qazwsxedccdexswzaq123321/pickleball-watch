import Foundation

/// Guarda cada cosa en un archivo JSON dentro del reloj.
enum Almacen {
    enum Archivo: String {
        case partidoEnCurso, historial, configuracion

        var url: URL { URL.documentsDirectory.appending(path: "\(rawValue).json") }
    }

    static func guardar<T: Encodable>(_ valor: T, en archivo: Archivo) {
        do {
            try JSONEncoder().encode(valor).write(to: archivo.url, options: .atomic)
        } catch {
            print("No se pudo guardar \(archivo.rawValue): \(error)")
        }
    }

    static func leer<T: Decodable>(_ tipo: T.Type, de archivo: Archivo) -> T? {
        guard let datos = try? Data(contentsOf: archivo.url) else { return nil }
        return try? JSONDecoder().decode(tipo, from: datos)
    }

    static func borrar(_ archivo: Archivo) {
        try? FileManager.default.removeItem(at: archivo.url)
    }
}
