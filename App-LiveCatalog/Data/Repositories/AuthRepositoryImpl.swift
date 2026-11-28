//
//  AuthRepositoryImpl.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//

import Foundation

class AuthRepositoryImpl: AuthRepository {

    func registrar(email: String, password: String) async throws -> AuthSession {

        let respuesta = try await APIService.registrar(
            email: email,
            password: password
        )

        return AuthSession(
            token: respuesta.token,
            tokenType: respuesta.tokenType,
            userId: respuesta.userId,
            email: respuesta.email
        )
    }

    func iniciarSesion(email: String, password: String) async throws -> AuthSession {

        let respuesta = try await APIService.iniciarSesion(
            email: email,
            password: password
        )

        return AuthSession(
            token: respuesta.token,
            tokenType: respuesta.tokenType,
            userId: respuesta.userId,
            email: respuesta.email
        )
    }
}
