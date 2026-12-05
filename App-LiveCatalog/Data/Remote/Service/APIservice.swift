
import Foundation

struct APIService {

    // MARK: - REGISTRO

    static func registrar(
        email: String,
        password: String
    ) async throws -> RegistroRespuesta {

        let url = URL(
            string: "https://evolucionistadev.com/api/auth/register"
        )!

        var solicitud = URLRequest(url: url)
        solicitud.httpMethod = "POST"
        solicitud.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let datos: [String: String] = [
            "email": email.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased(),
            "password": password
        ]

        solicitud.httpBody = try JSONSerialization.data(
            withJSONObject: datos
        )

        let (respuestaDatos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 201 else {
            let mensaje = String(
                data: respuestaDatos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            RegistroRespuesta.self,
            from: respuestaDatos
        )
    }

    // MARK: - INICIAR SESIÓN

    static func iniciarSesion(
        email: String,
        password: String
    ) async throws -> LoginRespuesta {

        let url = URL(
            string: "https://evolucionistadev.com/api/auth/login"
        )!

        var solicitud = URLRequest(url: url)
        solicitud.httpMethod = "POST"
        solicitud.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        let datos: [String: String] = [
            "email": email.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).lowercased(),
            "password": password
        ]

        solicitud.httpBody = try JSONSerialization.data(
            withJSONObject: datos
        )

        let (respuestaDatos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 200 else {
            let mensaje = String(
                data: respuestaDatos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            LoginRespuesta.self,
            from: respuestaDatos
        )
    }

    // MARK: - SOLICITUDES CON TOKEN

    static func crearSolicitud(
        url: URL,
        metodo: String,
        token: String
    ) -> URLRequest {

        var solicitud = URLRequest(url: url)
        solicitud.httpMethod = metodo
        solicitud.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )
        solicitud.setValue(
            "Bearer \(token)",
            forHTTPHeaderField: "Authorization"
        )

        return solicitud
    }

    // MARK: - CREAR TIENDA

    static func crearTienda(
        payload: TiendaPayload,
        token: String
    ) async throws -> TiendaDTO {

        let url = URL(
            string: "https://evolucionistadev.com/api/data"
        )!

        var solicitud = crearSolicitud(
            url: url,
            metodo: "POST",
            token: token
        )

        solicitud.httpBody = try JSONEncoder().encode(payload)

        let (respuestaDatos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 201 else {
            let mensaje = String(
                data: respuestaDatos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            TiendaDTO.self,
            from: respuestaDatos
        )
    }

    // MARK: - OBTENER TIENDAS

    static func obtenerTiendas(
        token: String
    ) async throws -> [TiendaDTO] {

        let url = URL(
            string: "https://evolucionistadev.com/api/data"
        )!

        let solicitud = crearSolicitud(
            url: url,
            metodo: "GET",
            token: token
        )

        let (respuestaDatos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 200 else {
            let mensaje = String(
                data: respuestaDatos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        let elementos = try JSONDecoder().decode(
            [Opcional<TiendaDTO>].self,
            from: respuestaDatos
        )

        return elementos.compactMap { $0.valor }
    }

    // MARK: - ACTUALIZAR TIENDA

    static func actualizarTienda(
        id: String,
        payload: TiendaPayload,
        token: String
    ) async throws -> TiendaDTO {

        let url = URL(
            string: "https://evolucionistadev.com/api/data/\(id)"
        )!

        var solicitud = crearSolicitud(
            url: url,
            metodo: "PUT",
            token: token
        )

        solicitud.httpBody = try JSONEncoder().encode(payload)

        let (respuestaDatos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 200 else {
            let mensaje = String(
                data: respuestaDatos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            TiendaDTO.self,
            from: respuestaDatos
        )
    }
    
    
    // MARK: - PRODUCTOS

    // CREAR PRODUCTO
    static func crearProducto(
        payload: ProductoPayload,
        token: String
    ) async throws -> ProductoDTO {

        let url = URL(
            string: "https://evolucionistadev.com/api/data"
        )!

        var solicitud = crearSolicitud(
            url: url,
            metodo: "POST",
            token: token
        )

        solicitud.httpBody = try JSONEncoder().encode(payload)

        let (datos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 201 else {
            let mensaje = String(
                data: datos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            ProductoDTO.self,
            from: datos
        )
    }

    // LISTAR PRODUCTOS
    static func obtenerProductos(
        token: String
    ) async throws -> [ProductoDTO] {

        let url = URL(
            string: "https://evolucionistadev.com/api/data"
        )!

        let solicitud = crearSolicitud(
            url: url,
            metodo: "GET",
            token: token
        )

        let (datos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 200 else {
            let mensaje = String(
                data: datos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        let elementos = try JSONDecoder().decode(
            [Opcional<ProductoDTO>].self,
            from: datos
        )

        return elementos
            .compactMap { $0.valor }
            .filter { $0.payload.tipo == "producto" }
    }

    // ACTUALIZAR PRODUCTO
    static func actualizarProducto(
        id: String,
        payload: ProductoPayload,
        token: String
    ) async throws -> ProductoDTO {

        let url = URL(
            string: "https://evolucionistadev.com/api/data/\(id)"
        )!

        var solicitud = crearSolicitud(
            url: url,
            metodo: "PUT",
            token: token
        )

        solicitud.httpBody = try JSONEncoder().encode(payload)

        let (datos, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 200 else {
            let mensaje = String(
                data: datos,
                encoding: .utf8
            ) ?? "Error desconocido"

            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "Error \(http.statusCode): \(mensaje)"
                ]
            )
        }

        return try JSONDecoder().decode(
            ProductoDTO.self,
            from: datos
        )
    }

    // ELIMINAR PRODUCTO
    static func eliminarProducto(
        id: String,
        token: String
    ) async throws {

        let url = URL(
            string: "https://evolucionistadev.com/api/data/\(id)"
        )!

        let solicitud = crearSolicitud(
            url: url,
            metodo: "DELETE",
            token: token
        )

        let (_, respuesta) =
            try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }

        guard http.statusCode == 204 else {
            throw NSError(
                domain: "APIService",
                code: http.statusCode,
                userInfo: [
                    NSLocalizedDescriptionKey:
                        "No se pudo eliminar el producto. Código: \(http.statusCode)"
                ]
            )
        }
    }
    
    // MARK: - CATEGORÍAS

    static func crearCategoria(
        payload: CategoriaPayload,
        token: String
    ) async throws -> CategoriaDTO {

        let url = URL(string: "https://evolucionistadev.com/api/data")!

        var solicitud = crearSolicitud(url: url, metodo: "POST", token: token)
        solicitud.httpBody = try JSONEncoder().encode(payload)

        let (datos, respuesta) = try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse,
              http.statusCode == 201 else {
            throw URLError(.badServerResponse)
        }

        return try JSONDecoder().decode(CategoriaDTO.self, from: datos)
    }

    static func obtenerCategorias(token: String) async throws -> [CategoriaDTO] {

        let url = URL(string: "https://evolucionistadev.com/api/data")!
        let solicitud = crearSolicitud(url: url, metodo: "GET", token: token)

        let (datos, respuesta) = try await URLSession.shared.data(for: solicitud)

        guard let http = respuesta as? HTTPURLResponse,
              http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }

        let elementos = try JSONDecoder().decode(
            [Opcional<CategoriaDTO>].self,
            from: datos
        )

        return elementos
            .compactMap { $0.valor }
            .filter { $0.payload.tipo == "categoria" }
    }

}

// Si un elemento no coincide con el tipo, queda en nil
struct Opcional<T: Decodable>: Decodable {
    let valor: T?

    init(from decoder: Decoder) throws {
        valor = try? T(from: decoder)
    }
}

