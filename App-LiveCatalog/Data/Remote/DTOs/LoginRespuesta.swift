//
//  LoginRespuesta.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//

import Foundation

struct LoginRespuesta: Decodable {
    let token: String
    let tokenType: String
    let userId: String
    let email: String
}
