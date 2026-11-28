//
//  LoginModel.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//


import Foundation
import Observation

@Observable
class LoginModel {

    var email: String = ""
    var password: String = ""

    var cargando: Bool = false
    var mensajeError: String = ""

    private let iniciarSesionUseCase: IniciarSesionUseCase

    init(iniciarSesionUseCase: IniciarSesionUseCase) {
        self.iniciarSesionUseCase = iniciarSesionUseCase
    }

    func iniciarSesion() async throws -> AuthSession {

        cargando = true
        mensajeError = ""

        defer {
            cargando = false
        }

        return try await iniciarSesionUseCase.ejecutar(
            email: email,
            password: password
        )
    }
}
