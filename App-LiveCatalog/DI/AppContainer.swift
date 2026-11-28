//
//  AppContainer.swift
//  App-LiveCatalog
//
//  Created by Alumno on 31/10/26.
//


import Foundation

class AppContainer {

    // Repositorio de autenticación
    private let authRepository = AuthRepositoryImpl()

    // Casos de uso
    lazy var registrarUsuarioUseCase = RegistrarUsuarioUseCase(
        repository: authRepository
    )

    lazy var iniciarSesionUseCase = IniciarSesionUseCase(
        repository: authRepository
    )

    // ViewModel de registro
    func crearRegistroModel() -> RegistroModel {
        return RegistroModel(
            registrarUsuarioUseCase: registrarUsuarioUseCase
        )
    }

    // ViewModel de inicio de sesión
    func crearLoginModel() -> LoginModel {
        return LoginModel(
            iniciarSesionUseCase: iniciarSesionUseCase
        )
    }
}
