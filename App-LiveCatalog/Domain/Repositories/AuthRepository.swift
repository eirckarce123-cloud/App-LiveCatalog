//
//  AuthRepository.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//

import Foundation

protocol AuthRepository {
    func registrar(email: String, password: String) async throws -> AuthSession

    func iniciarSesion(email: String, password: String) async throws -> AuthSession
}

