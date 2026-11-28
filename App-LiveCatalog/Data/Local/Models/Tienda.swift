import Foundation
import SwiftData

@Model
class Tienda {

    var idServidor: String?

    var nombreTienda: String
    var descripcion: String
    var whatsapp: String

    var paletaSeleccionada: String
    var colorPrincipalHex: String
    var estiloBoton: String
    
    @Relationship(deleteRule: .cascade, inverse: \Categoria.tienda)
    var categorias: [Categoria] = []

    init(
        nombreTienda: String,
        descripcion: String,
        whatsapp: String,
        paletaSeleccionada: String = "Minimal",
        colorPrincipalHex: String = "#5C50F6",
        estiloBoton: String = "Redondeado"
    ) {
        self.idServidor = nil
        self.nombreTienda = nombreTienda
        self.descripcion = descripcion
        self.whatsapp = whatsapp
        self.paletaSeleccionada = paletaSeleccionada
        self.colorPrincipalHex = colorPrincipalHex
        self.estiloBoton = estiloBoton
    }
}
