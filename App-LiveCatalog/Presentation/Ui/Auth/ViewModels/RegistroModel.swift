
import Foundation
import Observation

@Observable
class RegistroModel {

    var email: String = ""
    var password: String = ""
    var confirmPassword: String = ""
    var aceptoTerminos: Bool = false

    var cargando: Bool = false
    var mensajeError: String = ""

    private let registrarUsuarioUseCase: RegistrarUsuarioUseCase

    init(registrarUsuarioUseCase: RegistrarUsuarioUseCase) {
        self.registrarUsuarioUseCase = registrarUsuarioUseCase
    }

    func registrar() async throws -> AuthSession {

        cargando = true
        mensajeError = ""

        defer {
            cargando = false
        }

        return try await registrarUsuarioUseCase.ejecutar(
            email: email,
            password: password
        )
    }
}

