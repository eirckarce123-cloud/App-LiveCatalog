
import Foundation
import SwiftData

@Model
class Producto {

    var id: UUID
    var nombre: String
    var precio: Double
    var stock: Int
    var nombreImagen: String

    var tienda: Tienda?
    var categoria: Categoria?

    init(
        id: UUID,
        nombre: String,
        precio: Double,
        stock: Int,
        nombreImagen: String,
        tienda: Tienda? = nil,
        categoria: Categoria? = nil
    ) {
        self.id = id
        self.nombre = nombre
        self.precio = precio
        self.stock = stock
        self.nombreImagen = nombreImagen
        self.tienda = tienda
        self.categoria = categoria
    }
}

