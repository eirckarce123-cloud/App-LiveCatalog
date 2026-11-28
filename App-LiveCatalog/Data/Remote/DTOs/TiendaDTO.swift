
import Foundation

// Respuesta completa que devuelve la API
struct TiendaDTO: Codable, Identifiable {

    let id: String
    var payload: TiendaPayload
    let createdAt: String
    let updatedAt: String
}

// Datos propios de nuestra tienda
struct TiendaPayload: Codable {

    var nombreTienda: String
    var descripcion: String
    var whatsapp: String

    var paletaSeleccionada: String
    var colorPrincipalHex: String
    var estiloBoton: String
}

