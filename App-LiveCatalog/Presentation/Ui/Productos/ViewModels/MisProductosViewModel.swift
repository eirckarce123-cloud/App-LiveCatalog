//
//  MisProductosViewModel.swift
//  App-LiveCatalog
//
//  Created by Alumno on 14/11/26.
//


import Foundation
import Observation

@Observable
class MisProductosViewModel {

    // MARK: - Propiedades

    var productos: [Producto] = []

    var categorias: [String] = []

    var categoriaSeleccionada: String = "Todos"

    var cargando: Bool = true

    // MARK: - Productos filtrados

    var productosFiltrados: [Producto] {

        if categoriaSeleccionada == "Todos" {
            return productos
        }

        // El filtro real se conectará cuando tengamos
        // la relación entre productos y categorías.
        return productos
    }

}
