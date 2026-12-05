//
//  ProductoDTO.swift
//  App-LiveCatalog
//
//  Created by Alumno on 28/11/26.
//

import Foundation

// MARK: - Datos que enviaremos al servidor

struct ProductoPayload: Codable {

    var tipo: String = "producto"
    var tiendaId: String
    var nombre: String
    var precio: Double
    var stock: Int
    var descripcion: String
    var categoria: String
    var nombreImagen: String
}

// MARK: - Respuesta del servidor

struct ProductoDTO: Codable, Identifiable {

    let id: String
    let payload: ProductoPayload
    let createdAt: String
    let updatedAt: String
}

