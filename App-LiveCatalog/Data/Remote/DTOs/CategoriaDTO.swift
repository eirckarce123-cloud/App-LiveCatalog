//
//  CategoriaDTO.swift
//  App-LiveCatalog
//
//  Created by Alumno on 5/12/26.
//

import Foundation

struct CategoriaPayload: Codable {
    var tipo: String
    var tiendaId: String
    var nombre: String
}

struct CategoriaDTO: Codable, Identifiable {
    let id: String
    let payload: CategoriaPayload
    let createdAt: String
    let updatedAt: String
}
