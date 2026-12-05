
import Foundation
import SwiftData

@Model
class Producto {

    var id: UUID
    
    var idServidor:String?
    var nombre: String
    var precio: Double
    var stock: Int
    var descripcion: String
    var nombreImagen: String

    var tienda: Tienda?
    var categoria: Categoria?

    init(
        id: UUID = UUID(),
        idServidor:String? = nil,
        nombre: String,
        precio: Double,
        stock: Int,
        descripcion: String = "",
        nombreImagen: String,
        tienda: Tienda? = nil,
        categoria: Categoria? = nil
    ) {
        self.id = id
        self.idServidor = idServidor
        self.nombre = nombre
        self.precio = precio
        self.stock = stock
        self.descripcion = descripcion
        self.nombreImagen = nombreImagen
        self.tienda = tienda
        self.categoria = categoria
    }
}

