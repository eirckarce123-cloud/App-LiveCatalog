
import Foundation
import SwiftData

@Model
class Categoria {

    var id: UUID
    var idServidor: String?
    var nombre: String
    var tienda: Tienda?

    @Relationship(
        deleteRule: .nullify,
        inverse: \Producto.categoria
    )
    var productos: [Producto] = []

    init(
        nombre: String,
        tienda: Tienda? = nil
    ) {
        self.id = UUID()
        self.nombre = nombre
        self.tienda = tienda
    }
}

