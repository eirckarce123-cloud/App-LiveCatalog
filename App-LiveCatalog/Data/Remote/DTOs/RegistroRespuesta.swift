//
//  RegistroRespuesta.swift
//  App-LiveCatalog
//
//  Created by Alumno on 17/10/26.
//

import Foundation

struct RegistroRespuesta: Decodable {
    let token: String
    let tokenType: String
    let userId: String
    let email: String
}
