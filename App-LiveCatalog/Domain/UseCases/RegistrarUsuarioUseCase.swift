//
//  RegistrarUsuarioUseCase.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//

import Foundation

class RegistrarUsuarioUseCase {

    private let repository: AuthRepository

    init(repository: AuthRepository) {
        self.repository = repository
    }

    func ejecutar(email: String, password: String) async throws -> AuthSession {
        return try await repository.registrar(
            email: email,
            password: password
        )
    }
}
